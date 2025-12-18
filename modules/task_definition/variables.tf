variable "name" {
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

# variable "healthcheck_command" {
#   type    = list(string)
#   default = []
# }

# variable "healthcheck_interval" {
#   type    = number
#   default = 30
# }

# variable "healthcheck_retries" {
#   type    = number
#   default = 5
# }

# variable "healthcheck_start_period" {
#   type    = number
#   default = 120
# }

# variable "healthcheck_timeout" {
#   type    = number
#   default = 10
# }
variable "requires_compatibilities" {
  description = "The launch types required by the task definition (e.g., FARGATE, EC2)"
  type        = list(string)
}
variable "launch_type" {
  type = string
}
variable "memoryReservation" {
  type        = string
  default     = null
  description = "Optional soft memory limit for EC2 tasks"
}