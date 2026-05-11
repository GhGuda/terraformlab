module "logging_bucket" {
  source = "../modules/s3-bucket"

  bucket_name = local.logging_bucket_name
}

module "main_data_lake_bucket" {
  source = "../modules/s3-bucket"

  bucket_name = local.main_bucket_name

  logging_bucket_name = local.logging_bucket_name

  logging_prefix = "access-logs/"
}

resource "aws_s3_bucket_policy" "logging_bucket_policy" {
  bucket = module.logging_bucket.bucket_id

  policy = file("../policies/s3/logging-bucket-policy.json")
}

module "main_bucket_lifecycle" {
  source = "../modules/lifecycle"

  bucket_id = module.main_data_lake_bucket.bucket_id
}

module "secure_bucket_policy" {
  source = "../modules/bucket-policy"

  bucket_id = module.main_data_lake_bucket.bucket_id

  bucket_arn = "arn:aws:s3:::${local.main_bucket_name}"

  policy_json = file("../policies/s3/secure-bucket-policy.json")
}


module "cloudtrail" {
  source = "../modules/cloudtrail"

  trail_name = "data-lake-cloudtrail"

  s3_bucket_name = local.logging_bucket_name

  bucket_arn = "arn:aws:s3:::${local.main_bucket_name}"
}

resource "aws_s3_object" "raw_zone" {
  bucket = module.main_data_lake_bucket.bucket_id

  key = "raw/"
}

resource "aws_s3_object" "processed_zone" {
  bucket = module.main_data_lake_bucket.bucket_id

  key = "processed/"
}

resource "aws_s3_object" "archive_zone" {
  bucket = module.main_data_lake_bucket.bucket_id

  key = "archive/"
}

resource "aws_s3_object" "temp_zone" {
  bucket = module.main_data_lake_bucket.bucket_id

  key = "temp/"
}

resource "aws_s3_object" "logs_zone" {
  bucket = module.main_data_lake_bucket.bucket_id

  key = "logs/"
}


resource "aws_s3_object" "sample_raw_data" {
  bucket = module.main_data_lake_bucket.bucket_id

  key = "raw/sample-data.csv"

  content = <<EOF
id,name
1,Alice
2,Bob
EOF
}