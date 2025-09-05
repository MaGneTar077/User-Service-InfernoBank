resource "aws_s3_bucket" "FileBucket" {
  bucket = var.files_bucket_storage
}
