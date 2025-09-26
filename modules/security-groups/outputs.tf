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