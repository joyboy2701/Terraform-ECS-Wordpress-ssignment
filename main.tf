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

resource "null_resource" "mysql_ip_lookup" {
  depends_on = [module.ecs_service_mysql]

  provisioner "local-exec" {
    command = <<EOT
      echo "Waiting for MySQL ECS service to become stable..."
      aws ecs wait services-stable \
        --cluster ${module.ecs_cluster.cluster_arn} \
        --services ${module.ecs_service_mysql.service_name}

      echo "Service is stable. Fetching IP..."
      task_arn=$(aws ecs list-tasks \
        --cluster ${module.ecs_cluster.cluster_arn} \
        --service-name ${module.ecs_service_mysql.service_name} \
        --desired-status RUNNING \
        --query "taskArns[0]" --output text)

      mysql_ip=$(aws ecs describe-tasks \
        --cluster ${module.ecs_cluster.cluster_arn} \
        --tasks $task_arn \
        --query "tasks[0].attachments[0].details[?name=='privateIPv4Address'].value" \
        --output text)

      echo $mysql_ip > ${path.root}/mysql_ip.txt

    EOT
  }
}

data "local_file" "mysql_ip" {
  depends_on = [null_resource.mysql_ip_lookup]
  filename   = "${path.root}/mysql_ip.txt"
}

locals {
  mysql_private_ip = trimspace(data.local_file.mysql_ip.content)
}

module "vpc" {

  source               = "./modules/vpc"
  vpc_name             = var.VPC.vpc_name
  vpc_cidr             = var.VPC.vpc_cidr
  environment          = var.VPC.environment
  subnet_types         = var.VPC.subnet_types
  cidr_block           = var.VPC.cidr_block
  public_subnet_cidrs  = var.VPC.public_subnet_cidrs
  private_subnet_cidrs = var.VPC.private_subnet_cidrs
  azs                  = var.VPC.azs
  domain               = var.VPC.domain
  map_public_ip_on_launch = var.VPC.map_public_ip_on_launch
  enable_dns_support = var.VPC.enable_dns_support
  dns_host_name = var.VPC.dns_host_name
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
}

module "td_mysql" {
  source = "./modules/task_definition"

  name                     = var.mysql_task.name
  container_image          = var.mysql_task.container_image
  container_port           = var.mysql_task.container_port
  environment              = var.mysql_task.environment
  healthcheck_command      = var.mysql_task.healthcheck_command
  healthcheck_interval     = var.mysql_task.healthcheck_interval
  healthcheck_retries      = var.mysql_task.healthcheck_retries
  healthcheck_start_period = var.mysql_task.healthcheck_start_period
  healthcheck_timeout      = var.mysql_task.healthcheck_timeout
  cpu                      = var.mysql_task.cpu
  memory                   = var.mysql_task.memory
  aws_region               = var.mysql_task.aws_region
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  requires_compatibilities = var.mysql_task.requires_compatibilities
}

module "ecs_service_mysql" {
  source                     = "./modules/ecs_service"
  name                       = var.mysql_service.name
  cluster_arn                = module.ecs_cluster.cluster_arn
  task_definition            = module.td_mysql.task_definition_arn
  desired_count              = var.mysql_service.desired_count
  subnets                    = module.vpc.private_subnet_ids
  security_groups            = [module.security_groups.database_sg_id]
  assign_public_ip           = var.mysql_service.assign_public_ip
  deployment_controller_type = var.mysql_service.deployment_controller_type
}

module "ecs_cluster" {
  source       = "./modules/ecs_cluster"
  cluster_name = var.Cluster.name
}

module "td_wordpress" {
  source     = "./modules/task_definition"
  depends_on = [null_resource.mysql_ip_lookup]

  name            = var.wordpress_task.name
  container_image = var.wordpress_task.container_image
  container_port  = var.wordpress_task.container_port
  environment = merge(
    var.wordpress_task.environment,
    {
      WORDPRESS_DB_HOST = "${local.mysql_private_ip}:${var.mysql_task.container_port}"
    }
  )
  healthcheck_command      = var.wordpress_task.healthcheck_command
  healthcheck_interval     = var.wordpress_task.healthcheck_interval
  healthcheck_retries      = var.wordpress_task.healthcheck_retries
  healthcheck_start_period = var.wordpress_task.healthcheck_start_period
  healthcheck_timeout      = var.wordpress_task.healthcheck_timeout
  cpu                      = var.wordpress_task.cpu
  memory                   = var.wordpress_task.memory
  aws_region               = var.wordpress_task.aws_region
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  requires_compatibilities = var.wordpress_task.requires_compatibilities

}

module "ecs_service_wordpress" {
  source                     = "./modules/ecs_service"
  name                       = var.wordpress_service.name
  cluster_arn                = module.ecs_cluster.cluster_arn
  task_definition            = module.td_wordpress.task_definition_arn
  desired_count              = var.wordpress_service.desired_count
  subnets                    = module.vpc.public_subnet_ids
  security_groups            = [module.security_groups.wordpress_sg_id]
  assign_public_ip           = var.wordpress_service.assign_public_ip
  deployment_controller_type = var.wordpress_service.deployment_controller_type
}
