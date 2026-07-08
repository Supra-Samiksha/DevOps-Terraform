terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

#########################################
# S3 Bucket
#########################################

resource "aws_s3_bucket" "bucket" {
  bucket = "supra-s3-bucket-2026-demo-001"

  force_destroy = true

  tags = {
    Name = "SupraBucket"
  }
}

#########################################
# SQS Queue
#########################################

resource "aws_sqs_queue" "queue" {
  name = "supra-s3-events-queue"
}

#########################################
# Allow S3 to send messages to SQS
#########################################

data "aws_iam_policy_document" "queue_policy" {

  statement {

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions = [
      "SQS:SendMessage"
    ]

    resources = [
      aws_sqs_queue.queue.arn
    ]

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [
        aws_s3_bucket.bucket.arn
      ]
    }
  }
}

resource "aws_sqs_queue_policy" "policy" {

  queue_url = aws_sqs_queue.queue.id

  policy = data.aws_iam_policy_document.queue_policy.json
}

#########################################
# IAM Role
#########################################

resource "aws_iam_role" "lambda_role" {

  name = "supra-lambda-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Action = "sts:AssumeRole"

        Effect = "Allow"

        Principal = {

          Service = "lambda.amazonaws.com"

        }

      }

    ]

  })
}

#########################################
# IAM Policy Attachment
#########################################

resource "aws_iam_role_policy_attachment" "basic_execution" {

  role = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

#########################################
# Lambda Function
#########################################

resource "aws_lambda_function" "lambda" {

  function_name = "supra-file-name-printer"

  filename = "lambda/lambda.zip"

  source_code_hash = filebase64sha256("lambda/lambda.zip")

  role = aws_iam_role.lambda_role.arn

  handler = "lambda.lambda_handler"

  runtime = "python3.12"
}

#########################################
# Allow Lambda to read SQS
#########################################

resource "aws_iam_role_policy" "lambda_sqs" {

  name = "lambda-sqs-policy"

  role = aws_iam_role.lambda_role.id

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Effect = "Allow"

        Action = [

          "sqs:ReceiveMessage",

          "sqs:DeleteMessage",

          "sqs:GetQueueAttributes"

        ]

        Resource = aws_sqs_queue.queue.arn

      }

    ]

  })
}

#########################################
# S3 Notification
#########################################

resource "aws_s3_bucket_notification" "notification" {

  bucket = aws_s3_bucket.bucket.id

  queue {

    queue_arn = aws_sqs_queue.queue.arn

    events = [
      "s3:ObjectCreated:*"
    ]
  }

  depends_on = [
    aws_sqs_queue_policy.policy
  ]
}

#########################################
# Event Source Mapping
#########################################

resource "aws_lambda_event_source_mapping" "mapping" {

  event_source_arn = aws_sqs_queue.queue.arn

  function_name = aws_lambda_function.lambda.arn

  batch_size = 1

  enabled = true
}

#########################################
# Outputs
#########################################

output "bucket_name" {
  value = aws_s3_bucket.bucket.bucket
}

output "queue_name" {
  value = aws_sqs_queue.queue.name
}

output "lambda_name" {
  value = aws_lambda_function.lambda.function_name
}