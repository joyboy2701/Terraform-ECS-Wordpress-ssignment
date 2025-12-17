output "wordpress_sg_id" {
  description = "WordPress security group ID"
  value       = aws_security_group.wordpress.id
}

output "database_sg_id" {
  description = "Database security group ID"
  value       = aws_security_group.database.id
}
output "alb_sg_id" {
  description = "Database security group ID"
  value       = aws_security_group.load_balancer.id
}
output "ecs_instance_sg_id" {
  value       = var.launch_type == "EC2" ? aws_security_group.ecs_instance[0].id : null
  description = "ECS EC2 instance security group ID (only for EC2 launch type)"
}
