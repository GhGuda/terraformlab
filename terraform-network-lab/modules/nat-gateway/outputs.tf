output "nat_gateway_id" {
  value = aws_nat_gateway.this.id
}

output "elastic_ip" {
  value = aws_eip.this.public_ip
}