import middy from "@middy/core";
import { S3Service } from "../s3/s3.js";
import { DynamoService } from "../database/dynamodb.js";
import { schemaMiddleware } from "../middleware/schema.middleware.js";
import Joi from "joi";
// esquema de validación
const uploadSchema = Joi.object({
    image: Joi.string().base64().required(),
    fileType: Joi.string()
        .valid("image/jpeg", "image/png", "image/jpg")
        .required(),
});
const FILE_BUCKET = process.env.FILE_BUCKET;
// servicios
const s3Service = new S3Service();
const dynamoService = new DynamoService();
const baseHandler = async (event) => {
    try {
        const userId = event.pathParameters?.userId;
        if (!userId) {
            return {
                statusCode: 400,
                body: JSON.stringify({ message: "userId is required in path" }),
            };
        }
        // ✅ Parsear el body si viene como string
        let body;
        if (typeof event.body === "string") {
            try {
                body = JSON.parse(event.body);
            }
            catch {
                return {
                    statusCode: 400,
                    body: JSON.stringify({ message: "Invalid JSON body" }),
                };
            }
        }
        else {
            body = event.body || {};
        }
        const { image, fileType } = body;
        // 🚀 Subir a S3
        const { url } = await s3Service.upload({
            data: image,
            contentType: fileType,
            bucket: FILE_BUCKET,
            userId,
        });
        // 💾 Guardar avatar en DynamoDB
        await dynamoService.updateUserAvatar(userId, url);
        return {
            statusCode: 200,
            body: JSON.stringify({
                message: "Avatar uploaded successfully",
                avatarUrl: url,
            }),
        };
    }
    catch (error) {
        console.error("Error at uploadAvatar handler:", error);
        return {
            statusCode: 500,
            body: JSON.stringify({ message: "Internal Server Error" }),
        };
    }
};
// ✅ Middy con validación de esquema
export const handler = middy(baseHandler).use(schemaMiddleware(uploadSchema));
//# sourceMappingURL=uploadAvatar.js.map