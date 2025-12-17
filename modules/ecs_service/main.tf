locals {
  is_fargate = var.launch_type == "FARGATE"
}

resource "aws_ecs_service" "service" {
  name            = var.name
  cluster         = var.cluster_arn
  task_definition = var.task_definition
  desired_count   = var.desired_count
  launch_type     = var.launch_type

  # ✅ Only for Fargate
  platform_version = local.is_fargate ? var.platform_version : null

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

  dynamic "load_balancer" {
    for_each = var.load_balancer == null ? [] : [var.load_balancer]
    content {
      target_group_arn = load_balancer.value.target_group_arn
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
    }
  }

  lifecycle {
    ignore_changes = [task_definition]
  }
}