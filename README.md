# Terraform AWS Tasks

## Task 1: Launch EC2 Instance with Public IP

* Configured the AWS provider.
* Created an EC2 instance using Terraform.
* Enabled public IP assignment (`associate_public_ip_address = true`).
* Verified the instance was accessible using its public IP.

## Task 2: Launch EC2 Instance without Public IP

* Updated the Terraform configuration by setting:

  ```
  associate_public_ip_address = false
  ```
* Applied the changes and verified that the EC2 instance was launched without a public IP.

## Task 3: S3 → SQS → Lambda Automation

* Created an Amazon S3 bucket.
* Created an Amazon SQS queue.
* Created an AWS Lambda function using Python.
* Configured S3 to send object creation events to the SQS queue.
* Configured the Lambda function to process messages from the SQS queue.
* Verified that uploading a file to the S3 bucket triggered the Lambda function, which printed the uploaded filename to CloudWatch Logs.

## Tools & Services Used

* Terraform
* Amazon EC2
* Amazon S3
* Amazon SQS
* AWS Lambda
* AWS IAM
* Amazon CloudWatch
* AWS CLI
