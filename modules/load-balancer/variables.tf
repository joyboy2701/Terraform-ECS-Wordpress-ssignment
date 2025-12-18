variable "name" {
  type        = string
  description = "Name prefix for ALB and related resources"
}
variable "vpc_id" {
  type        = string
  description = "VPC ID where ALB will be deployed"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Subnets to attach the ALB to"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security groups for the ALB"
}

variable "target_port" {
  type        = number
  description = "Port where ALB will forward traffic (ECS container port)"
}

variable "protocol" {
  type        = string
  description = "ALB listener protocol"
  default     = "TCP" # For MySQL internal traffic. Use HTTP/HTTPS for web services
}
variable "load_balancer_type" {
  type        = string
  description = "load balancer type"
  default     = "network" # For MySQL internal traffic. Use HTTP/HTTPS for web services
}
variable "target_type" {
  type        = string
  description = "target  type"
  default     = "ip" # For MySQL internal traffic. Use HTTP/HTTPS for web services
}

variable "internal" {
  type        = bool
  description = "Whether the ALB is internal"
  default     = true
}
variable "enable_deletion_protection" {
  type    = bool
  default = false
}
variable "idle_timeout" {
  type        = number
  description = "Timeout for Load Balancer"
  default     = 400
}
variable "healthcheck_healthy_threshold" {
  type = number
}
variable "healthcheck_unhealthy_threshold" {
  type = number
}
variable "healthcheck_healthy_timeout" {
  type = number
}
variable "healthcheck_interval" {
  type = number
}
variable "action_type" {
  type = string
}
variable "healthCheck_path" {
  type = string
}
variable "matcher" {
  type = string
}