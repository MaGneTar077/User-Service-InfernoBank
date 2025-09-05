import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, UpdateCommand, } from "@aws-sdk/lib-dynamodb";
export class DynamoService {
    client = DynamoDBDocumentClient.from(new DynamoDBClient({}), {
        marshallOptions: {
            convertClassInstanceToMap: true,
            removeUndefinedValues: true,
        },
    });
    tableName = "user-table";
    /**
     * Actualiza el avatar de un usuario en DynamoDB
     */
    async updateUserAvatar(userId, avatarUrl) {
        try {
            const response = await this.client.send(new UpdateCommand({
                TableName: this.tableName,
                Key: { uuid: userId },
                UpdateExpression: "SET avatarUrl = :avatarUrl",
                ExpressionAttributeValues: {
                    ":avatarUrl": avatarUrl,
                },
                ReturnValues: "ALL_NEW",
            }));
            return response.Attributes; // devuelve el registro actualizado
        }
        catch (error) {
            console.error("❌ Error al actualizar avatar en DynamoDB:", error);
            throw error;
        }
    }
}
//# sourceMappingURL=dynamodb.js.map