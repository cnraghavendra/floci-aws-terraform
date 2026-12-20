output "api_endpoint" {
  value = aws_apigatewayv2_api.http.api_endpoint
}

output "api_lambda_name" {
  value = aws_lambda_function.api.function_name
}

output "worker_lambda_name" {
  value = aws_lambda_function.worker.function_name
}

output "dynamodb_table" {
  value = module.storage.table_name
}

output "s3_bucket" {
  value = module.storage.bucket_name
}

output "sqs_queue_url" {
  value = module.messaging.queue_url
}

output "sns_topic_arn" {
  value = module.messaging.topic_arn
}


