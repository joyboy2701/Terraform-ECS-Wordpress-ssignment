variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}
variable "http_port" {
  description = "VPC CIDR block"
  type        = number
}

variable "tcp_protocol" {
  description = "VPC CIDR block"
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR block"
  type        = string
}

variable "all_ports" {
  description = "VPC CIDR block"
  type        = string
}

variable "protocol_all" {
  description = "VPC CIDR block"
  type        = number
}

variable "mysql_port" {
  description = "VPC CIDR block"
  type        = number
}
variable "https_port" {
  description = "HTTPS PORT"
  type        = number
}
variable "launch_type" {
  type = string
}