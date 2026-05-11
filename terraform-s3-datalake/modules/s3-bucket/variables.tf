variable "bucket_name" {
  type = string
}

variable "enable_versioning" {
  type    = bool
  default = true
}

variable "enable_encryption" {
  type    = bool
  default = true
}

variable "logging_bucket_name" {
  type    = string
  default = null
}

variable "logging_prefix" {
  type    = string
  default = null
}