# ── Application Load Balancer (en las dos subredes públicas) ─────────────────
resource "aws_lb" "alb" {
  name               = "${var.project_name}-alb"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [var.alb_security_group_id]
  subnets            = [var.public_subnet_1_id, var.public_subnet_2_id]

  tags = { Name = "${var.project_name}-alb" }
}

# ── Target group: a dónde reenvía el ALB (puerto 8000 de Payment) ────────────
resource "aws_lb_target_group" "payment" {
  name        = "${var.project_name}-tg"
  port        = 8000
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    path                = "/payment/health"
    port                = "traffic-port"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = { Name = "${var.project_name}-tg" }
}

# Registra la EC2 privada de Payment en el target group
resource "aws_lb_target_group_attachment" "payment" {
  target_group_arn = aws_lb_target_group.payment.arn
  target_id        = aws_instance.payment.id
  port             = 8000
}

# ── Listener: el ALB escucha en el 80 y reenvía al target group ──────────────
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.payment.arn
  }
}
