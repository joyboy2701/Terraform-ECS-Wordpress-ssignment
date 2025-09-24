resource "aws_ecs_service" "service" {
  name                = var.name
  cluster             = var.cluster_arn
  task_definition     = var.task_definition
  desired_count       = var.desired_count
  launch_type         = var.launch_type
  platform_version    = var.platform_version
  scheduling_strategy = var.scheduling_strategy

  deployment_controller {
    type = var.deployment_controller_type
  }

  deployment_minimum_healthy_percent = var.deployment_minimum_healthy_percent
  deployment_maximum_percent         = var.deployment_maximum_percent

  network_configuration {
    subnets          = var.subnets
    security_groups  = var.security_groups
    assign_public_ip = var.assign_public_ip
  }
  lifecycle {
    ignore_changes = [task_definition] # allows updating TD without forcing redeploy
  }
}
