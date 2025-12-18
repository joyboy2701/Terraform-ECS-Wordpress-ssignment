output "wordpress_sg_id" {
  value = aws_security_group.wordpress.id
}

output "load_balancer_sg_id" {
  value = aws_security_group.load_balancer.id
}

output "rds_sg_id" {
  value = aws_security_group.rds.id
}

output "ecs_instance_sg_id" {
  value = var.launch_type == "EC2" ? aws_security_group.ecs_instance[0].id : ""
}