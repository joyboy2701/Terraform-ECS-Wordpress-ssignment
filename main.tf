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
  launch_type  = var.Cluster.launch_type
  https_port   = var.SG.https_port
}
module "load_balancer" {
  source = "./modules/load-balancer"

  name                            = var.load_balancer.name
  vpc_id                          = module.vpc.vpc_id
  subnet_ids                      = module.vpc.public_subnet_ids
  security_group_ids              = [module.security_groups.load_balancer_sg_id]
  target_port                     = var.load_balancer.target_port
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
  healthCheck_path                = var.load_balancer.healthCheck_path
  matcher                         = var.load_balancer.matcher
}

module "ecs_cluster" {
  source         = "./modules/ecs_cluster"
  cluster_name   = var.Cluster.name
  launch_type    = var.Cluster.launch_type
  execution_role = var.Cluster.execution_role

}

module "td_wordpress" {
  source = "./modules/task_definition"

  name            = var.wordpress_task.name
  container_image = var.wordpress_task.container_image
  container_port  = var.wordpress_task.container_port
  environment = merge(
    var.wordpress_task.environment,
    {
      WORDPRESS_DB_HOST = "${module.rds.endpoint}"
    }
  )
  cpu                      = var.wordpress_task.cpu
  memory                   = var.wordpress_task.memory
  aws_region               = var.wordpress_task.aws_region
  execution_role_arn       = module.ecs_cluster.ecs_task_execution_role
  requires_compatibilities = var.wordpress_task.requires_compatibilities
  launch_type              = var.Cluster.launch_type

}

module "ecs_service_wordpress" {
  source                     = "./modules/ecs_service"
  name                       = var.wordpress_service.name
  cluster_arn                = module.ecs_cluster.cluster_arn
  task_definition            = module.td_wordpress.task_definition_arn
  desired_count              = var.wordpress_service.desired_count
  subnets                    = module.vpc.private_subnet_ids
  security_groups            = [module.security_groups.wordpress_sg_id]
  assign_public_ip           = var.wordpress_service.assign_public_ip
  deployment_controller_type = var.wordpress_service.deployment_controller_type
  load_balancer = {
    target_group_arn = module.load_balancer.target_group_arn
    container_name   = var.wordpress_task.name
    container_port   = var.wordpress_task.container_port
  }
  launch_type = var.Cluster.launch_type
}
module "ecs_ec2_capacity" {
  count = var.Cluster.launch_type == "EC2" ? 1 : 0

  source          = "./modules/ecs_ec2_capacity"
  cluster_name    = var.Cluster.name
  subnets         = module.vpc.private_subnet_ids
  security_groups = [module.security_groups.ecs_instance_sg_id]

  instance_type                  = var.ecs_ec2_capacity.instance_type
  desired_capacity               = var.ecs_ec2_capacity.desired_capacity
  min_size                       = var.ecs_ec2_capacity.min_size
  max_size                       = var.ecs_ec2_capacity.max_size
  launch_type                    = var.Cluster.launch_type
  ecs_ami_id                     = data.aws_ami.ecs.id
  managed_termination_protection = var.ecs_ec2_capacity.managed_termination_protection
  maximum_scaling_step_size      = var.ecs_ec2_capacity.maximum_scaling_step_size
  minimum_scaling_step_size      = var.ecs_ec2_capacity.minimum_scaling_step_size
  target_capacity                = var.ecs_ec2_capacity.target_capacity
  managed_scaling_status         = var.ecs_ec2_capacity.managed_scaling_status

  depends_on = [module.ecs_cluster]
}
module "rds" {
  source = "./modules/rds"

  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  ecs_sg_id          = module.security_groups.ecs_instance_sg_id

  db_name     = var.db_config.db_name
  db_username = var.db_config.db_username
  db_password = var.db_config.db_password

  engine                 = var.db_config.engine
  engine_version         = var.db_config.engine_version
  instance_class         = var.db_config.instance_class
  rds_sg_id              = module.security_groups.rds_sg_id
  skip_final_snapshot    = var.db_config.skip_final_snapshot
  publicly_accessible    = var.db_config.publicly_accessible
  allocated_storage      = var.db_config.allocated_storage
  db_subnet_group_name   = var.db_config.db_subnet_group_name
  db_instance_identifier = var.db_config.db_instance_identifier

  depends_on = [module.vpc]
}