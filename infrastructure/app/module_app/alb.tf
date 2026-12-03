# ALB público en las dos subredes públicas (AWS exige al menos dos zonas)
resource "aws_lb" "alb" {
  name               = "${var.name}-alb"
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids
}

# Target group: el puerto 8000 de Payment, con health check
resource "aws_lb_target_group" "payment" {
  name     = "${var.name}-tg"
  port     = 8000
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path = "/payment/health"
  }
}

# Registra la EC2 de Payment en el target group
resource "aws_lb_target_group_attachment" "payment" {
  target_group_arn = aws_lb_target_group.payment.arn
  target_id        = aws_instance.payment.id
}

# Listener: el ALB escucha en el 80 y reenvía al target group
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.payment.arn
  }
}
