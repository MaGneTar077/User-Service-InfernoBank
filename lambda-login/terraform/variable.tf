variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "lambda_name" {
  description = "Nombre de la Lambda de login"
  type        = string
  default     = "login-lambda"
}

variable "user_table" {
  description = "Nombre de la tabla DynamoDB de usuarios existente"
  type        = string
  default     = "UsersTable" # 👈 cambia esto por el nombre real de tu tabla
}

variable "api_name" {
  description = "Nombre de la API Gateway existente"
  type        = string
  default     = "user-api" # 👈 asegúrate que coincide con el nombre real de tu API
}

variable "stage_name" {
  description = "Nombre del stage de API Gateway"
  type        = string
  default     = "dev"
}
