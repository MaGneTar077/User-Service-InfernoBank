package org.example;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.LambdaLogger;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import com.fasterxml.jackson.databind.ObjectMapper;
import software.amazon.awssdk.services.dynamodb.DynamoDbClient;
import software.amazon.awssdk.services.dynamodb.model.AttributeValue;
import software.amazon.awssdk.services.dynamodb.model.PutItemRequest;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.SendMessageRequest;

import java.security.MessageDigest;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

public class RegisterUserLambda implements RequestHandler<Map<String, Object>, Map<String, Object>> {

    private final DynamoDbClient dynamoDb = DynamoDbClient.create();
    private final SqsClient sqsClient = SqsClient.create();
    private static final String TABLE_NAME = "user-table";
    private static final String QUEUE_URL_NOTIFICATION = System.getenv("SQS_QUEUE_URL_NOTIFICATION");
    private static final String QUEUE_URL_CARD = System.getenv("SQS_QUEUE_URL_CARD");
    private static final String QUEUE_URL_CARD_DLQ = System.getenv("SQS_QUEUE_URL_CARD_DLQ");
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public Map<String, Object> handleRequest(Map<String, Object> input, Context context) {
        LambdaLogger logger = context.getLogger();
        logger.log("Received input: " + input);

        if ("OPTIONS".equalsIgnoreCase((String) input.get("httpMethod"))) {
            return createCorsResponse(200, "CORS preflight OK");
        }

        Map<String, Object> bodyMap;
        try {
            String body = (String) input.get("body");
            bodyMap = objectMapper.readValue(body, Map.class);
        } catch (Exception e) {
            return createCorsResponse(400, "Error parsing body: " + e.getMessage());
        }

        try {
            String uuid = UUID.randomUUID().toString();
            String name = (String) bodyMap.get("name");
            String lastName = (String) bodyMap.get("lastName");
            String email = (String) bodyMap.get("email");
            String password = (String) bodyMap.get("password");
            String document = (String) bodyMap.get("document");
            String hashedPassword = hashPassword(password);

            Map<String, AttributeValue> item = new HashMap<>();
            item.put("uuid", AttributeValue.builder().s(uuid).build());
            item.put("name", AttributeValue.builder().s(name).build());
            item.put("lastName", AttributeValue.builder().s(lastName).build());
            item.put("email", AttributeValue.builder().s(email).build());
            item.put("password", AttributeValue.builder().s(hashedPassword).build());
            item.put("document", AttributeValue.builder().s(document).build());

            PutItemRequest request = PutItemRequest.builder()
                    .tableName(TABLE_NAME)
                    .item(item)
                    .build();

            dynamoDb.putItem(request);
            logger.log("User registered with ID: " + uuid);

            sendWelcomeMessage(name, lastName, logger);
            sendCardRequest(uuid, "DEBIT", logger);
            sendCardRequest(uuid, "CREDIT", logger);

            return createCorsResponse(200, "User registered with ID: " + uuid);
        } catch (Exception e) {
            logger.log("Error: " + e.getMessage());
            return createCorsResponse(500, "Internal Server Error: " + e.getMessage());
        }
    }

    private Map<String, Object> createCorsResponse(int statusCode, String message) {
        Map<String, String> headers = new HashMap<>();
        headers.put("Access-Control-Allow-Origin", "*");
        headers.put("Access-Control-Allow-Methods", "OPTIONS,POST,GET");
        headers.put("Access-Control-Allow-Headers", "Content-Type,Authorization,X-Amz-Date,X-Api-Key,X-Amz-Security-Token");
        headers.put("Access-Control-Allow-Credentials", "true");

        Map<String, Object> response = new HashMap<>();
        response.put("statusCode", statusCode);
        response.put("headers", headers);
        response.put("body", message);

        return response;
    }

    private void sendWelcomeMessage(String name, String lastName, LambdaLogger logger) {
        try {
            Map<String, Object> message = new HashMap<>();
            message.put("type", "WELCOME");

            Map<String, String> data = new HashMap<>();
            data.put("fullName", name + " " + lastName);

            message.put("data", data);

            String messageBody = objectMapper.writeValueAsString(message);

            SendMessageRequest sendMsgRequest = SendMessageRequest.builder()
                    .queueUrl(QUEUE_URL_NOTIFICATION)
                    .messageBody(messageBody)
                    .build();

            sqsClient.sendMessage(sendMsgRequest);
            logger.log("Sent message to Notification SQS: " + messageBody);
        } catch (Exception e) {
            throw new RuntimeException("Error sending message to Notification SQS", e);
        }
    }

    private void sendCardRequest(String userId, String type, LambdaLogger logger) {
        try {
            Map<String, Object> message = new HashMap<>();
            message.put("type", "CARD.REQUEST");

            Map<String, String> data = new HashMap<>();
            data.put("userId", userId);
            data.put("request", type);

            message.put("data", data);

            String messageBody = objectMapper.writeValueAsString(message);

            SendMessageRequest sendMsgRequest = SendMessageRequest.builder()
                    .queueUrl(QUEUE_URL_CARD)
                    .messageBody(messageBody)
                    .build();

            sqsClient.sendMessage(sendMsgRequest);

            logger.log("Sent message to Card SQS (" + type + "): " + messageBody);
        } catch (Exception e) {
            logger.log("Error sending card request (" + type + ") → sending to DLQ. Error: " + e.getMessage());
            sendToDLQ(userId, type, logger, e);
        }
    }

    private void sendToDLQ(String userId, String type, LambdaLogger logger, Exception originalError) {
        try {
            Map<String, Object> dlqMessage = new HashMap<>();
            dlqMessage.put("type", "CARD.REQUEST.ERROR");

            Map<String, String> data = new HashMap<>();
            data.put("userId", userId);
            data.put("request", type);
            data.put("error", originalError.getMessage());

            dlqMessage.put("data", data);

            String messageBody = objectMapper.writeValueAsString(dlqMessage);

            SendMessageRequest sendMsgRequest = SendMessageRequest.builder()
                    .queueUrl(QUEUE_URL_CARD_DLQ)
                    .messageBody(messageBody)
                    .build();

            sqsClient.sendMessage(sendMsgRequest);

            logger.log("Sent failed card request (" + type + ") to DLQ: " + messageBody);
        } catch (Exception ex) {
            logger.log("Critical: Failed to send to DLQ → " + ex.getMessage());
        }
    }

    private String hashPassword(String password) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] encodeHash = digest.digest(password.getBytes());
            StringBuilder hexString = new StringBuilder(2 * encodeHash.length);
            for (byte b : encodeHash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (Exception e) {
            throw new RuntimeException("Error hashing password", e);
        }
    }
}
