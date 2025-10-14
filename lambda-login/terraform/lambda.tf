# 🔹 Lambda function
resource "aws_lambda_function" "login_lambda" {
  function_name    = var.lambda_name
  role             = aws_iam_role.lambda_exec.arn
  handler          = "dist/handler-login.handler"
  runtime          = "nodejs18.x"

  filename         = "${path.module}/../login-lambda.zip"
  source_code_hash = filebase64sha256("${path.module}/../login-lambda.zip")

  # 🔑 Variables de entorno para el handler
  environment {
    variables = {
      JWT_SECRET_ARN = data.aws_secretsmanager_secret.jwt_secret.arn
      TABLE_NAME     = "user-table"
      REGION         = "us-east-1"
      STAGE          = "dev"
    }
  }
}
