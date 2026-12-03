output "bastion_public_dns" {
  description = "DNS público del bastion"
  value       = module.payment.bastion_public_dns
}

output "payment_private_ip" {
  description = "IP privada de la EC2 de Payment"
  value       = module.payment.payment_private_ip
}

output "alb_dns_name" {
  description = "DNS público del Application Load Balancer"
  value       = module.payment.alb_dns_name
}

output "app_url" {
  description = "Swagger de Payment a través del ALB"
  value       = "http://${module.payment.alb_dns_name}/docs"
}

output "ssh_bastion" {
  description = "Comando para entrar al bastion desde tu PC"
  value       = "ssh -i ${var.private_key_path} ec2-user@${module.payment.bastion_public_dns}"
}

output "ssh_payment_from_bastion" {
  description = "Comando para saltar del bastion a la EC2 privada"
  value       = "ssh -i ~/${var.key_name}.pem ec2-user@${module.payment.payment_private_ip}"
}
