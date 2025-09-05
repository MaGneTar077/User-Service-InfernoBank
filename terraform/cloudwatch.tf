variable "lambda_name" {
  description = "Nombre de la función Lambda (se usará para el log group)"
  type        = string
  default     = "upload-avatar-user-lambda"
}

variable "retention_in_days" {
  description = "Días de retención de logs en CloudWatch"
  type        = number
  default     = 14
}

# Log Group para Lambda (nombre idéntico al de la función)
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.lambda_name}"
  retention_in_days = var.retention_in_days
}

# Log Group para API Gateway (ajustado a tu API real)
resource "aws_cloudwatch_log_group" "apigw" {
  name              = "/aws/apigateway/user-api/${var.stage}"
  retention_in_days = var.retention_in_days
}

output "lambda_log_group_name" {
  value = aws_cloudwatch_log_group.lambda.name
}

output "lambda_log_group_arn" {
  value = aws_cloudwatch_log_group.lambda.arn
}

output "apigw_log_group_name" {
  value = aws_cloudwatch_log_group.apigw.name
}

output "apigw_log_group_arn" {
  value = aws_cloudwatch_log_group.apigw.arn
}

resource "aws_api_gateway_method_settings" "profile_avatar_stage_all" {
  rest_api_id = data.aws_api_gateway_rest_api.UserApi.id
  stage_name  = aws_api_gateway_stage.profile_avatar_stage.stage_name

  method_path = "*/*"

  settings {
    metrics_enabled    = true
    logging_level      = "INFO"
    data_trace_enabled = true
  }

  depends_on = [aws_api_gateway_account.account]
}


resource "aws_api_gateway_deployment" "user_api" {
  rest_api_id = data.aws_api_gateway_rest_api.UserApi.id

  triggers = {
    redeployment = sha1(jsonencode(data.aws_api_gateway_rest_api.UserApi))
  }

  lifecycle {
    create_before_destroy = true
  }
}