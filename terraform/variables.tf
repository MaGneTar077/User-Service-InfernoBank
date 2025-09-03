variable "lambda_name" {
  description = "Nombre de la funcion Lambda"
  type        = string
  default     = "LambdaSaludar"
}

variable "stage" {
    type        = string
    description = "Stage del despliegue"
    default     = "dev"
}

variable "file_name" {
  type = string
  default = "LambdaSaludar-1.0-SNAPSHOT.jar cambiar"
  description = "Nombre del archivo JAR que contiene el código de la función Lambda"
}
