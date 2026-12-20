variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "project_name" {
  type    = string
  default = "sre-platform"
}

variable "floci_endpoint" {
  type    = string
  default = "http://localhost:4566"
}

