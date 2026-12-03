# Bastion: subred pública 1, con IP pública. Solo sirve para entrar por SSH a la red privada.
resource "aws_instance" "bastion" {
  ami                    = var.ami
  instance_type          = "t3.micro"
  key_name               = var.key_name
  subnet_id              = var.public_subnet_ids[0]
  vpc_security_group_ids = [var.bastion_sg_id]
  tags                   = { Name = "${var.name}-bastion" }
}

# Payment: subred privada 1, sin IP pública. Al arrancar ejecuta user_data.sh.
resource "aws_instance" "payment" {
  ami                         = var.ami
  instance_type               = "t3.micro"
  key_name                    = var.key_name
  subnet_id                   = var.private_subnet_ids[0]
  vpc_security_group_ids      = [var.app_sg_id]
  user_data_replace_on_change = true

  # templatefile rellena las variables del script (repo y conexión al RDS)
  user_data = templatefile("${path.module}/user_data.sh", {
    repo_url     = var.repo_url
    database_url = "postgresql://${aws_db_instance.db.username}:${random_password.db.result}@${aws_db_instance.db.address}:5432/${aws_db_instance.db.db_name}?sslmode=require"
  })

  tags = { Name = "${var.name}-payment" }
}
