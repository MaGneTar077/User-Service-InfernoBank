terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.3.0"
}

# Rol para Lambda
resource "aws_iam_role" "iam_for_lambda" {
  name = "execution_role_lambda"

  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Adjuntar la policy básica de ejecución de Lambda
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Crear Lambda
resource "aws_lambda_function" "lambdaSaludar" {
  function_name = var.lambda_name
  filename      = abspath("${path.module}/../saludar/LambdaSaludar/target/${var.file_name}")
  handler       = "org.example.SaludarHandler::handleRequest"
  runtime       = "java17"
  timeout       = 15
  memory_size   = 512
  role          = aws_iam_role.iam_for_lambda.arn

  # Verificación de cambios en el JAR
  source_code_hash = filebase64sha256(abspath("${path.module}/../saludar/LambdaSaludar/target/${var.file_name}"))
}
