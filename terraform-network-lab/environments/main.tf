module "vpc" {
  source = "../modules/vpc"

  vpc_name   = "data-platform-vpc"
  cidr_block = "10.0.0.0/16"
}

module "public_subnet_1a" {
  source = "../modules/subnet"

  subnet_name = "public-subnet-1a"

  vpc_id = module.vpc.vpc_id

  cidr_block = "10.0.1.0/24"

  availability_zone = "us-east-1a"

  map_public_ip_on_launch = true
}

module "private_subnet_1a" {
  source = "../modules/subnet"

  subnet_name = "private-subnet-1a"

  vpc_id = module.vpc.vpc_id

  cidr_block = "10.0.2.0/24"

  availability_zone = "us-east-1a"

  map_public_ip_on_launch = false
}

module "private_subnet_1b" {
  source = "../modules/subnet"

  subnet_name = "private-subnet-1b"

  vpc_id = module.vpc.vpc_id

  cidr_block = "10.0.3.0/24"

  availability_zone = "us-east-1b"

  map_public_ip_on_launch = false
}



#Create Internet Gateway
module "internet_gateway" {
  source = "../modules/internet-gateway"

  igw_name = "data-platform-igw"

  vpc_id = module.vpc.vpc_id
}


#Create NAT Gateway
module "nat_gateway" {
  source = "../modules/nat-gateway"

  nat_name = "data-platform-nat"

  public_subnet_id = module.public_subnet_1a.subnet_id
}


#Create Route Tables

module "public_route_table" {
  source = "../modules/route-table"

  route_table_name = "public-route-table"

  vpc_id = module.vpc.vpc_id

  gateway_id = module.internet_gateway.igw_id

  subnet_ids = [
    module.public_subnet_1a.subnet_id
  ]
}

module "private_route_table" {
  source = "../modules/route-table"

  route_table_name = "private-route-table"

  vpc_id = module.vpc.vpc_id

  nat_gateway_id = module.nat_gateway.nat_gateway_id

  subnet_ids = [
    module.private_subnet_1a.subnet_id,
    module.private_subnet_1b.subnet_id
  ]
}

#Create Security Groups
module "sg_public_nat" {
  source = "../modules/security-group"

  security_group_name = "public-nat-sg"

  description = "Security group for public subnet with NAT Gateway"

  vpc_id = module.vpc.vpc_id

  ingress_rules = [
    {
      from_port = 443
      to_port   = 443
      protocol  = "tcp"

      cidr_blocks = ["0.0.0.0/0"]

      description = "HTTPS from anywhere"
    }
  ]
}


module "sg_private_compute" {
  source = "../modules/security-group"

  security_group_name = "private-compute-sg"

  description = "Security group for compute resources"

  vpc_id = module.vpc.vpc_id

  ingress_rules = [
    {
      from_port = 0
      to_port   = 0
      protocol  = "-1"

      self = true

      description = "Allow all traffic from itself"
    },

    {
      from_port = 0
      to_port   = 0
      protocol  = "-1"

      source_security_group_id = module.sg_public_nat.security_group_id

      description = "Allow all traffic from public SG"
    }
  ]
}

module "sg_private_db" {
  source = "../modules/security-group"

  security_group_name = "private-db-sg"

  description = "Security group for databases"

  vpc_id = module.vpc.vpc_id

  ingress_rules = [
    {
      from_port = 3306
      to_port   = 3306
      protocol  = "tcp"

      source_security_group_id = module.sg_private_compute.security_group_id

      description = "MySQL from compute SG"
    },

    {
      from_port = 5432
      to_port   = 5432
      protocol  = "tcp"

      source_security_group_id = module.sg_private_compute.security_group_id

      description = "PostgreSQL from compute SG"
    }
  ]
}



#Create VPC Endpoint
module "s3_endpoint" {
  source = "../modules/vpc-endpoint"

  endpoint_name = "s3-gateway-endpoint"

  vpc_id = module.vpc.vpc_id

  service_name = "com.amazonaws.us-east-1.s3"

  endpoint_type = "Gateway"

  route_table_ids = [
    module.private_route_table.route_table_id
  ]
}


module "dynamodb_endpoint" {
  source = "../modules/vpc-endpoint"

  endpoint_name = "dynamodb-gateway-endpoint"

  vpc_id = module.vpc.vpc_id

  service_name = "com.amazonaws.us-east-1.dynamodb"

  endpoint_type = "Gateway"

  route_table_ids = [
    module.private_route_table.route_table_id
  ]
}


module "secretsmanager_endpoint" {
  source = "../modules/vpc-endpoint"

  endpoint_name = "secretsmanager-interface-endpoint"

  vpc_id = module.vpc.vpc_id

  service_name = "com.amazonaws.us-east-1.secretsmanager"

  endpoint_type = "Interface"

  subnet_ids = [
    module.private_subnet_1a.subnet_id,
    module.private_subnet_1b.subnet_id
  ]

  security_group_ids = [
    module.sg_private_compute.security_group_id
  ]
}