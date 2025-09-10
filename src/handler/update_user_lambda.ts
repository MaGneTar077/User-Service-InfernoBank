import { DynamoDBClient, UpdateItemCommand } from "@aws-sdk/client-dynamodb";
import { SQSClient, SendMessageCommand } from "@aws-sdk/client-sqs";

const dynamoDB = new DynamoDBClient({});
const sqs = new SQSClient({});

export const handler = async (event: any = {}): Promise<any> => {
  console.log("EVENT:", JSON.stringify(event, null, 2));

  try {
    // El userId viene del path
    const userId = event.pathParameters?.userId;
    if (!userId) {
      return {
        statusCode: 400,
        body: JSON.stringify({ message: "Missing userId in path" }),
      };
    }

    // El body tiene los campos a actualizar
    const body = event.body ? JSON.parse(event.body) : {};
    const { address, phone } = body;

    if (!address && !phone) {
      return {
        statusCode: 400,
        body: JSON.stringify({ message: "Nothing to update" }),
      };
    }

    // Construimos la UpdateExpression dinámicamente
    let updateExp = "SET";
    const expAttrNames: any = {};
    const expAttrValues: any = {};

    if (address) {
      updateExp += " #address = :address,";
      expAttrNames["#address"] = "address";
      expAttrValues[":address"] = { S: address };
    }
    if (phone) {
      updateExp += " #phone = :phone,";
      expAttrNames["#phone"] = "phone";
      expAttrValues[":phone"] = { S: phone };
    }

    // Quitamos la coma final
    updateExp = updateExp.replace(/,$/, "");

    const updateCommand = new UpdateItemCommand({
      TableName: process.env.USER_TABLE || "user-table",
      Key: { uuid: { S: userId } }, // 👈 usar "uuid" como PK
      UpdateExpression: updateExp,
      ExpressionAttributeNames: expAttrNames,
      ExpressionAttributeValues: expAttrValues,
      ReturnValues: "ALL_NEW",
    });

    const result = await dynamoDB.send(updateCommand);

    // Enviar evento a SQS (opcional)
    if (process.env.SQS_URL) {
      await sqs.send(
        new SendMessageCommand({
          QueueUrl: process.env.SQS_URL,
          MessageBody: JSON.stringify({
            userId,
            action: "UPDATED_USER",
            timestamp: new Date().toISOString(),
          }),
        })
      );
    }

    return {
      statusCode: 200,
      body: JSON.stringify({
        message: "User updated",
        data: result.Attributes,
      }),
    };
  } catch (error: any) {
    console.error("Error in Lambda:", error);
    return {
      statusCode: 500,
      body: JSON.stringify({
        message: "Error interno",
        error: error.message,
      }),
    };
  }
};
