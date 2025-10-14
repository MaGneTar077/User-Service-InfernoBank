// handler/getProfileUser.ts
import { APIGatewayProxyEvent, APIGatewayProxyResult } from "aws-lambda";
import { getUserById } from "../database/dynamodb";
import { getObjectSignedUrl } from "../s3/s3";
import { userIdMiddleware } from "../middleware/schema.middleware";



const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

export const handler = async (
  event: APIGatewayProxyEvent
): Promise<APIGatewayProxyResult> => {
  try {
    if (event.httpMethod === "OPTIONS") {
      return {
        statusCode: 200,
        headers: corsHeaders,
        body: JSON.stringify({ message: "CORS preflight OK" }),
      };
    }

    const userId = event.pathParameters?.userId;
    const validation = userIdMiddleware(userId);

    if (!validation.valid) {
      return {
        statusCode: 400,
        headers: corsHeaders,
        body: JSON.stringify({ message: validation.message }),
      };
    }

    const user = await getUserById(userId!);
    if (!user) {
      return {
        statusCode: 404,
        headers: corsHeaders,
        body: JSON.stringify({ message: "Usuario no encontrado" }),
      };
    }

     let avatarUrl: string | null = null;

    // Si ya tiene avatarUrl guardado (una URL completa), úsalo directamente
    if (user.avatarUrl && user.avatarUrl.startsWith("http")) {
      avatarUrl = user.avatarUrl;
    }
    // Si solo tiene la key (por ejemplo: nombre de archivo), generamos la URL firmada
    else if (user.avatarKey) {
      avatarUrl = await getObjectSignedUrl(user.avatarKey);
    }

    return {
      statusCode: 200,
      headers: corsHeaders,
      body: JSON.stringify({ ...user, avatarUrl }),
    };
  } catch (error) {
    console.error("Error en GetProfileUser:", error);
    return {
      statusCode: 500,
      headers: corsHeaders,
      body: JSON.stringify({ message: "Error interno del servidor" }),
    };
  }
};

