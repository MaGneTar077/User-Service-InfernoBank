

  resource "aws_lambda_function" "update_user" {
  filename         = "${path.module}/../update-user.zip"
  function_name    = var.lambda_name
  handler          = "dist/handler/update_user_lambda.handler" # ajusta según tu build real
  runtime          = "nodejs22.x"
  timeout          = 900
  memory_size      = 256
  role             = aws_iam_role.iam_for_lambda_upload.arn
  source_code_hash = filebase64sha256("${path.module}/../update-user.zip")

  environment {
    variables = {
      NODE_ENV   = "production"
      USER_TABLE = "user-table" # cambia por tu tabla real
      SQS_URL    = aws_sqs_queue.update_user_queue.id
    }
  }
  
}


resource "aws_lambda_permission" "apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.update_user.function_name
  principal     = "apigateway.amazonaws.com"

  # 👇 Autoriza al API específico (API ID y stage)
  source_arn = "${aws_api_gateway_rest_api.user_api.execution_arn}/*/*"
}


resource "aws_iam_role" "iam_for_lambda_upload" {
  name = "iam-for-lambda-upload"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Adjuntar política básica de ejecución de Lambda
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.iam_for_lambda_upload.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# (opcional) Permiso para DynamoDB
resource "aws_iam_role_policy_attachment" "lambda_dynamo_policy" {
  role       = aws_iam_role.iam_for_lambda_upload.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

# (opcional) Permiso para SQS
resource "aws_iam_role_policy_attachment" "lambda_sqs_policy" {
  role       = aws_iam_role.iam_for_lambda_upload.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSQSFullAccess"
}
