variable "cluster_name" {
  description = "The name of the ECS cluster"
  type        = string
}
variable "launch_type" {
  description = "The launch type for the ECS cluster (e.g., FARGATE, EC2)"
  type        = string

}