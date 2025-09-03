package org.example;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.LambdaLogger;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import software.amazon.awssdk.services.dynamodb.DynamoDbClient;
import software.amazon.awssdk.services.dynamodb.model.AttributeValue;
import software.amazon.awssdk.services.dynamodb.model.PutItemRequest;

import java.security.MessageDigest;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

public class RegisterUserLambda implements RequestHandler<Map<String, Object>, Map<String, Object>> {

    private final DynamoDbClient dynamoDb = DynamoDbClient.create();
    private static final String TABLE_NAME = "user-table";


    @Override
    public Map<String, Object> handleRequest(Map<String, Object> input, Context context) {

        LambdaLogger logger = context.getLogger();
        logger.log("Received input: " + input);

        String uuid = UUID.randomUUID().toString();
        String name = (String) input.get("name");
        String lastName = (String) input.get("lastName");
        String email = (String) input.get("email");
        String password = (String) input.get("password");
        String document = (String) input.get("document");
        String hashedPassword = hashPassword(password);

        Map<String, AttributeValue> item = new HashMap<>();
        item.put("id", AttributeValue.builder().s(uuid).build());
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

        Map<String, Object> response = new HashMap<>();
        response.put("statusCode", 200);
        response.put("body", "User registered with ID: " + uuid);

        return response;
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
