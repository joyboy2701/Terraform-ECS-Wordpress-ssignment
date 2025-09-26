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