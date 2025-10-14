resource "aws_lambda_function" "get_profile_user" {
  function_name = var.lambda_get_profile_name
  role          = aws_iam_role.get_profile_lambda_role.arn
  handler       = var.lambda_handler
  runtime       = var.lambda_runtime

  # 👇 Ruta local al ZIP generado
  filename         = "../lambda.zip"
  source_code_hash = filebase64sha256("../lambda.zip")

  environment {
    variables = {
      AVATAR_BUCKET = "files-bucket-storage-23"
    }
  }

  timeout = 15
  memory_size = 256
}
