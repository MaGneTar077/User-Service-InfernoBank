# Reutilizar un secreto ya creado en AWS
data "aws_secretsmanager_secret" "jwt_secret" {
  name = "jwt-secret-key"
}

data "aws_secretsmanager_secret_version" "jwt_secret_value" {
  secret_id = data.aws_secretsmanager_secret.jwt_secret.id
}
