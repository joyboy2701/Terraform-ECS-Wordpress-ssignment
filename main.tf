# IAM role for ECS task execution
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

module "vpc" {

  source                  = "./modules/vpc"
  vpc_name                = var.VPC.vpc_name
  vpc_cidr                = var.VPC.vpc_cidr
  environment             = var.VPC.environment
  subnet_types            = var.VPC.subnet_types
  cidr_block              = var.VPC.cidr_block
  public_subnet_cidrs     = var.VPC.public_subnet_cidrs
  private_subnet_cidrs    = var.VPC.private_subnet_cidrs
  azs                     = var.VPC.azs
  domain                  = var.VPC.domain
  map_public_ip_on_launch = var.VPC.map_public_ip_on_launch
  enable_dns_support      = var.VPC.enable_dns_support
  dns_host_name           = var.VPC.dns_host_name
}

module "security_groups" {
  source       = "./modules/security-groups"
  cidr_block   = var.SG.cidr_block
  all_ports    = var.SG.all_ports
  tcp_protocol = var.SG.tcp_protocol
  protocol_all = var.SG.protocol_all
  vpc_id       = module.vpc.vpc_id
  environment  = var.SG.environment
  http_port    = var.SG.http_port
  mysql_port   = var.SG.mysql_port
  launch_type  = var.launch_type
}
module "load_balancer" {
  source = "./modules/load-balancer"

  name                            = var.load_balancer.name
  vpc_id                          = module.vpc.vpc_id
  subnet_ids                      = module.vpc.private_subnet_ids
  security_group_ids              = [module.security_groups.alb_sg_id]
  target_port                     = var.Cluster.container_port
  protocol                        = var.load_balancer.protocol
  load_balancer_type              = var.load_balancer.load_balancer_type
  target_type                     = var.load_balancer.target_type
  internal                        = var.load_balancer.internal
  enable_deletion_protection      = var.load_balancer.enable_deletion_protection
  idle_timeout                    = var.load_balancer.idle_timeout
  healthcheck_healthy_threshold   = var.load_balancer.healthcheck_healthy_threshold
  healthcheck_unhealthy_threshold = var.load_balancer.healthcheck_unhealthy_threshold
  healthcheck_interval            = var.load_balancer.healthcheck_interval
  action_type                     = var.load_balancer.action_type
  healthcheck_healthy_timeout     = var.load_balancer.healthcheck_timeout
}

# module "td_mysql" {
#   source = "./modules/task_definition"

#   name                     = var.mysql_task.name
#   container_image          = var.mysql_task.container_image
#   container_port           = var.mysql_task.container_port
#   environment              = var.mysql_task.environment
#   healthcheck_command      = var.mysql_task.healthcheck_command
#   healthcheck_interval     = var.mysql_task.healthcheck_interval
#   healthcheck_retries      = var.mysql_task.healthcheck_retries
#   healthcheck_start_period = var.mysql_task.healthcheck_start_period
#   healthcheck_timeout      = var.mysql_task.healthcheck_timeout
#   cpu                      = var.mysql_task.cpu
#   memory                   = var.mysql_task.memory
#   aws_region               = var.mysql_task.aws_region
#   execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
#   requires_compatibilities = var.mysql_task.requires_compatibilities
#   launch_type              = var.launch_type
# }

# module "ecs_service_mysql" {
#   source                     = "./modules/ecs_service"
#   name                       = var.mysql_service.name
#   cluster_arn                = module.ecs_cluster.cluster_arn
#   task_definition            = module.td_mysql.task_definition_arn
#   desired_count              = var.mysql_service.desired_count
#   subnets                    = module.vpc.private_subnet_ids
#   security_groups            = [module.security_groups.database_sg_id]
#   assign_public_ip           = var.mysql_service.assign_public_ip
#   deployment_controller_type = var.mysql_service.deployment_controller_type

#   load_balancer = {
#     target_group_arn = module.load_balancer.target_group_arn
#     container_name   = var.mysql_task.name
#     container_port   = var.mysql_task.container_port
#   }
# }

module "ecs_cluster" {
  source       = "./modules/ecs_cluster"
  cluster_name = var.Cluster.name
  launch_type  = var.launch_type

  task_definition_name = var.Cluster.task_definition_name
  container_image = var.Cluster.container_image
  container_port  = var.Cluster.container_port
  environment = merge(
    var.Cluster.environment,
    {
      WORDPRESS_DB_HOST = "${module.load_balancer.alb_dns_name}"
    }
  )
  healthcheck_command      = var.Cluster.healthcheck_command
  healthcheck_interval     = var.Cluster.healthcheck_interval
  healthcheck_retries      = var.Cluster.healthcheck_retries
  healthcheck_start_period = var.Cluster.healthcheck_start_period
  healthcheck_timeout      = var.Cluster.healthcheck_timeout
  cpu                      = var.Cluster.cpu
  memory                   = var.Cluster.memory
  aws_region               = var.Cluster.aws_region
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  requires_compatibilities = var.Cluster.requires_compatibilities


  service_name = var.Cluster.service_name
  cluster_arn                = module.ecs_cluster.cluster_arn
  task_definition            = module.ecs_cluster.task_definition_arn
  desired_count              = var.Cluster.desired_count
  subnets                    = module.vpc.public_subnet_ids
  security_groups            = [module.security_groups.wordpress_sg_id]
  assign_public_ip           = var.Cluster.assign_public_ip
  deployment_controller_type = var.Cluster.deployment_controller_type
  load_balancer              = null
  
}

# module "td_wordpress" {
#   source = "./modules/task_definition"

#   name            = var.wordpress_task.name
#   container_image = var.wordpress_task.container_image
#   container_port  = var.wordpress_task.container_port
#   environment = merge(
#     var.wordpress_task.environment,
#     {
#       WORDPRESS_DB_HOST = "${module.load_balancer.alb_dns_name}"
#     }
#   )
#   healthcheck_command      = var.wordpress_task.healthcheck_command
#   healthcheck_interval     = var.wordpress_task.healthcheck_interval
#   healthcheck_retries      = var.wordpress_task.healthcheck_retries
#   healthcheck_start_period = var.wordpress_task.healthcheck_start_period
#   healthcheck_timeout      = var.wordpress_task.healthcheck_timeout
#   cpu                      = var.wordpress_task.cpu
#   memory                   = var.wordpress_task.memory
#   aws_region               = var.wordpress_task.aws_region
#   execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
#   requires_compatibilities = var.wordpress_task.requires_compatibilities
#   launch_type              = var.launch_type

# }

# module "ecs_service_wordpress" {
#   source                     = "./modules/ecs_service"
#   name                       = var.wordpress_service.name
#   cluster_arn                = module.ecs_cluster.cluster_arn
#   task_definition            = module.td_wordpress.task_definition_arn
#   desired_count              = var.wordpress_service.desired_count
#   subnets                    = module.vpc.public_subnet_ids
#   security_groups            = [module.security_groups.wordpress_sg_id]
#   assign_public_ip           = var.wordpress_service.assign_public_ip
#   deployment_controller_type = var.wordpress_service.deployment_controller_type
#   load_balancer              = null
# }
module "ecs_ec2_capacity" {
  count = var.launch_type == "EC2" ? 1 : 0

  source          = "./modules/ecs_ec2_capacity"
  cluster_name    = var.Cluster.name
  subnets         = module.vpc.private_subnet_ids
  security_groups = [module.security_groups.ecs_instance_sg_id]

  instance_type    = var.ecs_ec2_capacity.instance_type
  desired_capacity = var.ecs_ec2_capacity.desired_capacity
  min_size         = var.ecs_ec2_capacity.min_size
  max_size         = var.ecs_ec2_capacity.max_size
  launch_type      = var.launch_type

  depends_on = [module.ecs_cluster]
}