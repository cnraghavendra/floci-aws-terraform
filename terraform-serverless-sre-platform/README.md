# Terraform Serverless SRE Platform

![Terraform](https://img.shields.io/badge/Terraform-6.0+-purple?logo=terraform)
![AWS](https://img.shields.io/badge/Cloud-AWS-orange?logo=amazonaws)
![Architecture](https://img.shields.io/badge/Architecture-Serverless-blue)
![Infrastructure](https://img.shields.io/badge/Infrastructure-as%20Code-success)
![Status](https://img.shields.io/badge/Deployment-Successful-brightgreen)

## Project Overview

The **Terraform Serverless SRE Platform** is an Infrastructure as Code (IaC) project designed to provision a serverless application infrastructure using AWS services and Terraform.

The project demonstrates how to build, deploy, and manage a serverless architecture with automated infrastructure provisioning, asynchronous message processing, centralized logging, and monitoring.

The infrastructure is developed and tested locally using **Floci**, allowing AWS-compatible service interactions without deploying resources to a production AWS account.

The project focuses on real-world SRE and DevOps engineering practices, including:

- Infrastructure automation using Terraform.
- Serverless application architecture.
- Event-driven communication.
- Centralized logging and monitoring.
- Infrastructure security.
- Failure detection and troubleshooting.
- CI/CD automation roadmap.

## Architecture

The platform uses the following AWS services:

| AWS Service | Purpose |
|---|---|
| API Gateway | Exposes HTTP endpoints |
| AWS Lambda | Executes serverless application logic |
| Amazon S3 | Stores application results |
| Amazon DynamoDB | Stores job metadata |
| Amazon SQS | Provides asynchronous message processing |
| Amazon SNS | Handles notification publishing |
| Amazon CloudWatch | Centralized logs and monitoring |
| AWS IAM | Manages service permissions |

### Architecture Flow

```text
                  Client / Application
                          |
                          |
                    API Gateway
                          |
                          |
                    API Lambda
                          |
                 +--------+--------+
                 |                 |
                 |                 |
              Amazon SQS        Amazon SNS
                 |
                 |
             Worker Lambda
                 |
          +------+------+
          |             |
          |             |
       DynamoDB         S3
          |
          |
     Job Metadata

              |
              |
        CloudWatch
     Logs and Monitoring
```

*Note: This illustrates the intended platform architecture. Individual service integrations should be verified through runtime testing.*

## Technology Stack

| Technology | Usage |
|---|---|
| Terraform | Infrastructure as Code |
| AWS | Cloud infrastructure |
| Floci | Local AWS-compatible environment |
| AWS Lambda | Serverless compute |
| API Gateway | HTTP API management |
| S3 | Object storage |
| DynamoDB | NoSQL database |
| SQS | Message queuing |
| SNS | Notifications |
| CloudWatch | Monitoring and logging |
| IAM | Access management |
| Git | Version control |
| GitHub | Source code management |
| Jenkins | Planned CI/CD integration |

## Project Structure

```text
terraform-serverless-sre-platform/
│
├── infra/
│   │
│   ├── main.tf
│   ├── provider.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   ├── versions.tf
│   │
│   ├── modules/
│   │   │
│   │   ├── storage/
│   │   │   ├── main.tf
│   │   │   ├── variables.tf
│   │   │   └── outputs.tf
│   │   │
│   │   └── messaging/
│   │       ├── main.tf
│   │       ├── variables.tf
│   │       └── outputs.tf
│   │
│   ├── lambda/
│   │   ├── api/
│   │   └── worker/
│   │
│   └── .terraform.lock.hcl
│
├── README.md
└── .gitignore
```

*The tree represents the intended organization; adjust it to match the actual files in your repository.*

## Infrastructure Components

### 1. API Gateway

API Gateway provides an HTTP entry point for client requests.

Responsibilities:

- Accept HTTP requests.
- Forward requests to Lambda.
- Return application responses.
- Provide an interface for serverless application access.

### 2. AWS Lambda

The project contains two Lambda functions.

**API Lambda**
- Handles incoming API requests.
- Processes application logic.
- Supports job submission workflows.

**Worker Lambda**
- Designed for asynchronous background processing.
- Processes queued jobs.
- Supports decoupled application execution.

### 3. Amazon S3

S3 is used for storing application results.

Implemented configurations:

- Bucket creation.
- Bucket versioning.
- Server-side encryption using AES256.
- Public access blocking.

Bucket name:

```text
sre-platform-dev-results
```

### 4. Amazon DynamoDB

DynamoDB stores job-related metadata.

Table:

```text
sre-platform-dev-jobs
```

Configuration:

- Billing mode: PAY_PER_REQUEST
- Partition key: job_id
- Attribute type: String

### 5. Amazon SQS

SQS provides asynchronous message queuing.

Benefits:

- Decouples application components.
- Supports background processing.
- Helps absorb temporary traffic spikes.
- Improves application resilience.

### 6. Amazon SNS

SNS is used for notification publishing.

It provides a foundation for event-driven notifications and service communication.

### 7. Amazon CloudWatch

CloudWatch provides monitoring and logging capabilities.

Monitoring objectives:

- Lambda execution errors.
- Lambda invocation metrics.
- API Gateway errors.
- Application logs.
- Processing failures.

### 8. AWS IAM

IAM provides access control between AWS services.

Security objectives:

- Least-privilege permissions.
- Controlled service access.
- Lambda execution roles.
- Resource-level permissions where supported.

## Prerequisites

Install the following tools on your development machine:

- Terraform
- Docker Desktop
- Floci
- AWS CLI
- Git
- GitHub account

Verify installations:

```bash
terraform version
docker --version
aws --version
git --version
```

## Installation and Deployment

### Step 1: Clone the repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
```

Navigate to the project:

```bash
cd terraform-serverless-sre-platform
```

### Step 2: Start Floci

Ensure Docker Desktop is running.

Start your Floci environment using your configured Floci startup command.

Verify the container:

```bash
docker ps
```

Ensure the Floci endpoint is accessible:

```bash
curl http://localhost:4566
```

### Step 3: Configure AWS CLI

For local Floci testing:

```bash
aws configure
```

Use test credentials:

```text
AWS Access Key ID: test
AWS Secret Access Key: test
Default region: us-east-1
Default output format: json
```

These are local development credentials, not production AWS credentials.

### Step 4: Navigate to Terraform infrastructure

```bash
cd infra
```

### Step 5: Initialize Terraform

```bash
terraform init
```

This initializes the Terraform working directory and downloads the required providers.

### Step 6: Format Terraform files

```bash
terraform fmt -recursive
```

### Step 7: Validate Terraform configuration

```bash
terraform validate
```

### Step 8: Generate Terraform plan

```bash
terraform plan
```

Review the infrastructure changes before deployment.

### Step 9: Deploy infrastructure

```bash
terraform apply
```

Confirm the deployment by entering:

```text
yes
```

## Terraform Outputs

After successful deployment, Terraform provides the following outputs:

| Output | Value |
|---|---|
| API Lambda | sre-platform-api |
| Worker Lambda | sre-platform-worker |
| DynamoDB | sre-platform-dev-jobs |
| S3 Bucket | sre-platform-dev-results |
| SNS Topic | sre-platform-dev-notifications |
| AWS Region | us-east-1 |

### API Gateway Endpoint

```text
http://7cca66c2cc.execute-api.us-east-1.localhost.floci.io:4566
```

The endpoint is environment-specific. Verify configured API routes before testing individual endpoints.

## Infrastructure Verification

Use AWS CLI commands to verify deployed resources.

### Verify S3

```bash
aws --endpoint-url=http://localhost:4566 s3 ls
```

### Verify DynamoDB

```bash
aws --endpoint-url=http://localhost:4566 dynamodb list-tables
```

### Verify SQS

```bash
aws --endpoint-url=http://localhost:4566 sqs list-queues
```

### Verify SNS

```bash
aws --endpoint-url=http://localhost:4566 sns list-topics
```

### Verify Lambda

```bash
aws --endpoint-url=http://localhost:4566 lambda list-functions
```

### Verify API Gateway

```bash
aws --endpoint-url=http://localhost:4566 apigatewayv2 get-apis
```

List configured routes:

```bash
aws --endpoint-url=http://localhost:4566 \
apigatewayv2 get-routes \
--api-id <API_ID>
```

List integrations:

```bash
aws --endpoint-url=http://localhost:4566 \
apigatewayv2 get-integrations \
--api-id <API_ID>
```

## SRE Monitoring and Reliability

The platform provides a foundation for implementing production-style SRE practices.

### Monitoring Metrics

| Service | Metric | Monitoring Objective |
|---|---|---|
| API Gateway | 4XXError | Client-side errors |
| API Gateway | 5XXError | Server-side failures |
| Lambda | Errors | Function failures |
| Lambda | Duration | Execution latency |
| Lambda | Invocations | Request volume |
| SQS | ApproximateNumberOfMessagesVisible | Queue backlog |
| SQS | ApproximateAgeOfOldestMessage | Processing delay |
| DynamoDB | ThrottledRequests | Database throttling |
| S3 | BucketSizeBytes | Storage usage |

### Proposed SRE Alerts

- API Gateway 5XX error alert.
- Lambda execution failure alert.
- Lambda high-duration alert.
- SQS queue backlog alert.
- SQS message processing delay alert.
- DynamoDB throttling alert.

These are monitoring objectives; individual alarm thresholds and notification actions must be configured and tested.

## Troubleshooting

### Terraform initialization errors

```bash
terraform init
```

If provider or module configuration changes, initialize again.

### Terraform validation errors

```bash
terraform fmt -recursive
terraform validate
```

Check resource references, module outputs, and variable declarations.

### API Gateway returns Not Found

Check configured API routes:

```bash
aws --endpoint-url=http://localhost:4566 \
apigatewayv2 get-routes \
--api-id <API_ID>
```

A working Lambda integration does not automatically mean that the root `/` route exists.

Test the actual configured route instead of assuming that the root endpoint is available.

### Lambda troubleshooting

List functions:

```bash
aws --endpoint-url=http://localhost:4566 lambda list-functions
```

Inspect Lambda configuration and execution logs when available.

### Verify Terraform state

```bash
terraform state list
```

## Deployment Results

The initial infrastructure deployment was completed successfully.

```text
Apply complete!

Resources: 24 added,
           0 changed,
           0 destroyed.
```

Terraform outputs included:

```text
api_lambda_name     = sre-platform-api
worker_lambda_name  = sre-platform-worker
dynamodb_table      = sre-platform-dev-jobs
s3_bucket           = sre-platform-dev-results
```

This confirms successful Terraform resource provisioning in the local Floci environment. End-to-end application functionality is subject to separate integration testing.

## Future Enhancements

Planned improvements include:

- Jenkins CI/CD pipeline integration.
- Automated Terraform validation and planning.
- Automated Lambda deployment.
- CloudWatch dashboards.
- CloudWatch alarms and notifications.
- PagerDuty incident integration.
- SLO and SLA monitoring.
- Error handling and retry mechanisms.
- Dead-letter queue implementation.
- Automated failure recovery.
- Production AWS deployment.
- Cost monitoring and optimization.

## Security Best Practices

- Never commit AWS credentials.
- Use IAM least-privilege policies.
- Enable S3 encryption.
- Block public S3 access.
- Keep Terraform state files secure.
- Store sensitive variables securely.
- Review Terraform plans before applying.
- Separate development and production environments.
- Do not expose production secrets in GitHub.

## Cleanup

To remove the infrastructure created by Terraform in your local Floci environment:

```bash
terraform destroy
```

Review the destruction plan and confirm only when you intend to delete the resources.

**Warning:** This destroys Terraform-managed infrastructure. Back up any important application data first.

## Learning Outcomes

By implementing this project, you gain practical experience in:

1. Terraform modules and reusable infrastructure.
2. AWS serverless architecture.
3. API Gateway and Lambda integration.
4. Event-driven architecture using SQS and SNS.
5. S3 and DynamoDB provisioning.
6. CloudWatch monitoring.
7. Infrastructure security.
8. SRE troubleshooting.
9. Infrastructure automation.
10. DevOps and CI/CD implementation.

## Author

**DevOps | Site Reliability Engineering | Cloud Infrastructure**

Project: Terraform Serverless SRE Platform

Technologies: Terraform | AWS | Floci | Docker | Lambda | API Gateway | S3 | DynamoDB | SQS | SNS | CloudWatch

---

⭐ If you find this project useful, feel free to fork the repository and build upon it.


