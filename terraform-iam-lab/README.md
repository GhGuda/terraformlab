# Terraform IAM Lab

This lab provisions IAM roles and policies for a data platform environment in AWS. It creates service roles for data engineers, Glue, Lambda, Redshift, and analysts, along with a custom data lake access policy that enforces encryption.

The active Terraform root module is:

```text
terraform-iam-lab/environments
```

## Architecture Overview

```mermaid
flowchart TB
  subgraph aws[AWS Account]
    subgraph roles[IAM Roles]
      de[DataEngineerRole<br/>EC2 principal]
      glue[GlueServiceRole<br/>Glue principal]
      lambda[LambdaExecutionRole<br/>Lambda principal]
      redshift[RedshiftIAMRole<br/>Redshift principal]
      analyst[AnalystReadOnlyRole<br/>EC2 principal]
    end

    subgraph policies[IAM Policies]
      custom[DataLakeBucketAccessPolicy<br/>Custom policy]
      managed[AWS Managed Policies]
    end

    subgraph services[AWS Services]
      s3[S3 Data Lake]
      glue_svc[AWS Glue]
      lambda_svc[Lambda Functions]
      redshift_svc[Redshift Cluster]
      athena[Athena]
      kinesis[Kinesis]
      secrets[Secrets Manager]
      cw[CloudWatch Logs]
    end
  end

  de --> managed
  glue --> managed
  lambda --> managed
  redshift --> managed
  analyst --> managed
  custom --> s3

  de --> s3
  de --> glue_svc
  de --> redshift_svc
  de --> kinesis
  de --> lambda_svc
  de --> cw

  glue --> s3
  glue --> cw
  glue --> secrets

  lambda --> s3
  lambda --> kinesis
  lambda --> cw
  lambda --> secrets

  redshift --> s3
  redshift --> cw

  analyst --> s3
  analyst --> athena
  analyst --> redshift_svc
```

Main resources:

- DataEngineerRole: Full access to S3, Glue, Redshift, EMR, Kinesis, Lambda, CloudWatch
- GlueServiceRole: Service role for Glue jobs with S3, CloudWatch, Secrets Manager access
- LambdaExecutionRole: Execution role for Lambda with S3, DynamoDB, Kinesis, Secrets Manager access
- RedshiftIAMRole: Service role for Redshift with S3 and CloudWatch access
- AnalystReadOnlyRole: Read-only access to Athena, Redshift, and S3
- DataLakeBucketAccessPolicy: Custom policy enforcing encrypted uploads to data lake buckets

## Deployment Steps

Run Terraform from the environment directory:

```powershell
cd terraform-iam-lab/environments
```

Review `terraform.tfvars`:

```hcl
aws_region  = "us-east-1"
environment = "dev"
```

Initialize the modules:

```powershell
terraform init
```

Format and validate:

```powershell
terraform fmt -recursive
terraform validate
```

Review the plan:

```powershell
terraform plan
```

Apply the lab:

```powershell
terraform apply
```

Show useful outputs:

```powershell
terraform output
```

## Teardown Strategy

For a normal cleanup:

```powershell
terraform destroy
```

IAM roles can only be deleted if they are not attached to any resources. Before destroying:

1. Ensure no EC2 instances are using the DataEngineerRole or AnalystReadOnlyRole instance profiles.
2. Verify no Glue jobs are using the GlueServiceRole.
3. Confirm no Lambda functions are using the LambdaExecutionRole.
4. Check that no Redshift clusters are using the RedshiftIAMRole.
5. Run `terraform destroy`.

Targeted teardown example:

```powershell
terraform destroy -target='module.data_lake_policy'
```

## Cost Notes

IAM resources have no direct cost:

- IAM roles
- IAM policies
- IAM role attachments

However, the services that use these roles may incur costs:

- EC2 instances using DataEngineerRole or AnalystReadOnlyRole
- Glue jobs using GlueServiceRole
- Lambda functions using LambdaExecutionRole
- Redshift clusters using RedshiftIAMRole

Cost control tips:

- Destroy the lab when not in use.
- Review attached AWS managed policies to understand service access scope.
- Use least-privilege policies in production environments.

## Security Model

Role trust relationships:

- DataEngineerRole: Trusted by EC2 service (ec2.amazonaws.com)
- GlueServiceRole: Trusted by Glue service (glue.amazonaws.com)
- LambdaExecutionRole: Trusted by Lambda service (lambda.amazonaws.com)
- RedshiftIAMRole: Trusted by Redshift service (redshift.amazonaws.com)
- AnalystReadOnlyRole: Trusted by EC2 service (ec2.amazonaws.com)

AWS Managed Policies attached:

DataEngineerRole:
- AmazonS3FullAccess
- AWSGlueConsoleFullAccess
- AmazonRedshiftFullAccess
- AmazonEMRFullAccessPolicy_v2
- AmazonKinesisFullAccess
- AWSLambda_FullAccess
- CloudWatchLogsFullAccess
- AWSGlueServiceRole

GlueServiceRole:
- AWSGlueServiceRole
- AmazonS3FullAccess
- CloudWatchLogsFullAccess
- SecretsManagerReadWrite

LambdaExecutionRole:
- AWSLambdaBasicExecutionRole
- AmazonS3FullAccess
- AmazonDynamoDBFullAccess_v2
- AmazonKinesisFullAccess
- SecretsManagerReadWrite

RedshiftIAMRole:
- AmazonS3FullAccess
- CloudWatchLogsFullAccess

AnalystReadOnlyRole:
- AmazonAthenaFullAccess
- AmazonRedshiftReadOnlyAccess
- AmazonS3ReadOnlyAccess

Custom DataLakeBucketAccessPolicy:

The custom policy provides:
- List and GetBucketLocation on buckets matching `data-lake-*`
- GetObject, PutObject, DeleteObject on objects in `data-lake-*` buckets
- Explicit deny for PutObject without AES256 server-side encryption

This enforces encryption compliance for all uploads to data lake buckets.

Important security notes:

- This lab uses AWS managed policies with broad permissions for learning purposes.
- Production environments should use least-privilege custom policies.
- The DataEngineerRole has full access to multiple services and should be restricted in production.
- Consider using IAM policy conditions to further restrict access by IP, time, or MFA.
- Review CloudTrail logs to monitor IAM role usage and detect unauthorized access.

## Module Structure

```text
terraform-iam-lab/
  environments/
    main.tf              # Composes all IAM role and policy modules
    providers.tf         # AWS provider configuration
    variables.tf         # Environment-level variables
    terraform.tfvars     # Values for aws_region and environment

  modules/
    iam-role/            # Reusable IAM role module with trust policy and managed policy attachments
    iam-policy/          # Reusable IAM policy module for custom policies

  policies/
    data-lake-policy.json  # Custom policy document for data lake bucket access
```

## State

This lab currently uses local Terraform state unless a backend is added. The local state file is created under:

```text
terraform-iam-lab/environments/terraform.tfstate
```

For team use, configure a remote backend such as S3 with DynamoDB locking before sharing or collaborating on the same infrastructure.
