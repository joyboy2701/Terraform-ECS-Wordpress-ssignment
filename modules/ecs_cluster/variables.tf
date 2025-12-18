variable "cluster_name" {
  description = "The name of the ECS cluster"
  type        = string
}
variable "launch_type" {
  type = string

}
variable "execution_role" {
  type = string
}