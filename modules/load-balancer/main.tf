resource "aws_lb" "load_balancer" {
  name               = "${var.name}-alb"
  internal           = var.internal
  load_balancer_type = var.load_balancer_type # Use "application" for HTTP/S traffic
  subnets            = var.subnet_ids
  security_groups    = var.security_group_ids

  enable_deletion_protection = var.enable_deletion_protection
  idle_timeout               = var.idle_timeout

  tags = {
    Name = "${var.name}-alb"
  }
}

resource "aws_lb_target_group" "target_group" {
  name        = "${var.name}-tg"
  port        = var.target_port
  protocol    = var.protocol
  vpc_id      = var.vpc_id
  target_type = var.target_type # ECS tasks with awsvpc network mode

  health_check {
    path                = var.healthCheck_path
    matcher             = var.matcher
    interval            = var.healthcheck_interval
    port                = var.target_port
    protocol            = var.protocol
    healthy_threshold   = var.healthcheck_healthy_threshold
    unhealthy_threshold = var.healthcheck_unhealthy_threshold
    timeout             = var.healthcheck_healthy_timeout
  }
  tags = {
    Name = "${var.name}-tg"
  }
}


resource "aws_lb_listener" "tcp_listner" {
  load_balancer_arn = aws_lb.load_balancer.arn
  port              = var.target_port
  protocol          = var.protocol

  default_action {
    type             = var.action_type
    target_group_arn = aws_lb_target_group.target_group.arn
  }
}
