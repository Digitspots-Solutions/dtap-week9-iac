variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "allowed_ssh_cidr" {
  description = "The CIDR the code says SSH should be restricted to. Change this in the console during class to simulate drift, then re-run `terraform plan` to show Terraform catching it."
  type        = string
}
