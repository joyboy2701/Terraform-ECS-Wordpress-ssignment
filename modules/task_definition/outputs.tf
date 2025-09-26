output "task_definition_arn" {
  description = "ARN of the created task definition"
  value       = aws_ecs_task_definition.task_defination.arn
}

output "task_definition_family" {
  description = "Task definition family"
  value       = aws_ecs_task_definition.task_defination.family
}
