variable "cluster_name" {
  description = "The name of the ECS cluster"
  type        = string
}
variable "launch_type" {
  type        = string

}
variable "task_definition_name" {
  type        = string
  description = "Task definition family name"
}

variable "container_image" {
  type        = string
  description = "Docker image"
}

variable "container_port" {
  type        = number
  default     = null
  description = "Container port (optional, null if not needed)"
}

variable "cpu" {
  type        = string
  description = "CPU units"
}

variable "memory" {
  type        = string
  description = "Memory"
}

variable "environment" {
  type    = map(string)
  default = {}
}

variable "execution_role_arn" {
  type = string
}

variable "network_mode" {
  type    = string
  default = "awsvpc"
}

variable "tcp_protocol" {
  type    = string
  default = "tcp"
}

variable "aws_region" {
  type = string
}

variable "healthcheck_command" {
  type    = list(string)
  default = []
}

variable "healthcheck_interval" {
  type    = number
  default = 30
}

variable "healthcheck_retries" {
  type    = number
  default = 5
}

variable "healthcheck_start_period" {
  type    = number
  default = 120
}

variable "healthcheck_timeout" {
  type    = number
  default = 10
}
variable "requires_compatibilities" {
  description = "The launch types required by the task definition (e.g., FARGATE, EC2)"
  type        = list(string)
}

variable "memoryReservation" {
  type        = string
  default     = null
  description = "Optional soft memory limit for EC2 tasks"
}
variable "service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "cluster_arn" {
  description = "ARN of the ECS cluster"
  type        = string
}

variable "task_definition" {
  description = "ARN or family:revision of the task definition to run in the service"
  type        = string
}

variable "desired_count" {
  description = "Number of tasks to run"
  type        = number
  default     = 1
}



variable "platform_version" {
  description = "Fargate platform version (LATEST or specific)"
  type        = string
  default     = "LATEST"
}

variable "scheduling_strategy" {
  description = "The scheduling strategy to use (REPLICA or DAEMON)"
  type        = string
  default     = "REPLICA"
}

variable "deployment_minimum_healthy_percent" {
  description = "Minimum healthy percentage during deployment"
  type        = number
  default     = 100
}

variable "deployment_maximum_percent" {
  description = "Maximum percentage during deployment"
  type        = number
  default     = 200
}

variable "subnets" {
  description = "Subnets to associate with the service ENIs"
  type        = list(string)
}

variable "security_groups" {
  description = "Security groups to assign to the ENIs"
  type        = list(string)
}

variable "assign_public_ip" {
  description = "Whether to auto-assign a public IP"
  type        = bool
  default     = false
}
variable "deployment_controller_type" {
  description = "Fargate platform version (LATEST or specific)"
  type        = string
  default     = "LATEST"
}
variable "load_balancer" {
  description = "Optional load balancer configuration for ECS service"
  type = object({
    target_group_arn = string
    container_name   = string
    container_port   = number
  })
  default = null
}