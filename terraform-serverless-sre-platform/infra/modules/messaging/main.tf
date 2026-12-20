resource "aws_sqs_queue" "dlq" {
  name = "${var.project_name}-${var.environment}-dlq"
}

resource "aws_sqs_queue" "jobs" {
  name = "${var.project_name}-${var.environment}"

  visibility_timeout_seconds = 60
  message_retention_seconds  = 86400

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 3
  })
}


resource "aws_sns_topic" "notification" {
  name = "${var.project_name}-${var.environment}-notifications"
}



