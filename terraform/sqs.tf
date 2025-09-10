resource "aws_sqs_queue" "update_user_queue" {
  name = var.sqs_queue_name
}
