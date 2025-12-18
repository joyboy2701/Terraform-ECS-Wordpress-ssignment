variable "vpc_id" {}

variable "private_subnet_ids" {
  type = list(string)
}

variable "ecs_sg_id" {
  description = "Security group ID of ECS tasks"
}

variable "db_name" {
}

variable "db_username" {}

variable "db_password" {
}

variable "engine" {
}

variable "engine_version" {
}

variable "instance_class" {
}
variable "rds_sg_id" {
  description = "RDS Security Group ID"
}
variable "publicly_accessible" {
  type = bool
}
variable "skip_final_snapshot" {
  type = bool
}
variable "allocated_storage" {
  type = number
}
variable "db_subnet_group_name" {
  type = string
}
variable "db_instance_identifier" {
  type = string
}