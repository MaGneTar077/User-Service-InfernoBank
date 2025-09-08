import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, GetCommand } from "@aws-sdk/lib-dynamodb";

const client = new DynamoDBClient({ region: "us-east-1" }); // 👈 asegúrate de poner la región correcta
const docClient = DynamoDBDocumentClient.from(client);

const TABLE_NAME = process.env.USER_TABLE || "user-table"; // Nombre de la tabla

export const getUserById = async (uuid: string) => {
  const result = await docClient.send(
    new GetCommand({
      TableName: TABLE_NAME,
      Key: { uuid }, // 👈 CORRECTO, coincide con tu PK real
    })
  );

  return result.Item || null;
};
