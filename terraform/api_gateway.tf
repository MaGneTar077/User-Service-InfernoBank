# --- API Gateway REST API ---
resource "aws_api_gateway_rest_api" "get_profile_api" {
  name        = "GetProfileAPI"
  description = "API para obtener el perfil de usuario"
}

resource "aws_api_gateway_resource" "profile" {
  rest_api_id = aws_api_gateway_rest_api.get_profile_api.id
  parent_id   = aws_api_gateway_rest_api.get_profile_api.root_resource_id
  path_part   = "profile"
}

resource "aws_api_gateway_resource" "profile_user" {
  rest_api_id = aws_api_gateway_rest_api.get_profile_api.id
  parent_id   = aws_api_gateway_resource.profile.id
  path_part   = "{userId}"
}

resource "aws_api_gateway_method" "get_profile_method" {
  rest_api_id   = aws_api_gateway_rest_api.get_profile_api.id
  resource_id   = aws_api_gateway_resource.profile_user.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "get_profile_integration" {
  rest_api_id             = aws_api_gateway_rest_api.get_profile_api.id
  resource_id             = aws_api_gateway_resource.profile_user.id
  http_method             = aws_api_gateway_method.get_profile_method.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.get_profile_user.invoke_arn
}

resource "aws_api_gateway_deployment" "get_profile_deployment" {
  rest_api_id = aws_api_gateway_rest_api.get_profile_api.id
  depends_on  = [aws_api_gateway_integration.get_profile_integration]
}

resource "aws_api_gateway_stage" "get_profile_stage" {
  rest_api_id   = aws_api_gateway_rest_api.get_profile_api.id
  deployment_id = aws_api_gateway_deployment.get_profile_deployment.id
  stage_name    = var.api_stage_name
}

resource "aws_lambda_permission" "api_gateway_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_profile_user.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.get_profile_api.execution_arn}/*/*"
}
