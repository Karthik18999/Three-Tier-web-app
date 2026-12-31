# variables.tf
variable "aws_region" {
  default = "us-east-1"
}

variable "project_name" {
  default = "three-tier-app"
}

variable "db_username" {
  default = "appadmin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "bucket_name" {
  description = "Must be globally unique across AWS"
  type        = string
}

