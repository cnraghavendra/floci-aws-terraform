# Enterprise AWS 3-Tier Infrastructure using Terraform

## 1. Project Overview

This project demonstrates an enterprise-grade AWS infrastructure built using Terraform (Infrastructure as Code).

The architecture follows a three-tier model with network isolation, scalable application hosting, secure database services, monitoring and centralized infrastructure management.

**Environment:** Local Floci AWS-compatible environment and AWS-ready configuration.

## 2. Complete AWS Architecture Diagram

![image alt](https://github.com/cnraghavendra/floci-aws-terraform/blob/main/Architecture.jpg)

The following diagram represents the proposed end-to-end infrastructure.

```mermaid
flowchart TB
    USERS["Internet Users"]
    ROUTE53["Route 53 - DNS"]
    ALB["Application Load Balancer"]

    subgraph AWS["AWS Cloud"]
        subgraph VPC["VPC - 10.20.0.0/16"]
            IGW["Internet Gateway"]

            subgraph PUBLIC["Public Subnets - AZ A and AZ B"]
                PUB1["Public Subnet A"]
                PUB2["Public Subnet B"]
                NAT1["NAT Gateway A"]
                NAT2["NAT Gateway B"]
            end

            subgraph PRIVATE_APP["Private Application Subnets"]
                LT["EC2 Launch Template"]
                ASG["Auto Scaling Group"]
                EC2A["EC2 Instance A"]
                EC2B["EC2 Instance B"]
            end

            subgraph PRIVATE_DB["Private Database Subnets"]
                RDS["Amazon RDS - PostgreSQL"]
            end

            S3[("Amazon S3")]
            DDB[("DynamoDB")]
        end

        IAM["IAM Roles and Policies"]
        KMS["AWS KMS"]
        SM["Secrets Manager"]
        SSM["SSM Parameter Store"]

        SQS["SQS Queue"]
        DLQ["Dead Letter Queue"]
        SNS["SNS Notifications"]

        CW["CloudWatch Metrics and Alarms"]
        LOGS["CloudWatch Logs"]
    end

    USERS --> ROUTE53
    ROUTE53 --> ALB
    IGW --> PUB1
    IGW --> PUB2
    ALB --> EC2A
    ALB --> EC2B
    LT --> ASG
    ASG --> EC2A
    ASG --> EC2B

    EC2A --> RDS
    EC2B --> RDS
    EC2A --> S3
    EC2B --> DDB

    EC2A --> SQS
    EC2B --> SQS
    SQS --> DLQ

    NAT1 --> PRIVATE_APP
    NAT2 --> PRIVATE_APP

    IAM --> EC2A
    IAM --> EC2B
    KMS --> S3
    SM --> EC2A
    SSM --> EC2B

    EC2A --> LOGS
    EC2B --> LOGS
    CW --> SNS
```

### Architecture Flow

1. Users access the application through Route 53 DNS.
2. Application Load Balancer receives incoming HTTP/HTTPS requests.
3. ALB forwards requests to EC2 instances in private application subnets.
4. Auto Scaling Group maintains the desired number of EC2 instances.
5. Application instances communicate with private RDS, S3 and DynamoDB.
6. SQS handles asynchronous application requests, with DLQ for failed messages.
7. IAM roles provide secure AWS service access.
8. Secrets Manager and SSM provide configuration and credential management.
9. CloudWatch collects infrastructure metrics and logs.
10. SNS sends monitoring notifications.

**Note:** This is the target architecture. Route 53, NAT Gateways, EBS and HTTPS/ACM are additional implementation items, not all included in the initial Terraform code. NAT Gateway provides private-subnet outbound internet connectivity; production deployments should configure routing explicitly.

## 3. Architecture Layers

| Layer | Components | Responsibility |
|---|---|---|
| DNS | Route 53 | Domain resolution |
| Network | VPC, Subnets, IGW, NAT, Route Tables | Network connectivity |
| Application | ALB, EC2, Auto Scaling | Application hosting |
| Database | RDS, DynamoDB | Data management |
| Storage | S3, EBS | Object and block storage |
| Security | IAM, KMS, Secrets Manager | Access and encryption |
| Configuration | SSM Parameter Store | Configuration management |
| Messaging | SQS, SNS | Asynchronous communication |
| Monitoring | CloudWatch, CloudWatch Alarms | Infrastructure monitoring |
| Automation | Terraform, Jenkins | Infrastructure provisioning |

## 4. Terraform Project Structure

```text
terraform-aws-enterprise-infrastructure/
│
├── versions.tf
├── provider.tf
├── variables.tf
├── main.tf
├── outputs.tf
├── terraform.tfvars
├── architecture.mmd
├── README.md
│
└── .gitignore
```

## 5. Interview Explanation

"I designed a three-tier AWS architecture using Terraform. I created a VPC with public and private subnets across two Availability Zones. The Application Load Balancer distributes traffic to EC2 instances managed by an Auto Scaling Group.

I configured IAM roles and security groups to secure infrastructure access. The application layer communicates with RDS, S3 and DynamoDB. I also integrated SQS, SNS and CloudWatch for messaging, monitoring and alerting.

The complete infrastructure is managed using Terraform, making deployments repeatable, version-controlled and maintainable. I initially validate the infrastructure using Floci before adapting it for actual AWS deployment."

---

**Project Technologies:** Terraform | AWS | Floci | EC2 | VPC | ALB | Auto Scaling | IAM | S3 | RDS | DynamoDB | SQS | SNS | CloudWatch | Jenkins | Prometheus | Grafana | ELK
