resource "aws_security_group" "this" {
  name        = var.security_group_name
  description = var.description
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules

    content {
      from_port = ingress.value.from_port
      to_port   = ingress.value.to_port
      protocol  = ingress.value.protocol

      cidr_blocks = try(ingress.value.cidr_blocks, null)

      security_groups = try(
        ingress.value.source_security_group_id != null
        ? [ingress.value.source_security_group_id]
        : null,
        null
      )

      self = try(ingress.value.self, null)

      description = ingress.value.description
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]

    description = "Allow all outbound traffic"
  }

  tags = {
    Name = var.security_group_name
  }
}
