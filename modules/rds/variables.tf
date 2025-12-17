variable "vpc_id" {}

variable "private_subnet_ids" {
  type = list(string)
}

variable "ecs_sg_id" {
  description = "Security group ID of ECS tasks"
}

variable "db_name" {
  default = "appdb"
}

variable "db_username" {}

variable "db_password" {
  sensitive = true
}

variable "engine" {
  default = "mysql"
}

variable "engine_version" {
  default = "8.0"
}

variable "instance_class" {
  default = "db.t3.micro"
}
