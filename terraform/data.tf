# Política de confianza para Lambda
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Referencia a la tabla DynamoDB existente
data "aws_dynamodb_table" "user_table" {
  name = var.user_table_name
}

# Documento de política: acceso a DynamoDB + logs
data "aws_iam_policy_document" "lambda_execution" {
  statement {
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:Query",
      "dynamodb:Scan"
    ]
    resources = [
      data.aws_dynamodb_table.user_table.arn
    ]
  }

  # Permisos para escribir logs en CloudWatch
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["*"]
  }
}
