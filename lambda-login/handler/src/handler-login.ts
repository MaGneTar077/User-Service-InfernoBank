import { APIGatewayProxyHandler } from "aws-lambda";
import jwt, { SignOptions, Secret } from "jsonwebtoken";
import {
  SecretsManagerClient,
  GetSecretValueCommand,
} from "@aws-sdk/client-secrets-manager";

const client = new SecretsManagerClient({});

export const handler: APIGatewayProxyHandler = async (event: any) => {
  console.log("📥 Evento recibido:", event);

  try {
    // 📩 Parsear body de forma segura
    let parsedBody: any = {};

    if (event.body) {
      // Viene desde API Gateway → body es string JSON
      parsedBody =
        typeof event.body === "string" ? JSON.parse(event.body) : event.body;
    } else if (event.email && event.password) {
      // Viene desde consola Lambda (test manual)
      parsedBody = event;
    } else {
      console.warn("⚠️ No se encontró body ni credenciales en el evento");
    }

    const { email, password } = parsedBody || {};
    console.log("📌 Credenciales recibidas:", { email, password });

    if (!email || !password) {
      console.warn("⚠️ Faltan credenciales");
      return {
        statusCode: 400,
        body: JSON.stringify({ message: "Email and password are required" }),
      };
    }

    // 🔐 Validación de credenciales (temporal)
    if (email !== "jane@doe.com" || password !== "1234567890") {
      console.warn("❌ Credenciales inválidas:", { email, password });
      return {
        statusCode: 401,
        body: JSON.stringify({ message: "Invalid credentials" }),
      };
    }

    // 🔑 Recuperar secreto de AWS Secrets Manager
    const secretArn = process.env.JWT_SECRET_ARN!;
    console.log("🔑 Usando secretArn:", secretArn);

    const secretData = await client.send(
      new GetSecretValueCommand({ SecretId: secretArn })
    );

    console.log("✅ Secreto recuperado de Secrets Manager");

    const parsedSecret = JSON.parse(secretData.SecretString || "{}");

    // ✅ Extraer la clave JWT sin importar el formato del JSON
    const secretKey: Secret =
      parsedSecret.JWT_SECRET ||
      parsedSecret.jwtSecret ||
      parsedSecret.jwt_secret;

    if (!secretKey) {
      throw new Error("❌ No se encontró la clave JWT_SECRET en el secreto");
    }

    const signOptions: SignOptions = {
      expiresIn: "1h",
      algorithm: "HS256",
    };

    // 🎟️ Generar JWT con el email
    const token = jwt.sign({ email }, secretKey, signOptions);
    console.log("🎟️ JWT generado correctamente");

    return {
      statusCode: 200,
      body: JSON.stringify({
        message: "Login successful",
        token,
      }),
    };
  } catch (error) {
    console.error("💥 Error en login:", error);
    return {
      statusCode: 500,
      body: JSON.stringify({ message: "Internal server error" }),
    };
  }
};
