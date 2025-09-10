output "api_invoke_url" {
  description = "Invoke URL de API Gateway para probar en Postman"
  value       = "https://${aws_api_gateway_rest_api.user_api.id}.execute-api.${var.region}.amazonaws.com/${aws_api_gateway_stage.user_stage.stage_name}/profile/{user_id}"
}
