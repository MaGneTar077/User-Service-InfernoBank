
# DynamoDB: Referencia a tabla existente
data "aws_dynamodb_table" "user-table" {
  name = var.user_table_name
}

# API Gateway existente
data "aws_api_gateway_rest_api" "UserApi" {
  name = "user-api"
}
