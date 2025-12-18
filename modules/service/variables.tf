variable "name" {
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

variable "launch_type" {
  description = "Launch type for ECS service (FARGATE or EC2)"
  type        = string
  default     = "FARGATE"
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