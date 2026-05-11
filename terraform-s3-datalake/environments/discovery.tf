locals {
  main_bucket_name = "data-lake-prod-${var.account_id}"

  logging_bucket_name = "data-lake-prod-logs-${var.account_id}"
}

data "aws_s3_bucket" "main" {
  bucket = local.main_bucket_name
}

data "aws_s3_bucket" "logging" {
  bucket = local.logging_bucket_name
}

