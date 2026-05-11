terraform {
  backend "s3" {
    bucket       = "data-lake-prod-583067667598"
    key          = "s3-datalake/dev/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}