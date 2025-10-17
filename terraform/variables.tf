
variable "lambda_get_profile_name" {
  description = "Nombre de la función Lambda para obtener perfil de usuario"
  type        = string
  default     = "GetProfileUserLambda"
}

variable "s3_bucket_name" {
  description = "Bucket S3 para almacenar el ZIP de la función Lambda"
  type        = string
  default     = "lambda-get-profile"
}

variable "user_table_name" {
  type        = string
  description = "Nombre de la tabla DynamoDB de usuarios"
  default     = "user-table"
}

variable "card_table_name"{
  type = string
  description = "nombre de la tabla DynamoDB de tarjetas"
  default = "card-table"
}

variable "file_name" {
  description = "Nombre del archivo ZIP que contiene el código de la función Lambda"
  type        = string
  default     = "get-profile-user-lambda.zip"
}

variable "region" {
  description = "Región AWS donde se desplegará (ej: us-east-1)"
  type        = string
  default     = "us-east-1"
}
variable "lambda_handler" {
  description = "Handler de la función Lambda (archivo.método)"
  type        = string
  default     = "dist/handler/getProfileUser.handler"
}

variable "lambda_runtime" {
  description = "Runtime de la Lambda"
  type        = string
  default     = "nodejs22.x"
}

variable "api_stage_name" {
  description = "Nombre del stage de API Gateway"
  type        = string
  default     = "dev2"
}

