locals {
  is_fargate = var.launch_type == "FARGATE"
  container_memory = local.is_fargate ? var.memory : (var.memoryReservation != null ? var.memoryReservation : var.memory)
}
resource "aws_ecs_cluster" "cluster" {
  name = var.cluster_name
}

resource "aws_ecs_task_definition" "task_defination" {
  family                   = var.task_definition_name
  network_mode             = "awsvpc"
  requires_compatibilities = [var.launch_type]

  # ✅ Only required for Fargate
  cpu    = local.is_fargate ? var.cpu : tonumber(var.cpu) # optional for EC2
  memory = local.is_fargate ? var.memory : tonumber(local.container_memory)

  execution_role_arn = var.execution_role_arn

  container_definitions = jsonencode([
    {
      name      = var.task_definition_name
      image     = var.container_image
      essential = true

      portMappings = var.container_port != null ? [
        {
          containerPort = var.container_port
          protocol      = var.tcp_protocol
        }
      ] : []

      environment = [
        for k, v in var.environment : {
          name  = k
          value = v
        }
      ]

      healthCheck = length(var.healthcheck_command) > 0 ? {
        command     = var.healthcheck_command
        interval    = var.healthcheck_interval
        retries     = var.healthcheck_retries
        startPeriod = var.healthcheck_start_period
        timeout     = var.healthcheck_timeout
      } : null
      memory            = local.is_fargate ? null : tonumber(local.container_memory)
      memoryReservation = local.is_fargate ? null : (var.memoryReservation != null ? tonumber(var.memoryReservation) : null)
      cpu               = local.is_fargate ? null : tonumber(var.cpu)
    }
  ])
}

resource "aws_ecs_service" "service" {
  name            = var.service_name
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