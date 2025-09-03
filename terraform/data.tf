# Política de confianza para que Lambda asuma el rol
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

# Policy: Lambda puede escribir en DynamoDB
data "aws_iam_policy_document" "lambda_execution" {
    statement {
        effect = "Allow"
        actions = [
        "dynamodb:PutItem",
        "dynamodb:GetItem",
        "dynamodb:Scan"
        ]
        resources = [
        aws_dynamodb_table.UserTable.arn
        ]
    }
}