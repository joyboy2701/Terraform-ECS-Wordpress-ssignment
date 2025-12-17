resource "aws_security_group" "wordpress" {
  name        = "wordpress-sg-${var.environment}"
  description = "Security group for WordPress Container"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = var.http_port
    to_port     = var.http_port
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
    Name        = "wordpress-sg-${var.environment}"
    Environment = var.environment
  }
}
resource "aws_security_group" "load_balancer" {
  name        = "lb-sg-${var.environment}"
  description = "Security group for load Balancer"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = var.mysql_port
    to_port     = var.mysql_port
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

resource "aws_security_group" "database" {
  name        = "database-sg-${var.environment}"
  description = "Security group for MySQL database"
  vpc_id      = var.vpc_id

  # Allow MySQL from WordPress security group
  ingress {
    from_port       = var.mysql_port
    to_port         = var.mysql_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.load_balancer.id] # Use .id and security_groups parameter
  }

  egress {
    from_port   = var.all_ports
    to_port     = var.all_ports
    protocol    = var.protocol_all
    cidr_blocks = [var.cidr_block]
  }

  tags = {
    Name        = "database-sg-${var.environment}"
    Environment = var.environment
  }
}
resource "aws_security_group" "ecs_instance" {
  count       = var.launch_type == "EC2" ? 1 : 0
  name        = "ecs-instance-sg-${var.environment}"
  description = "Security group for ECS EC2 instances"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = var.http_port
    to_port         = var.http_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.load_balancer.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_security_group" "rds" {
  name        = "rds-sg-${var.environment}"
  description = "Security group for RDS"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = var.mysql_port
    to_port         = var.mysql_port
    protocol        = var.tcp_protocol
    security_groups = [aws_security_group.wordpress.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "rds-sg-${var.environment}"
    Environment = var.environment
  }
}
