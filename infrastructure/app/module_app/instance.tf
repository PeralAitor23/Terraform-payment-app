# ── Bastion (subred pública 1, con IP pública) ───────────────────────────────
resource "aws_instance" "bastion" {
  ami                         = var.ami
  instance_type               = var.bastion_instance_type
  key_name                    = var.key_name
  subnet_id                   = var.public_subnet_1_id
  vpc_security_group_ids      = [var.bastion_security_group_id]
  associate_public_ip_address = true
  user_data                   = local.bastion_user_data

  tags = { Name = "${var.project_name}-bastion" }

  # Copia el .pem al bastion para poder saltar desde él a la EC2 privada
  provisioner "file" {
    source      = var.private_key_path
    destination = "/home/ec2-user/${var.key_name}.pem"

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file(var.private_key_path)
      host        = self.public_ip
    }
  }

  # Permisos 400 a la clave copiada (si no, SSH no la acepta)
  provisioner "remote-exec" {
    inline = ["chmod 400 /home/ec2-user/${var.key_name}.pem"]

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file(var.private_key_path)
      host        = self.public_ip
    }
  }
}

# ── Payment (subred privada 1, sin IP pública) ───────────────────────────────
# Sale a Internet por el NAT Gateway para instalar Docker y clonar el repo.
resource "aws_instance" "payment" {
  ami                         = var.ami
  instance_type               = var.app_instance_type
  key_name                    = var.key_name
  subnet_id                   = var.private_subnet_1_id
  vpc_security_group_ids      = [var.app_security_group_id]
  associate_public_ip_address = false
  user_data                   = local.payment_user_data
  user_data_replace_on_change = true # si cambia el script, se recrea la instancia

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = { Name = "${var.project_name}-payment" }
}
