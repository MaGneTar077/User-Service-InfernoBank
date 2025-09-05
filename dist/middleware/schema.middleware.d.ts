import { MiddlewareObj } from "@middy/core";
import { APIGatewayEvent, APIGatewayProxyResult } from "aws-lambda";
import Joi from "joi";
export declare const schemaMiddleware: (schema: Joi.ObjectSchema) => MiddlewareObj<APIGatewayEvent, APIGatewayProxyResult>;
//# sourceMappingURL=schema.middleware.d.ts.map