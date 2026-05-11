provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "Production"
      ManagedBy   = "Terraform"
      Project     = "s3-data-lake"
      Lab         = "1.3"

      CostCenter = "Analytics"
      Owner      = "DataEngineering"
      Purpose    = "DataLake"
    }
  }
}