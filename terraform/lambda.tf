resource "aws_lambda_function" "UploadProfileImageLmb" {
  filename         = "${path.module}/../lambda.zip"
  function_name    = var.lambda_name_avatar
  handler          = "dist/handler/uploadAvatar.handler"
  runtime          = "nodejs20.x"
  timeout          = 900
  memory_size      = 256
  role             = aws_iam_role.iam_for_lambda_upload.arn
  source_code_hash = filebase64sha256("${path.module}/../lambda.zip")

  environment {
    variables = {
      DYNAMO_USER_TABLE = data.aws_dynamodb_table.user-table.name
      FILE_BUCKET       = aws_s3_bucket.FileBucket.bucket
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_policy_for_upload
  ]
}
