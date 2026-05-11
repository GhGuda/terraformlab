# Terraform S3 Data Lake

This lab provisions an S3-based data lake foundation in AWS. It creates a main data lake bucket, a logging bucket, bucket security controls, lifecycle rules, folder-style prefixes for data zones, a sample raw object, and CloudTrail logging for S3 object activity.

The active Terraform root module is:

```text
terraform-s3-datalake/environments
```

## Architecture Overview

```mermaid
flowchart TB
  user[Data producers and consumers]

  subgraph aws[AWS us-east-1]
    subgraph main[Main data lake bucket<br/>data-lake-prod-ACCOUNT_ID]
      raw[raw/]
      processed[processed/]
      archive[archive/]
      temp[temp/]
      logs[logs/]
      sample[raw/sample-data.csv]
    end

    subgraph logging[Logging bucket<br/>data-lake-prod-logs-ACCOUNT_ID]
      access_logs[access-logs/]
      cloudtrail_logs[AWSLogs/]
    end

    lifecycle[S3 lifecycle rules]
    policy[Secure bucket policy]
    pab[Public access block]
    encryption[SSE-S3 AES256]
    versioning[Bucket versioning]
    cloudtrail[CloudTrail<br/>data-lake-cloudtrail]
  end

  user --> main
  main --> access_logs
  cloudtrail --> cloudtrail_logs
  cloudtrail --> main
  lifecycle --> processed
  lifecycle --> archive
  lifecycle --> temp
  policy --> main
  pab --> main
  encryption --> main
  versioning --> main
```

Main resources:

- Main bucket: `data-lake-prod-${account_id}`
- Logging bucket: `data-lake-prod-logs-${account_id}`
- Data zones: `raw/`, `processed/`, `archive/`, `temp/`, `logs/`
- Sample object: `raw/sample-data.csv`
- CloudTrail trail: `data-lake-cloudtrail`
- Remote state key: `s3-datalake/dev/terraform.tfstate`

## Deployment Steps

Run Terraform from the environment directory:

```powershell
cd terraform-s3-datalake/environments
```

Review `terraform.tfvars`:

```hcl
aws_region   = "us-east-1"
environment  = "dev"
project_name = "s3-data-lake"
account_id   = "583067667598"
```

Initialize the backend and modules:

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

S3 teardown can fail if buckets contain objects or object versions. This lab enables versioning, so delete markers and prior versions may remain after normal object deletion.

Recommended cleanup approach:

1. Empty the main data lake bucket, including object versions.
2. Empty the logging bucket, including CloudTrail logs and access logs.
3. Run `terraform destroy`.
4. Confirm the CloudTrail trail, buckets, bucket policies, and lifecycle configuration are gone.

Useful AWS CLI pattern for manual cleanup:

```powershell
aws s3 rm s3://data-lake-prod-583067667598 --recursive
aws s3 rm s3://data-lake-prod-logs-583067667598 --recursive
```

For versioned buckets, the console or an S3 batch/object-version cleanup may be needed before bucket deletion succeeds.

Avoid destroying only one bucket policy or logging component with `-target` unless you are intentionally testing a dependency. S3 bucket policies are single documents per bucket, so partial changes can accidentally remove permissions required by access logging or CloudTrail.

## Cost Notes

Resources and activity that can create cost:

- S3 storage for raw, processed, archive, temp, logs, and CloudTrail objects.
- S3 requests from object uploads, reads, lifecycle transitions, and deletes.
- CloudTrail data events for S3 object-level logging.
- CloudTrail log storage in the logging bucket.
- Lifecycle transitions to `STANDARD_IA` and `GLACIER`.
- Retrieval from `STANDARD_IA` or `GLACIER`, especially archive restores.
- Remote Terraform state storage if the backend bucket is retained.

Cost control tips:

- Destroy the lab when not in use.
- Empty versioned buckets before teardown.
- Keep sample/test data small.
- Be careful with CloudTrail S3 data events because object-level events can become noisy in busy buckets.
- Review lifecycle transition and retrieval costs before storing frequently accessed files in colder classes.

## Security Model

The S3 bucket module applies these baseline controls:

- Bucket versioning is enabled by default.
- Server-side encryption uses SSE-S3 with `AES256` by default.
- Public access is blocked with:
  - `block_public_acls = true`
  - `ignore_public_acls = true`
  - `block_public_policy = true`
  - `restrict_public_buckets = true`
- The main bucket writes server access logs to the logging bucket under `access-logs/`.

The secure main bucket policy denies:

- Any S3 request over insecure transport where `aws:SecureTransport` is `false`.
- `s3:PutObject` uploads that do not request `AES256` server-side encryption.

The logging bucket policy allows the S3 logging service to write access logs under:

```text
data-lake-prod-logs-ACCOUNT_ID/access-logs/
```

CloudTrail is configured to:

- Include global service events.
- Run as a multi-region trail.
- Enable logging.
- Capture management events.
- Capture S3 object data events for the main bucket.
- Write logs to the logging bucket under `AWSLogs/`.

Important policy note: S3 supports one bucket policy document per bucket. If access logging and CloudTrail both need permissions on the logging bucket, combine those statements into one policy document instead of managing the same bucket policy from multiple Terraform resources.

## Lifecycle Rules

The lifecycle module applies rules to the main data lake bucket:

| Rule ID | Prefix | Action | Timing |
| --- | --- | --- | --- |
| `transition-to-standard-ia` | `processed/` | Transition to `STANDARD_IA` | After 30 days |
| `archive-to-glacier` | `archive/` | Transition to `GLACIER` | After 90 days |
| `expire-temp-files` | `temp/` | Expire objects | After 7 days |

Intent:

- `raw/`: landing zone for original data.
- `processed/`: curated data that can move to infrequent access after it cools.
- `archive/`: long-term retained data moved to Glacier.
- `temp/`: short-lived working data removed after one week.
- `logs/`: reserved prefix for log-style data inside the main bucket.

## Import Strategy

Use imports when the buckets or related S3 controls already exist in AWS but are not yet tracked in this Terraform state. Import first, then run `terraform plan` and align configuration drift before applying.

Set these names for the current lab values:

```powershell
$MAIN_BUCKET = "data-lake-prod-583067667598"
$LOG_BUCKET  = "data-lake-prod-logs-583067667598"
$TRAIL_NAME  = "data-lake-cloudtrail"
```

Import the buckets:

```powershell
terraform import 'module.main_data_lake_bucket.aws_s3_bucket.this' $MAIN_BUCKET
terraform import 'module.logging_bucket.aws_s3_bucket.this' $LOG_BUCKET
```

Import bucket subresources managed by the `s3-bucket` module:

```powershell
terraform import 'module.main_data_lake_bucket.aws_s3_bucket_versioning.this' $MAIN_BUCKET
terraform import 'module.main_data_lake_bucket.aws_s3_bucket_server_side_encryption_configuration.this[0]' $MAIN_BUCKET
terraform import 'module.main_data_lake_bucket.aws_s3_bucket_public_access_block.this' $MAIN_BUCKET
terraform import 'module.main_data_lake_bucket.aws_s3_bucket_logging.this[0]' $MAIN_BUCKET

terraform import 'module.logging_bucket.aws_s3_bucket_versioning.this' $LOG_BUCKET
terraform import 'module.logging_bucket.aws_s3_bucket_server_side_encryption_configuration.this[0]' $LOG_BUCKET
terraform import 'module.logging_bucket.aws_s3_bucket_public_access_block.this' $LOG_BUCKET
```

Import policies and lifecycle configuration:

```powershell
terraform import 'module.secure_bucket_policy.aws_s3_bucket_policy.this' $MAIN_BUCKET
terraform import 'aws_s3_bucket_policy.logging_bucket_policy' $LOG_BUCKET
terraform import 'module.main_bucket_lifecycle.aws_s3_bucket_lifecycle_configuration.this' $MAIN_BUCKET
```

Import CloudTrail:

```powershell
terraform import 'module.cloudtrail.aws_cloudtrail.this' $TRAIL_NAME
```

Import data-zone placeholder objects if they already exist:

```powershell
terraform import 'aws_s3_object.raw_zone' "$MAIN_BUCKET/raw/"
terraform import 'aws_s3_object.processed_zone' "$MAIN_BUCKET/processed/"
terraform import 'aws_s3_object.archive_zone' "$MAIN_BUCKET/archive/"
terraform import 'aws_s3_object.temp_zone' "$MAIN_BUCKET/temp/"
terraform import 'aws_s3_object.logs_zone' "$MAIN_BUCKET/logs/"
terraform import 'aws_s3_object.sample_raw_data' "$MAIN_BUCKET/raw/sample-data.csv"
```

After importing:

```powershell
terraform state list
terraform plan
```

Resolve any drift shown by `terraform plan` before running `terraform apply`. Pay special attention to bucket policies, because importing two Terraform resources for the same bucket policy will cause ownership conflicts.

## State Backend

This lab has an S3 backend configured:

```hcl
bucket       = "data-lake-prod-583067667598"
key          = "s3-datalake/dev/terraform.tfstate"
region       = "us-east-1"
use_lockfile = true
encrypt      = true
```

The backend bucket must already exist before `terraform init`. If you do not want remote state for a local lab, remove the `backend "s3"` block and run:

```powershell
terraform init -reconfigure
```
