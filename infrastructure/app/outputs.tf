output "app_url" {
  description = "Swagger de Payment a través del ALB"
  value       = "http://${module.payment.alb_dns_name}/docs"
}

output "bastion_public_ip" {
  value = module.payment.bastion_public_ip
}

output "payment_private_ip" {
  value = module.payment.payment_private_ip
}

output "rds_endpoint" {
  value = module.payment.rds_endpoint
}
