import { MiddlewareObj } from "@middy/core";
import { APIGatewayEvent, APIGatewayProxyResult } from "aws-lambda";
import createHttpError from "http-errors";
import Joi from "joi";

// Esquema del body (ya no lleva userId aquí)
const uploadAvatarBodySchema = Joi.object({
  image: Joi.string().base64().required(),
  fileType: Joi.string()
    .valid("image/jpeg", "image/png", "image/jpg")
    .required(),
});

// Esquema de path parameters (solo userId)
const uploadAvatarPathSchema = Joi.object({
  userId: Joi.string().required(),
});

export const schemaMiddleware = (
  schema: Joi.ObjectSchema
): MiddlewareObj<APIGatewayEvent, APIGatewayProxyResult> => {
  return {
    before(request) {
      let body: any;

      // Parsear body si viene como string
      if (typeof request.event.body === "string") {
        try {
          body = JSON.parse(request.event.body);
        } catch {
          throw new createHttpError.BadRequest("Invalid JSON format in request body");
        }
      } else {
        body = request.event.body || {};
      }

      // ✅ Validamos el body
      const { error: bodyError, value: bodyValue } = uploadAvatarBodySchema.validate(
        body,
        { abortEarly: false }
      );

      if (bodyError) {
        throw new createHttpError.BadRequest(
          JSON.stringify({
            msg: "Invalid body input",
            details: bodyError.details.map((d) => d.message),
          })
        );
      }

      // ✅ Validamos los pathParameters (userId)
      const { error: pathError, value: pathValue } = uploadAvatarPathSchema.validate(
        request.event.pathParameters || {},
        { abortEarly: false }
      );

      if (pathError) {
        throw new createHttpError.BadRequest(
          JSON.stringify({
            msg: "Invalid path input",
            details: pathError.details.map((d) => d.message),
          })
        );
      }

      // Guardar datos validados
      (request.event as any).body = bodyValue;
      (request.event as any).pathParameters = pathValue;
    },
  };
};
