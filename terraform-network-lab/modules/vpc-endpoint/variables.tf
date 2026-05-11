variable "vpc_id" {
  type = string
}

variable "service_name" {
  type = string
}

variable "endpoint_type" {
  type = string
}

variable "route_table_ids" {
  type    = list(string)
  default = []
}

variable "subnet_ids" {
  type    = list(string)
  default = []
}

variable "security_group_ids" {
  type    = list(string)
  default = []
}

variable "endpoint_name" {
  type = string
}