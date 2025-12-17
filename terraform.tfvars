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
  name                            = "mysql-alb"
  target_port                     = 3306
  protocol                        = "TCP"
  load_balancer_type              = "network"
  target_type                     = "ip"
  internal                        = true
  enable_deletion_protection      = false
  idle_timeout                    = 400
  healthcheck_healthy_threshold   = 2
  healthcheck_unhealthy_threshold = 2
  healthcheck_timeout             = 5
  healthcheck_interval            = 30
  action_type                     = "forward"
}

key_name = "Apps-keypair"

SG = {
  cidr_block   = "0.0.0.0/0"
  http_port    = 80
  mysql_port   = 3306
  tcp_protocol = "tcp"
  protocol_all = "-1"
  all_ports    = 0
  environment  = "dev"
}
Cluster = {
  name = "happy-wordpress"

  service_name                       = "wordpress-service"
  desired_count              = 1
  platform_version           = "LATEST"
  scheduling_strategy        = "REPLICA"
  deployment_minimum_healthy = 100
  deployment_maximum_percent = 200
  assign_public_ip           = true
  deployment_controller_type = "ECS"
  load_balancer = {
    container_name = "mysql"
    container_port = 80
  }
  task_definition_name           = "wordpress"
 container_image = "wordpress:latest"
  container_port  = 80
  environment = {
    WORDPRESS_DB_USER     = "wpuser"
    WORDPRESS_DB_PASSWORD = "StrongPasswordHere"
    WORDPRESS_DB_NAME     = "wordpress"
  }
  healthcheck_command      = ["CMD-SHELL", "bash -c 'until curl -f http://localhost/ ; do sleep 5; done'"]
  healthcheck_interval     = 30
  healthcheck_retries      = 5
  healthcheck_start_period = 180
  healthcheck_timeout      = 5
  cpu                      = 512
  memory                   = 1024
  aws_region               = "us-east-1"
  requires_compatibilities = ["FARGATE", "EC2"]

}

launch_type = "FARGATE"

# wordpress_task = {
#   taskname            = "wordpress"
#   container_image = "wordpress:latest"
#   container_port  = 80
#   environment = {
#     WORDPRESS_DB_USER     = "wpuser"
#     WORDPRESS_DB_PASSWORD = "StrongPasswordHere"
#     WORDPRESS_DB_NAME     = "wordpress"
#   }
#   healthcheck_command      = ["CMD-SHELL", "bash -c 'until curl -f http://localhost/ ; do sleep 5; done'"]
#   healthcheck_interval     = 30
#   healthcheck_retries      = 5
#   healthcheck_start_period = 180
#   healthcheck_timeout      = 5
#   cpu                      = 512
#   memory                   = 1024
#   aws_region               = "us-east-1"
#   requires_compatibilities = ["FARGATE", "EC2"]
# }

# mysql_task = {
#   name            = "mysql"
#   container_image = "mysql:5.7"
#   container_port  = 3306
#   environment = {
#     MYSQL_DATABASE      = "wordpress"
#     MYSQL_USER          = "wpuser"
#     MYSQL_PASSWORD      = "StrongPasswordHere"
#     MYSQL_ROOT_PASSWORD = "2701"
#   }
#   healthcheck_command      = ["CMD-SHELL", "mysqladmin ping -h 127.0.0.1 -uroot -p'2701' || exit 1"]
#   healthcheck_interval     = 30
#   healthcheck_retries      = 5
#   healthcheck_start_period = 120
#   healthcheck_timeout      = 5
#   cpu                      = 512
#   memory                   = 1024
#   aws_region               = "us-east-1"
#   requires_compatibilities = ["FARGATE", "EC2"]
# }

# WordPress service
# wordpress_service = {
#   name                       = "wordpress-service"
#   desired_count              = 1
#   platform_version           = "LATEST"
#   scheduling_strategy        = "REPLICA"
#   deployment_minimum_healthy = 100
#   deployment_maximum_percent = 200
#   assign_public_ip           = true
#   deployment_controller_type = "ECS"
#   load_balancer = {
#     container_name = "mysql"
#     container_port = 80
#   }
# }

# MySQL service
# mysql_service = {
#   name                       = "mysql-service"
#   desired_count              = 1
#   platform_version           = "LATEST"
#   scheduling_strategy        = "REPLICA"
#   deployment_minimum_healthy = 100
#   deployment_maximum_percent = 200
#   assign_public_ip           = false
#   deployment_controller_type = "ECS"
#   # load_balancer = {
#   #   container_name = "mysql"
#   #   container_port = 3306
#   # }
# }
ecs_ec2_capacity = {
  instance_type    = "t2.micro"
  desired_capacity = 2
  min_size         = 1
  max_size         = 3
}
