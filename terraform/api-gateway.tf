# Tu API existente (ya importada con ipaxpd37s2)
resource "aws_api_gateway_rest_api" "user_api" {
  name        = "user-api"
  description = "API para registrar y actualizar usuarios"
}

# Recurso padre: /profile
# Recurso padre: /profile (ya existe, solo referencia)
resource "aws_api_gateway_resource" "profile" {
  rest_api_id = aws_api_gateway_rest_api.user_api.id
  parent_id   = aws_api_gateway_rest_api.user_api.root_resource_id
  path_part   = "PROFILE"

  lifecycle {
    ignore_changes = all # 👈 Terraform no lo tocará
  }
}


# Subrecurso: /profile/{user_id}
resource "aws_api_gateway_resource" "profile_user" {
  rest_api_id = aws_api_gateway_rest_api.user_api.id
  parent_id   = aws_api_gateway_resource.profile.id
  path_part   = "{userId}"
}

# Método PUT para /profile/{user_id}
resource "aws_api_gateway_method" "put_profile_user" {
  rest_api_id   = aws_api_gateway_rest_api.user_api.id
  resource_id   = aws_api_gateway_resource.profile_user.id
  http_method   = "PUT"
  authorization = "NONE"
}

# Integración con Lambda
resource "aws_api_gateway_integration" "put_integration" {
  rest_api_id             = aws_api_gateway_rest_api.user_api.id
  resource_id             = aws_api_gateway_resource.profile_user.id
  http_method             = aws_api_gateway_method.put_profile_user.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.update_user.invoke_arn
}

# Deployment
resource "aws_api_gateway_deployment" "user_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.user_api.id

  depends_on = [
    aws_api_gateway_integration.put_integration
  ]
}

# Stage prod
resource "aws_api_gateway_stage" "user_stage" {
  stage_name    = "prod"
  rest_api_id   = aws_api_gateway_rest_api.user_api.id
  deployment_id = aws_api_gateway_deployment.user_api_deployment.id
}
