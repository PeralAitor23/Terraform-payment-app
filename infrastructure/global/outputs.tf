# Estos outputs quedan guardados en terraform.tfstate y los lee el proyecto app

output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_1_id" {
  value = aws_subnet.public_1.id
}

output "public_subnet_2_id" {
  value = aws_subnet.public_2.id
}

output "private_subnet_1_id" {
  value = aws_subnet.private_1.id
}

output "private_subnet_2_id" {
  value = aws_subnet.private_2.id
}

output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "bastion_security_group_id" {
  value = aws_security_group.bastion.id
}

output "app_security_group_id" {
  value = aws_security_group.app.id
}

output "nat_gateway_public_ip" {
  description = "IP elástica con la que salen a Internet las subredes privadas"
  value       = aws_eip.nat.public_ip
}
