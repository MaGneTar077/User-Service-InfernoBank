# 🔹 Obtener cuenta actual
data "aws_caller_identity" "current" {}

# 🔹 Rol que Lambda asumirá
resource "aws_iam_role" "get_profile_lambda_role" {
  name               = "${var.lambda_get_profile_name}-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# 🔹 Política custom: DynamoDB + logs
resource "aws_iam_policy" "get_profile_policy" {
  name        = "${var.lambda_get_profile_name}-policy"
  description = "Permite a la Lambda leer en DynamoDB y escribir logs en CloudWatch"
  policy      = data.aws_iam_policy_document.lambda_execution.json
}

# 🔹 Adjuntar política custom al rol
resource "aws_iam_role_policy_attachment" "get_profile_attach" {
  role       = aws_iam_role.get_profile_lambda_role.name
  policy_arn = aws_iam_policy.get_profile_policy.arn
}

# 🔹 Adjuntar policy administrada AWS para logs básicos de Lambda
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.get_profile_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# 🔹 Permisos directos para DynamoDB (tabla Users)
resource "aws_iam_role_policy" "lambda_dynamodb_policy" {
  name = "GetProfileUserLambdaDynamoDBPolicy"
  role = aws_iam_role.get_profile_lambda_role.id  # 👈 corregido aquí

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "dynamodb:GetItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ],
        Resource = [
          "arn:aws:dynamodb:us-east-1:${data.aws_caller_identity.current.account_id}:table/Users",
          "arn:aws:dynamodb:us-east-1:${data.aws_caller_identity.current.account_id}:table/Users/index/*",
           "arn:aws:dynamodb:us-east-1:${data.aws_caller_identity.current.account_id}:table/card-table",
          "arn:aws:dynamodb:us-east-1:${data.aws_caller_identity.current.account_id}:table/card-table/index/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy" "lambda_s3_access" {
  name = "GetProfileUserLambdaS3Access"
  role = aws_iam_role.get_profile_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ],
        Resource = [
          "arn:aws:s3:::files-bucket-storage-23",
          "arn:aws:s3:::files-bucket-storage-23/*"
        ]
      }
    ]
  })
}
