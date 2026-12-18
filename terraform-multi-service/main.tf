resource "aws_s3_bucket" "application_bucket" {
  bucket = "${var.project_name}-${var.environment}-files"

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.application_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "security" {
  bucket = aws_s3_bucket.application_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}



resource "aws_dynamodb_table" "application_table" {
  name         = "${var.project_name}-${var.environment}-users"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "user_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}


resource "aws_sqs_queue" "application_queue" {
  name                       = "${var.project_name}-${var.environment}-jobs"
  visibility_timeout_seconds = 60
  message_retention_seconds  = 86400

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}


resource "aws_sns_topic" "application_notifications" {
  name = "${var.project_name}-${var.environment}-alerts"

  tags = {
    Environemnt = var.environment
    ManagedBy   = "Terraform"
  }
}


resource "aws_ssm_parameter" "application_environment" {
  name  = "/${var.project_name}-${var.environment}/APP_ENV"
  type  = "String"
  value = var.environment

  tags = {
    Environement = var.environment
    ManagedBy    = "Terraform"
  }
}



