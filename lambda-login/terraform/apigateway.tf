# 🔹 API existente
data "aws_api_gateway_rest_api" "user_api" {
  name = var.api_name
}

# 🔹 Recurso /login
resource "aws_api_gateway_resource" "login_resource" {
  rest_api_id = data.aws_api_gateway_rest_api.user_api.id
  parent_id   = data.aws_api_gateway_rest_api.user_api.root_resource_id
  path_part   = "login"
}

resource "aws_api_gateway_method" "login_post" {
  rest_api_id   = data.aws_api_gateway_rest_api.user_api.id
  resource_id   = aws_api_gateway_resource.login_resource.id
  http_method   = "POST"
  authorization = "NONE"  # o "AWS_IAM", según tu configuración
}


# 🔹 Integración con Lambda
resource "aws_api_gateway_integration" "login_integration" {
  rest_api_id             = data.aws_api_gateway_rest_api.user_api.id
  resource_id             = aws_api_gateway_resource.login_resource.id
  http_method             = aws_api_gateway_method.login_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.login_lambda.invoke_arn
}

# 🔹 Permiso Lambda para API Gateway
resource "aws_lambda_permission" "apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvokeLogin"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.login_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${data.aws_api_gateway_rest_api.user_api.execution_arn}/*/*"
}

# 🔹 Deployment para que los cambios se reflejen en el stage dev
resource "aws_api_gateway_deployment" "login_deployment" {
  rest_api_id = data.aws_api_gateway_rest_api.user_api.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.login_resource.id,
      aws_api_gateway_method.login_post.id,
      aws_api_gateway_integration.login_integration.id
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

# 🔹 Stage dev existente
resource "aws_api_gateway_stage" "dev" {
  stage_name    = "dev"
  rest_api_id   = data.aws_api_gateway_rest_api.user_api.id
  deployment_id = aws_api_gateway_deployment.login_deployment.id
}

