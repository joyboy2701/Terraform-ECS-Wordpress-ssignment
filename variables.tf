variable "VPC" {
  description = "Configurations for VPC"
  type = object({
    vpc_name                = string
    vpc_cidr                = string
    environment             = string
    subnet_types            = map(string)
    public_subnet_cidrs     = list(string)
    private_subnet_cidrs    = list(string)
    azs                     = list(string)
    cidr_block              = string
    domain                  = string
    map_public_ip_on_launch = bool
    dns_host_name           = bool
    enable_dns_support      = bool
  })
}
variable "SG" {
  description = "Configurations for Security Groups"
  type = object({
    http_port    = number
    cidr_block   = string
    mysql_port   = number
    tcp_protocol = string
    protocol_all = number
    all_ports    = number
    environment  = string
    https_port   = number
  })
}
variable "key_name" {
  description = "Key pair for SSH "
  type        = string
  sensitive   = true
}
variable "launch_type" {
  type = string
}
variable "Cluster" {
  description = "Configurations for Security Groups"
  type = object({
    name           = string
    execution_role = string
  })
}
variable "load_balancer" {
  description = "Configurations for load balancer"
  type = object({
    name                            = string
    target_port                     = number
    protocol                        = string
    load_balancer_type              = string
    target_type                     = string
    internal                        = bool
    enable_deletion_protection      = bool
    idle_timeout                    = number
    healthcheck_healthy_threshold   = number
    healthcheck_unhealthy_threshold = number
    healthcheck_timeout             = number
    healthcheck_interval            = number
    action_type                     = string
    matcher                         = string
    healthCheck_path                = string
  })
}
variable "wordpress_task" {
  type = object({
    name                     = string
    container_image          = string
    container_port           = number
    environment              = map(string)
    cpu                      = string
    memory                   = string
    aws_region               = string
    requires_compatibilities = optional(list(string))


  })
}

variable "wordpress_service" {
  description = "WordPress ECS Service configuration"
  type = object({
    name                       = string
    desired_count              = number
    scheduling_strategy        = string
    deployment_minimum_healthy = number
    deployment_maximum_percent = number
    assign_public_ip           = bool
    deployment_controller_type = string
    load_balancer = object({
      container_name = string
      container_port = number
    })
  })
}

variable "ecs_ec2_capacity" {
  description = "EC2 capacity configuration for ECS cluster (used only if launch_type = EC2)"
  type = object({
    instance_type                  = string
    desired_capacity               = number
    min_size                       = number
    max_size                       = number
    managed_termination_protection = string
    maximum_scaling_step_size      = number
    minimum_scaling_step_size      = number
    target_capacity                = number
    managed_scaling_status         = string
  })
  default = null
}

variable "db_config" {
  description = "Configuration object for RDS database"
  type = object({
    db_name                = string
    db_username            = string
    db_password            = string
    engine                 = string
    engine_version         = string
    instance_class         = string
    skip_final_snapshot    = bool
    publicly_accessible    = bool
    allocated_storage      = number
    db_subnet_group_name   = string
    db_instance_identifier = string
  })
}
