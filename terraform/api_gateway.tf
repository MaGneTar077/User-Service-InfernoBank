# ==========================
# Recurso /profile
# ==========================
resource "aws_api_gateway_resource" "profile" {
  rest_api_id = data.aws_api_gateway_rest_api.UserApi.id
  parent_id   = data.aws_api_gateway_rest_api.UserApi.root_resource_id
  path_part   = "profile"
}

# ==========================
# Recurso /profile/{user_id}
# ==========================
resource "aws_api_gateway_resource" "profile_user" {
  rest_api_id = data.aws_api_gateway_rest_api.UserApi.id
  parent_id   = aws_api_gateway_resource.profile.id
  path_part   = "{userId}"
}

# ==========================
# Recurso /profile/{user_id}/avatar
# ==========================
resource "aws_api_gateway_resource" "profile_avatar" {
  rest_api_id = data.aws_api_gateway_rest_api.UserApi.id
  parent_id   = aws_api_gateway_resource.profile_user.id
  path_part   = "avatar"
}

# ==========================
# Método POST
# ==========================
resource "aws_api_gateway_method" "profile_avatar_post" {
  resource_id   = aws_api_gateway_resource.profile_avatar.id
  rest_api_id   = data.aws_api_gateway_rest_api.UserApi.id
  http_method   = "POST"
  authorization = "NONE"
}

# ==========================
# Integración Lambda
# ==========================
resource "aws_api_gateway_integration" "profile_avatar_integration" {
  rest_api_id             = data.aws_api_gateway_rest_api.UserApi.id
  resource_id             = aws_api_gateway_resource.profile_avatar.id
  http_method             = aws_api_gateway_method.profile_avatar_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.UploadProfileImageLmb.invoke_arn
}

# ==========================
# Permisos Lambda para API Gateway
# ==========================
resource "aws_lambda_permission" "profile_avatar_permission" {
  statement_id  = "AllowExecutionFromAPIGatewayProfileAvatar"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.UploadProfileImageLmb.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${data.aws_api_gateway_rest_api.UserApi.execution_arn}/*/*"
}

# ==========================
# Deployment y Stage
# ==========================
resource "aws_api_gateway_deployment" "profile_avatar_deployment" {
  rest_api_id = data.aws_api_gateway_rest_api.UserApi.id
  depends_on = [
    aws_api_gateway_integration.profile_avatar_integration,
    aws_lambda_permission.profile_avatar_permission
  ]
}

# ==========================
# Stage con logs habilitados
# ==========================
resource "aws_api_gateway_stage" "profile_avatar_stage" {
  rest_api_id   = data.aws_api_gateway_rest_api.UserApi.id
  deployment_id = aws_api_gateway_deployment.profile_avatar_deployment.id
  stage_name    = var.stage

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.apigw.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      caller         = "$context.identity.caller"
      user           = "$context.identity.user"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      resourcePath   = "$context.resourcePath"
      status         = "$context.status"
      protocol       = "$context.protocol"
      responseLength = "$context.responseLength"
    })
  }

  depends_on = [aws_api_gateway_account.account]
}


# ==========================
# Output con URL final
# ==========================
output "uploadProfileApiUrl" {
  value = "https://${data.aws_api_gateway_rest_api.UserApi.id}.execute-api.${var.region}.amazonaws.com/${var.stage}${aws_api_gateway_resource.profile_avatar.path}"
}

# ==========================
# Lookup del rol existente
# ==========================
data "aws_iam_role" "apigw_cloudwatch" {
  name = "apigateway-cloudwatch-role"
}

# ==========================
# Adjuntar política al rol
# ==========================
resource "aws_iam_role_policy_attachment" "apigw_cloudwatch_attach" {
  role       = data.aws_iam_role.apigw_cloudwatch.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
}

# ==========================
# Configuración de API Gateway Account
# ==========================
resource "aws_api_gateway_account" "account" {
  cloudwatch_role_arn = data.aws_iam_role.apigw_cloudwatch.arn
}
