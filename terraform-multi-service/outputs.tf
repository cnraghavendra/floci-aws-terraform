output "s3_bucket_name" {
  value = aws_s3_bucket.application_bucket.bucket
}


output "dynamodb_table_name" {
  value = aws_dynamodb_table.application_table.name
}


output "sqs_queue_url" {
  value = aws_sqs_queue.application_queue.url
}


output "sns_topic_arn" {
  value = aws_sns_topic.application_notifications.arn
}


output "ssm_parameter__name" {
  value = aws_ssm_parameter.application_environment.name
}


