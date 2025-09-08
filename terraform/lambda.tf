resource "aws_lambda_function" "get_profile_user" {
  function_name = var.lambda_get_profile_name
  role          = aws_iam_role.get_profile_lambda_role.arn
  handler       = var.lambda_handler
  runtime       = var.lambda_runtime

  s3_bucket = aws_s3_bucket.lambda_bucket.bucket
  s3_key    = aws_s3_object.lambda_zip.key

  memory_size = 512
  timeout     = 30

  depends_on = [
    aws_s3_object.lambda_zip,
    aws_iam_role_policy_attachment.get_profile_attach,
    aws_iam_role_policy_attachment.lambda_basic_execution
  ]
}
