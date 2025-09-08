variable "lambda_name" {
  description = "Nombre de la función Lambda (se usará para el log group)"
  type        = string
  default     = "GetProfileUser"
}

variable "retention_in_days" {
  description = "Días de retención de logs en CloudWatch"
  type        = number
  default     = 14
}

# Log Group para Lambda
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.lambda_name}"
  retention_in_days = var.retention_in_days
}

# Log Group para API Gateway
resource "aws_cloudwatch_log_group" "apigw" {
  name              = "/aws/apigateway/GetProfileAPI/${aws_api_gateway_stage.get_profile_stage.stage_name}"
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

# Habilitar logs y métricas en el API Gateway
resource "aws_api_gateway_method_settings" "all" {
  rest_api_id = aws_api_gateway_rest_api.get_profile_api.id     # 👈 Nombre real
  stage_name  = aws_api_gateway_stage.get_profile_stage.stage_name  # 👈 Nombre real

  method_path = "*/*"

  settings {
    metrics_enabled    = true
    logging_level      = "INFO"
    data_trace_enabled = true
  }
}
