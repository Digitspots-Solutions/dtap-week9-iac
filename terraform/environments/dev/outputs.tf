output "vpc_id" {
  description = "ID of the demo VPC"
  value       = module.networking.vpc_id
}

output "alb_dns_name" {
  description = "Public DNS name of the load balancer — this is the 'router' that flips Blue/Green traffic (Thursday, Slide 03)"
  value       = module.compute.alb_dns_name
}

output "app_security_group_id" {
  description = "Security group used for the drift-detection demo (Tuesday, Slide 03)"
  value       = module.networking.app_security_group_id
}
