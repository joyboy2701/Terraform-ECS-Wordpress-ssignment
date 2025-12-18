output "wordpress_service_name" {
  description = "WordPress ECS service name"
  value       = module.ecs_service_wordpress.service_name
}

output "wordpress_service_arn" {
  description = "WordPress ECS service ARN"
  value       = module.ecs_service_wordpress.service_arn
}
output "db_endpoint" {
  value = module.rds.endpoint
}