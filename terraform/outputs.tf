output "api_endpoint" { 
  description = "URL pública para GET /profile/{user_id}"
  value       = "https://${aws_api_gateway_rest_api.get_profile_api.id}.execute-api.${var.region}.amazonaws.com/${aws_api_gateway_stage.get_profile_stage.stage_name}/profile/{user_id}"
}

output "lambda_arn" {
  description = "ARN de la Lambda GetProfileUser (Node.js 22.x)"
  value       = aws_lambda_function.get_profile_user.arn
}

output "s3_bucket" {
  description = "Bucket donde se subió el ZIP de la Lambda"
  value       = aws_s3_bucket.lambda_bucket.bucket
}
