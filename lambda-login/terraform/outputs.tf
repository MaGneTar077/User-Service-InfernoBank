output "login_api_url" {
  value = "https://${data.aws_api_gateway_rest_api.user_api.id}.execute-api.${var.region}.amazonaws.com/${var.stage_name}/login"
}
