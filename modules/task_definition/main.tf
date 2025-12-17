locals {
  is_fargate = var.launch_type == "FARGATE"
  # For EC2 tasks, set memoryReservation if provided, else use memory
  container_memory = local.is_fargate ? var.memory : (var.memoryReservation != null ? var.memoryReservation : var.memory)
}

resource "aws_ecs_task_definition" "task_defination" {
  family                   = var.name
  network_mode             = "awsvpc"
  requires_compatibilities = [var.launch_type]

  # ✅ Only required for Fargate
  cpu    = local.is_fargate ? var.cpu : tonumber(var.cpu) # optional for EC2
  memory = local.is_fargate ? var.memory : tonumber(local.container_memory)

  execution_role_arn = var.execution_role_arn

  container_definitions = jsonencode([
    {
      name      = var.name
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