data "aws_vpcs" "existing" {
  tags = {
    Name = "data-platform-vpc"
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "tag:Name"
    values = ["public-subnet-1a"]
  }
}

data "aws_subnets" "private_1a" {
  filter {
    name   = "tag:Name"
    values = ["private-subnet-1a"]
  }
}

data "aws_subnets" "private_1b" {
  filter {
    name   = "tag:Name"
    values = ["private-subnet-1b"]
  }
}

data "aws_nat_gateways" "existing" {}

data "aws_route_tables" "public" {}

data "aws_route_tables" "private" {}

data "aws_security_groups" "public_nat" {}

data "aws_security_groups" "private_compute" {}

data "aws_security_groups" "private_db" {}