// handler/getProfileUser.ts
import { APIGatewayProxyEvent, APIGatewayProxyResult } from "aws-lambda";
import { getUserById } from "../database/dynamodb";
import { getObjectSignedUrl } from "../s3/s3";
import { userIdMiddleware } from "../middleware/schema.middleware";

export const handler = async (
  event: APIGatewayProxyEvent
): Promise<APIGatewayProxyResult> => {
  try {
    // 1️⃣ Extraer userId del path
    const userId = event.pathParameters?.userId;

    // 2️⃣ Validar userId usando middleware
    const validation = userIdMiddleware(userId);
    if (!validation.valid) {
      return {
        statusCode: 400,
        body: JSON.stringify({ message: validation.message }),
      };
    }

    // 3️⃣ Buscar usuario en DynamoDB
    const user = await getUserById(userId!);

    if (!user) {
      return {
        statusCode: 404,
        body: JSON.stringify({ message: "Usuario no encontrado" }),
      };
    }

    // 4️⃣ Generar URL firmada de avatar (si existe)
    let avatarUrl: string | null = null;
    if (user.avatarKey) {
      avatarUrl = await getObjectSignedUrl(user.avatarKey);
    }

    // 5️⃣ Retornar respuesta final
    return {
      statusCode: 200,
      body: JSON.stringify({ ...user, avatarUrl }),
    };
  } catch (error) {
    console.error("Error en GetProfileUser:", error);
    return {
      statusCode: 500,
      body: JSON.stringify({ message: "Error interno del servidor" }),
    };
  }
};
