module "data_engineer_role" {
  source = "../modules/iam-role"

  role_name         = "DataEngineerRole"
  service_principal = "ec2.amazonaws.com"

  description = "Role for data engineers to access S3, Glue, Redshift, EMR, Kinesis, Lambda, and CloudWatch"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess",
    "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess",
    "arn:aws:iam::aws:policy/AmazonEMRFullAccessPolicy_v2",
    "arn:aws:iam::aws:policy/AmazonKinesisFullAccess",
    "arn:aws:iam::aws:policy/AWSLambda_FullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess",
    "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
  ]
}



# Glue Service Role
module "glue_service_role" {
  source = "../modules/iam-role"

  role_name         = "GlueServiceRole"
  service_principal = "glue.amazonaws.com"

  description = "Service role for AWS Glue jobs to access S3, CloudWatch Logs, and Secrets Manager"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess",
    "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  ]
}

#Lambda Execution Role

module "lambda_execution_role" {
  source = "../modules/iam-role"

  role_name         = "LambdaExecutionRole"
  service_principal = "lambda.amazonaws.com"

  description = "Execution role for Lambda functions to access S3, DynamoDB, Kinesis, CloudWatch Logs, and Secrets Manager"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess_v2",
    "arn:aws:iam::aws:policy/AmazonKinesisFullAccess",
    "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  ]
}

#Redshift Service Role
module "redshift_role" {
  source = "../modules/iam-role"

  role_name         = "RedshiftIAMRole"
  service_principal = "redshift.amazonaws.com"

  description = "Service role for Redshift to read/write to S3 and write CloudWatch Logs"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
  ]
}

#Analyst ReadOnly Role
module "analyst_read_only_role" {
  source = "../modules/iam-role"

  role_name         = "AnalystReadOnlyRole"
  service_principal = "ec2.amazonaws.com"

  description = "Read-only role for analysts to access Redshift, Athena, QuickSight, and S3"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonAthenaFullAccess",
    "arn:aws:iam::aws:policy/AmazonRedshiftReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  ]
}


#Custom Policy Role
module "data_lake_policy" {
  source = "../modules/iam-policy"

  policy_name = "DataLakeBucketAccessPolicy"

  description = "Custom policy to access data lake S3 bucket with encryption enforcement. Allows read or write to datalake buckets only. Blocks unencrypted uploads for compliance."

  policy_path = "../policies/data-lake-policy.json"
}
