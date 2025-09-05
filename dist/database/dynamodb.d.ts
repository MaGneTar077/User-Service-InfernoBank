export declare class DynamoService {
    private readonly client;
    private readonly tableName;
    /**
     * Actualiza el avatar de un usuario en DynamoDB
     */
    updateUserAvatar(userId: string, avatarUrl: string): Promise<Record<string, any> | undefined>;
}
//# sourceMappingURL=dynamodb.d.ts.map