# Bucket para subir el ZIP de la Lambda
resource "aws_s3_bucket" "lambda_bucket" {
  bucket = var.s3_bucket_name
}

# Subir el archivo ZIP a S3
resource "aws_s3_object" "lambda_zip" {
  bucket = aws_s3_bucket.lambda_bucket.bucket
  key    = var.file_name
  source = "../lambda.zip" # Ajusta la ruta donde generas tu ZIP
  etag   = filemd5("../lambda.zip")
}
