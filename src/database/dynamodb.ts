import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import {
  DynamoDBDocumentClient,
  GetCommand,
  ScanCommand
} from "@aws-sdk/lib-dynamodb";

const client = new DynamoDBClient({ region: "us-east-1" });
const docClient = DynamoDBDocumentClient.from(client);

const USER_TABLE = process.env.USER_TABLE || "user-table";
const CARD_TABLE = process.env.CARD_TABLE || "card-table";

export const getUserById = async (uuid: string) => {
  const result = await docClient.send(
    new GetCommand({
      TableName: USER_TABLE,
      Key: { uuid },
    })
  );

  return result.Item || null;
};

export const getCardsByUserId = async (userId: string) => {
  const command = new ScanCommand({
    TableName: CARD_TABLE,
    FilterExpression: "userId = :userId",
    ExpressionAttributeValues: {
      ":userId": userId,
    },
  });

  const result = await docClient.send(command);
  return result.Items || [];
};
