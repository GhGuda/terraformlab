variable "route_table_name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "gateway_id" {
  type = string
  default = null
}

variable "nat_gateway_id" {
  type = string
  default = null
}

variable "subnet_ids" {
  type = list(string)
}