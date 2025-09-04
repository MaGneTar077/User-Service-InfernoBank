terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.3.0"
}

# Rol para Lambda
resource "aws_iam_role" "iam_for_lambda" {
  name = "execution_role_lambda"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Adjuntar la policy básica de ejecución de Lambda
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Policy custom para DynamoDB y SQS
resource "aws_iam_role_policy" "iam_policy_for_lambda" {
  name   = "lambda_dynamodb_sqs_policy"
  role   = aws_iam_role.iam_for_lambda.id
  policy = data.aws_iam_policy_document.lambda_execution.json
}

# DynamoDB Table
resource "aws_dynamodb_table" "UserTable" {
  name         = "user-table"
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "uuid"

  attribute {
    name = "uuid"
    type = "S"
  }
}

# SQS Queue para notificaciones
resource "aws_sqs_queue" "notification_sqs" {
  name                       = var.sqs_notification_name
  visibility_timeout_seconds = 30
}

# SQS Queue para creación de tarjetas
resource "aws_sqs_queue" "card_sqs" {
  name                       = var.sqs_card_name
  visibility_timeout_seconds = 30
}

# SQS Queue DLQ para errores en creación de tarjetas
resource "aws_sqs_queue" "card_dlq" {
  name                       = var.sqs_card_dlq_name
  visibility_timeout_seconds = 30
}


# Crear Lambda
resource "aws_lambda_function" "register-user-lambda" {
  function_name = var.lambda_name
  filename      = abspath("${path.module}/../register-user-lambda/target/${var.file_name}")
  handler       = "org.example.RegisterUserLambda::handleRequest"
  runtime       = "java17"
  timeout       = 15
  memory_size   = 512
  role          = aws_iam_role.iam_for_lambda.arn

  # Verificación de cambios en el JAR
  source_code_hash = filebase64sha256(abspath("${path.module}/../register-user-lambda/target/${var.file_name}"))

  # Agregamos la URL de la cola como variable de entorno
  environment {
    variables = {
      SQS_QUEUE_URL_NOTIFICATION = aws_sqs_queue.notification_sqs.url
      SQS_QUEUE_URL_CARD         = aws_sqs_queue.card_sqs.url
      SQS_QUEUE_URL_CARD_DLQ     = aws_sqs_queue.card_dlq.url
    }
  }
}

# API Gateway
resource "aws_api_gateway_rest_api" "UserApi" {
  name        = "user-api"
  description = "API para registrar usuarios"
}

# Resource /user
resource "aws_api_gateway_resource" "user_resource" {
  rest_api_id = aws_api_gateway_rest_api.UserApi.id
  parent_id   = aws_api_gateway_rest_api.UserApi.root_resource_id
  path_part   = "user"
}

# POST /user
resource "aws_api_gateway_method" "post_user" {
  rest_api_id   = aws_api_gateway_rest_api.UserApi.id
  resource_id   = aws_api_gateway_resource.user_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

# Integración API Gateway con Lambda
resource "aws_api_gateway_integration" "post_user_integration" {
  rest_api_id             = aws_api_gateway_rest_api.UserApi.id
  resource_id             = aws_api_gateway_resource.user_resource.id
  http_method             = aws_api_gateway_method.post_user.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.register-user-lambda.invoke_arn
}

# Permiso para API Gateway invocar Lambda
resource "aws_lambda_permission" "allow_apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.register-user-lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.UserApi.execution_arn}/*/*"
}

# Despliegue de la API
resource "aws_api_gateway_deployment" "api_deployment" {
  depends_on  = [aws_api_gateway_integration.post_user_integration]
  rest_api_id = aws_api_gateway_rest_api.UserApi.id
}

# Stage de la API (dev)
resource "aws_api_gateway_stage" "dev_stage" {
  deployment_id = aws_api_gateway_deployment.api_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.UserApi.id
  stage_name    = var.stage
}

# Output de la URL final
output "api_url" {
  value = "${aws_api_gateway_stage.dev_stage.invoke_url}/user"
}

# Output de las SQS
output "notification_sqs_url" {
  value = aws_sqs_queue.notification_sqs.url
}

output "card_sqs_url" {
  value = aws_sqs_queue.card_sqs.url
}

output "card_dlq_url" {
  value = aws_sqs_queue.card_dlq.url
}