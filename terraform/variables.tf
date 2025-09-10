variable "lambda_name" {
  description = "Nombre de la función Lambda"
  type        = string
  default     = "update-user-lmb"
}

variable "retention_in_days" {
  description = "Días de retención de logs en CloudWatch"
  type        = number
  default     = 14
}

variable "api_stage_name" {
  description = "Nombre del stage de API Gateway"
  type        = string
  default     = "prod"
}

variable "s3_bucket_name" {
  type    = string
  default = "update-user-lambda-bucket"
}

variable "sqs_queue_name" {
  type    = string
  default = "update-user-queue"
}

variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}
