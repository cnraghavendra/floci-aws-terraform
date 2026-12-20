module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
}

module "messaging" {
  source = "./modules/messaging"

  project_name = var.project_name
  environment  = var.environment

}


data "archive_file" "api" {
  type        = "zip"
  source_file = "${path.module}/../app/api/handler.py"
  output_path = "${path.module}/build/api.zip"
}

data "archive_file" "worker" {
  type        = "zip"
  source_file = "${path.module}/../app/worker/handler.py"
  output_path = "${path.module}/build/worker.zip"
}


data "aws_iam_policy_document" "lambda_trust" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type        = "service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}


resource "aws_iam_role" "api_role" {
  name               = "${var.project_name}-api-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json
}


resource "aws_iam_role" "worker_role" {
  name               = "${var.project_name}-worker-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json
}

resource "aws_iam_role_policy" "api_policy" {
  name = "api-lambda-permissions"
  role = aws_iam_role.api_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sqs:SendMessage"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}



resource "aws_iam_role_policy" "worker_policy" {
  name = "worker-lambda-permissions"
  role = aws_iam_role.worker_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:UpdateItem"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}


resource "aws_lambda_function" "api" {
  function_name = "${var.project_name}-api"

  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256

  handler = "handler.lambda_handler"
  runtime = "python3.12"

  role    = aws_iam_role.api_role.arn
  timeout = 15

  environment {
    variables = {
      TABLE_NAME = module.storage.table_name

      QUEUE_URL = replace(
        module.messaging.queue_url,
        "localhost",
        "host.docker.internal"
      )
    }
  }
  depends_on = [
    aws_iam_role_policy.api_policy
  ]
}


resource "aws_lambda_function" "worker" {
  function_name = "${var.project_name}-worker"

  filename         = data.archive_file.worker.output_path
  source_code_hash = data.archive_file.worker.output_base64sha256

  handler = "handler.lambda_handler"
  runtime = "python3.12"

  role    = aws_iam_role.worker_role.arn
  timeout = 30

  environment {
    variables = {
      TABLE_NAME  = module.storage.table_name
      BUCKET_NAME = module.storage.bucket_name
      TOPIC_ARN   = module.messaging.topic_arn

      FLOCI_ENDPOINT = "http://host.docker.internal:4566"
    }
  }

  depends_on = [
    aws_iam_role_policy.worker_policy
  ]
}


resource "aws_lambda_event_source_mapping" "sqs_trigger" {
  event_source_arn = module.messaging.queue_arn
  function_name    = aws_lambda_function.worker.arn

  batch_size = 1

  depends_on = [
    aws_iam_role_policy.worker_policy
  ]
}


resource "aws_cloudwatch_log_group" "api_log" {
  name              = "/aws/lambda/${aws_lambda_function.api.function_name}"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "worker_log" {
  name              = "/aws/lambda/${aws_lambda_function.worker.function_name}"
  retention_in_days = 7
}


# Step 7.7 – Create API Gateway

# We'll use API Gateway v2 HTTP API.

resource "aws_apigatewayv2_api" "http" {
  name          = "${var.project_name}-http-all"
  protocol_type = "HTTP"
}


resource "aws_apigatewayv2_integration" "api_lambda" {
  api_id = aws_apigatewayv2_api.http.id

  integration_type   = "AWS_PROXY"
  integration_method = "POST"

  integration_uri = aws_lambda_function.api.invoke_arn

  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "create_job" {
  api_id = aws_apigatewayv2_api.http.id

  route_key = "POST /jobs"

  target = "integrations/${aws_apigatewayv2_integration.api_lambda.id}"
}


resource "aws_apigatewayv2_stage" "default" {
  api_id = aws_apigatewayv2_api.http.id

  name        = "$default"
  auto_deploy = true

}


resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name

  principal = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.http.execution_arn}/*/*"
}


# Step 7.8 – Create CloudWatch alerting

# We'll create a metric filter that detects ERROR messages in API Lambda logs.


resource "aws_cloudwatch_log_metric_filter" "api_errors" {
  name           = "${var.project_name}-api-errors"
  log_group_name = aws_cloudwatch_log_group.api_log.name

  pattern = "ERROR"

  metric_transformation {
    name      = "ApiErrors"
    namespace = "SRE/Jobs"
    value     = "1"
  }

}


resource "aws_cloudwatch_metric_alarm" "api_error_alarm" {
  alarm_name          = "${var.project_name}-api-error-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  evaluation_periods = 1
  metric_name        = "ApiErrors"
  namespace          = "SRE/Jobs"

  period    = 60
  statistic = "Sum"
  threshold = 1


  alarm_description = "API Lambda error detected"

  alarm_actions = [
    module.messaging.topic_arn
  ]

  depends_on = [
    aws_cloudwatch_log_metric_filter.api_errors
  ]
}




