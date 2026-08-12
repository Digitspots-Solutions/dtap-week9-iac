variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "active_color" {
  description = "Which target group the ALB listener currently sends traffic to — flip this to demo Blue/Green (Thursday, Slide 03)"
  type        = string
  default     = "blue"

  validation {
    condition     = contains(["blue", "green"], var.active_color)
    error_message = "active_color must be \"blue\" or \"green\"."
  }
}
