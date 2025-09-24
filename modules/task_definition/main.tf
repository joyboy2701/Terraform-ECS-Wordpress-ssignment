resource "aws_ecs_task_definition" "task_defination" {
  family                   = var.name
  requires_compatibilities = var.requires_compatibilities
  network_mode             = var.network_mode
  cpu                      = var.cpu
  memory                   = var.memory

  execution_role_arn = var.execution_role_arn

  container_definitions = jsonencode([
    {
      name      = var.name
      image     = var.container_image
      essential = true
      cpu       = 0

      portMappings = var.container_port != null ? [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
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
    }
  ])
}
