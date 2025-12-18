output "cluster_id" {
  description = "The ECS cluster ID"
  value       = aws_ecs_cluster.cluster.id
}

output "cluster_name" {
  description = "The ECS cluster name"
  value       = aws_ecs_cluster.cluster.name
}

output "cluster_arn" {
  description = "The ECS cluster ARN"
  value       = aws_ecs_cluster.cluster.arn
}
output "ecs_task_execution_role" {
  value = aws_iam_role.ecs_task_execution_role.arn
}
# output "task_definition_arn" {
#   description = "ARN of the created task definition"
#   value       = aws_ecs_task_definition.task_defination.arn
# }


# output "task_definition_family" {
#   description = "Task definition family"
#   value       = aws_ecs_task_definition.task_defination.family
# }
# output "service_name" {
#   description = "The name of the ECS service"
#   value       = aws_ecs_service.service.name
# }

# output "service_arn" {
#   description = "The ARN of the ECS service"
#   value       = aws_ecs_service.service.arn
# }