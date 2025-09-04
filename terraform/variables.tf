variable "lambda_name" {
  description = "Nombre de la funcion Lambda"
  type        = string
  default     = "RegisterUserLambda"
}

variable "stage" {
    type        = string
    description = "Stage del despliegue"
    default     = "dev"
}

variable "file_name" {
  type = string
  default = "register-user-lambda-1.0-SNAPSHOT.jar"
  description = "Nombre del archivo JAR que contiene el código de la función Lambda"
}

variable "sqs_notification_name" {
  type        = string
  description = "Nombre de la cola SQS para notificaciones"
  default     = "notification-email-sqs"
}