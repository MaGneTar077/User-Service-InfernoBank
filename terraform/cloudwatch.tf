# Log Group Lambda
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.lambda_name}"
  retention_in_days = var.retention_in_days
}

# Log Group API Gateway
data "aws_api_gateway_rest_api" "user_api" {
  name = "user-api"
}

resource "aws_cloudwatch_log_group" "apigw" {
  name              = "/aws/apigateway/${data.aws_api_gateway_rest_api.user_api.name}/${var.api_stage_name}"
  retention_in_days = var.retention_in_days
}


resource "aws_iam_role_policy_attachment" "lambda_logs_policy" {
  role       = aws_iam_role.iam_for_lambda_upload.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}


# API Gateway logging/metrics
resource "aws_api_gateway_method_settings" "all" {
  rest_api_id = data.aws_api_gateway_rest_api.user_api.id
  stage_name  = aws_api_gateway_stage.user_stage.stage_name

  method_path = "*/*"

  settings {
    metrics_enabled    = true
    logging_level      = "INFO"
    data_trace_enabled = true
  }
}

# Outputs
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
