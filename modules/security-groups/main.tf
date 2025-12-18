resource "aws_security_group" "wordpress" {
  name        = "wordpress-sg-${var.environment}"
  description = "Security group for WordPress Container"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = var.http_port
    to_port         = var.http_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.load_balancer.id]
  }

  egress {
    from_port   = var.all_ports
    to_port     = var.all_ports
    protocol    = var.protocol_all
    cidr_blocks = [var.cidr_block]
  }

  tags = {
    Name        = "wordpress-sg-${var.environment}"
    Environment = var.environment
  }
}

# Load Balancer Security Group
resource "aws_security_group" "load_balancer" {
  name        = "lb-sg-${var.environment}"
  description = "Security group for Load Balancer"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = var.http_port
    to_port     = var.http_port
    protocol    = var.tcp_protocol
    cidr_blocks = [var.cidr_block] # public access to LB
  }

  ingress {
    from_port   = var.https_port
    to_port     = var.https_port
    protocol    = var.tcp_protocol
    cidr_blocks = [var.cidr_block]
  }

  egress {
    from_port   = var.all_ports
    to_port     = var.all_ports
    protocol    = var.protocol_all
    cidr_blocks = [var.cidr_block]
  }

  tags = {
    Name        = "lb-sg-${var.environment}"
    Environment = var.environment
  }
}


resource "aws_security_group" "ecs_instance" {
  count       = var.launch_type == "EC2" ? 1 : 0
  name        = "ecs-instance-sg-${var.environment}"
  description = "Security group for ECS EC2 instances"
  vpc_id      = var.vpc_id

  # Allow HTTP/HTTPS from LB
  ingress {
    from_port       = var.http_port
    to_port         = var.http_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.load_balancer.id]
  }

  ingress {
    from_port       = var.https_port
    to_port         = var.https_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.load_balancer.id]
  }

  egress {
    from_port   = var.all_ports
    to_port     = var.all_ports
    protocol    = var.protocol_all
    cidr_blocks = [var.cidr_block]
  }

  tags = {
    Name        = "ecs-instance-sg-${var.environment}"
    Environment = var.environment
  }
}
resource "aws_security_group" "rds" {
  name        = "rds-sg-${var.environment}"
  description = "Security group for RDS"
  vpc_id      = var.vpc_id

  # Allow MySQL from WordPress SG
  ingress {
    from_port       = var.mysql_port
    to_port         = var.mysql_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.wordpress.id]
  }

  # Allow MySQL from ECS EC2 instances only if EC2 launch type
  dynamic "ingress" {
    for_each = var.launch_type == "EC2" ? [1] : []
    content {
      from_port       = var.mysql_port
      to_port         = var.mysql_port
      protocol        = var.tcp_protocol
      security_groups = [aws_security_group.ecs_instance[0].id]
    }
  }

  egress {
    from_port   = var.all_ports
    to_port     = var.all_ports
    protocol    = var.protocol_all
    cidr_blocks = [var.cidr_block]
  }

  tags = {
    Name        = "rds-sg-${var.environment}"
    Environment = var.environment
  }
}
