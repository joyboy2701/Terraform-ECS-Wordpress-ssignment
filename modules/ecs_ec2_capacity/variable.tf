variable "cluster_name" {
  type = string
}

variable "subnets" {
  type = list(string)
}

variable "security_groups" {
  type = list(string)
}

variable "instance_type" {
  type    = string
  default = "t3.medium"
}
variable "desired_capacity" {
  type = number
}
variable "min_size" {
  type = number
}
variable "max_size" {
  type = number
}
variable "launch_type" {
  type = string
}
variable "ecs_ami_id" {
  type = string
}
variable "managed_termination_protection" {
  type = string
}
variable "maximum_scaling_step_size" {
  type = number
}
variable "target_capacity" {
  type = number
}
variable "minimum_scaling_step_size" {
  type = number
}
variable "managed_scaling_status" {
  type = string
}