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
    
    name = string

    task_definition_name     = string
    container_image          = string
    container_port           = number
    environment              = map(string)
    healthcheck_command      = list(string)
    healthcheck_interval     = number
    healthcheck_retries      = number
    healthcheck_start_period = number
    healthcheck_timeout      = number
    cpu                      = string
    memory                   = string
    aws_region               = string
    requires_compatibilities = optional(list(string))

    service_name               = string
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
  })
}
# variable "wordpress_task" {
#   type = object({
#     name                     = string
#     container_image          = string
#     container_port           = number
#     environment              = map(string)
#     healthcheck_command      = list(string)
#     healthcheck_interval     = number
#     healthcheck_retries      = number
#     healthcheck_start_period = number
#     healthcheck_timeout      = number
#     cpu                      = string
#     memory                   = string
#     aws_region               = string
#     requires_compatibilities = optional(list(string))


#   })
# }

# variable "mysql_task" {
#   type = object({
#     name                     = string
#     container_image          = string
#     container_port           = number
#     environment              = map(string)
#     healthcheck_command      = list(string)
#     healthcheck_interval     = number
#     healthcheck_retries      = number
#     healthcheck_start_period = number
#     healthcheck_timeout      = number
#     cpu                      = string
#     memory                   = string
#     aws_region               = string
#     requires_compatibilities = optional(list(string))

#   })
# }
# variable "wordpress_service" {
#   description = "WordPress ECS Service configuration"
#   type = object({
#     name                       = string
#     desired_count              = number
#     scheduling_strategy        = string
#     deployment_minimum_healthy = number
#     deployment_maximum_percent = number
#     assign_public_ip           = bool
#     deployment_controller_type = string
#   })
# }
# variable "mysql_service" {
#   description = "MySQL ECS Service configuration"
#   type = object({
#     name                       = string
#     desired_count              = number
#     scheduling_strategy        = string
#     deployment_minimum_healthy = number
#     deployment_maximum_percent = number
#     assign_public_ip           = bool
#     deployment_controller_type = string
#     load_balancer = object({
#       container_name = string
#       container_port = number
#     })
#   })
# }
variable "ecs_ec2_capacity" {
  description = "EC2 capacity configuration for ECS cluster (used only if launch_type = EC2)"
  type = object({
    instance_type    = string
    desired_capacity = number
    min_size         = number
    max_size         = number
  })
  default = null
}
