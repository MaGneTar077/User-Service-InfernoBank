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

# Policy: Lambda puede escribir en DynamoDB y enviar mensajes a SQS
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

  statement {
    effect = "Allow"
    actions = [
      "sqs:SendMessage"
    ]
    resources = [
      aws_sqs_queue.notification_sqs.arn,
      aws_sqs_queue.card_sqs.arn,
      aws_sqs_queue.card_dlq.arn
    ]
  }
}