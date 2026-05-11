output "existing_vpc_ids" {
  value = data.aws_vpcs.existing.ids
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_id" {
  value = module.public_subnet_1a.subnet_id
}

output "private_subnet_1a_id" {
  value = module.private_subnet_1a.subnet_id
}

output "private_subnet_1b_id" {
  value = module.private_subnet_1b.subnet_id
}

output "internet_gateway_id" {
  value = module.internet_gateway.igw_id
}

output "nat_gateway_id" {
  value = module.nat_gateway.nat_gateway_id
}

output "nat_elastic_ip" {
  value = module.nat_gateway.elastic_ip
}

output "public_route_table_id" {
  value = module.public_route_table.route_table_id
}

output "private_route_table_id" {
  value = module.private_route_table.route_table_id
}

output "sg_public_nat_id" {
  value = module.sg_public_nat.security_group_id
}

output "sg_private_compute_id" {
  value = module.sg_private_compute.security_group_id
}

output "sg_private_db_id" {
  value = module.sg_private_db.security_group_id
}

output "s3_endpoint_id" {
  value = module.s3_endpoint.endpoint_id
}

output "dynamodb_endpoint_id" {
  value = module.dynamodb_endpoint.endpoint_id
}

output "secretsmanager_endpoint_id" {
  value = module.secretsmanager_endpoint.endpoint_id
}