# Las dos subredes privadas donde puede vivir el RDS (AWS exige al menos dos zonas)
resource "aws_db_subnet_group" "db" {
  name       = "${var.name}-db-subnets"
  subnet_ids = var.private_subnet_ids
}

# Contraseña generada por Terraform (no queda escrita en el código)
resource "random_password" "db" {
  length  = 20
  special = false
}

# PostgreSQL gestionado por AWS, sin acceso público
resource "aws_db_instance" "db" {
  identifier             = "${var.name}-db"
  engine                 = "postgres"
  engine_version         = "16"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "payments"
  username               = "payment"
  password               = random_password.db.result
  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false
  skip_final_snapshot    = true
}
