VPC = {
  vpc_name             = "my-wordpress-vpc"
  vpc_cidr             = "10.0.0.0/24"
  public_subnet_cidrs  = ["10.0.0.0/26", "10.0.0.64/26"] # Within 10.0.0.0/24
  private_subnet_cidrs = ["10.0.0.128/26", "10.0.0.192/26"]
  azs                  = ["us-east-1a", "us-east-1b"]
  environment          = "dev"
  subnet_types = {
    public  = "public"
    private = "private"
  }
  cidr_block              = "0.0.0.0/0"
  domain                  = "vpc"
  map_public_ip_on_launch = true
  enable_dns_support      = true
  dns_host_name           = true

}

load_balancer = {
  name                            = "alb"
  target_port                     = 80
  protocol                        = "HTTP"
  load_balancer_type              = "application"
  target_type                     = "ip"
  internal                        = false
  enable_deletion_protection      = false
  idle_timeout                    = 60
  healthcheck_healthy_threshold   = 2
  healthcheck_unhealthy_threshold = 2
  healthcheck_timeout             = 5
  healthcheck_interval            = 30
  action_type                     = "forward"
  healthCheck_path                = "/wp-login.php"
  matcher                         = "200-399"
}

key_name = "Apps-keypair"

SG = {
  cidr_block   = "0.0.0.0/0"
  http_port    = 80
  mysql_port   = 3306
  https_port   = 443
  tcp_protocol = "tcp"
  protocol_all = "-1"
  all_ports    = 0
  environment  = "dev"
}
Cluster = {
  name           = "happy-wordpress"
  execution_role = "ecsTaskExecutionRole"
  launch_type = "FARGATE"
}
wordpress_task = {
  name            = "wordpress"
  container_image = "wordpress:latest"
  container_port  = 80
  environment = {
    WORDPRESS_DB_USER     = "wpuser"
    WORDPRESS_DB_PASSWORD = "SuperSecretPassword"
    WORDPRESS_DB_NAME     = "wordpress"
  }
  # healthcheck_command      = ["CMD-SHELL", "bash -c 'until curl -f http://localhost/ ; do sleep 5; done'"]
  # healthcheck_interval     = 30
  # healthcheck_retries      = 5
  # healthcheck_start_period = 180
  # healthcheck_timeout      = 5
  cpu                      = 512
  memory                   = 1024
  aws_region               = "us-east-1"
  requires_compatibilities = ["EC2"]
}

wordpress_service = {
  name                       = "wordpress-service"
  desired_count              = 1
  platform_version           = "LATEST"
  scheduling_strategy        = "REPLICA"
  deployment_minimum_healthy = 50
  deployment_maximum_percent = 100
  assign_public_ip           = false
  deployment_controller_type = "ECS"
  load_balancer = {
    container_name = "wordpress"
    container_port = 80
  }
}

ecs_ec2_capacity = {
  instance_type                  = "t3.small"
  desired_capacity               = 1
  min_size                       = 1
  max_size                       = 3
  managed_termination_protection = "ENABLED"
  maximum_scaling_step_size      = 1000
  minimum_scaling_step_size      = 1
  target_capacity                = 100
  managed_scaling_status         = "ENABLED"
}
db_config = {
  db_name                = "wordpress"
  db_username            = "wpuser"
  db_password            = "SuperSecretPassword"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  skip_final_snapshot    = true
  publicly_accessible    = false
  allocated_storage      = 20
  db_subnet_group_name   = "wordpress-db-subnet-group"
  db_instance_identifier = "wordpress-db-instance"
}