variable "lambda_name_avatar" {
  type    = string
  default = "upload-avatar-user-lambda"
}

variable "file_name_avatar" {
  type    = string
  default = "upload-avatar-user-lmb"
}

variable "stage" {
  type    = string
  default = "upload"
}

variable "files_bucket_storage" {
  type    = string
  default = "files-bucket-storage-23"
}

variable "user_table_name" {
  type    = string
  default = "user-table"
}

variable "region" {
  type    = string
  default = "us-east-1"
}
