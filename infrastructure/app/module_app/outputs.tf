output "bastion_public_dns" {
  value = aws_instance.bastion.public_dns
}

output "payment_private_ip" {
  value = aws_instance.payment.private_ip
}

output "alb_dns_name" {
  value = aws_lb.alb.dns_name
}
