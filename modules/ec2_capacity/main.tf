resource "aws_iam_role" "ecs_instance_role" {
  count = var.launch_type == "EC2" ? 1 : 0
  name  = "${var.cluster_name}-ecs-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs" {
  count      = var.launch_type == "EC2" ? 1 : 0
  role       = aws_iam_role.ecs_instance_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

resource "aws_iam_instance_profile" "ecs" {
  count = var.launch_type == "EC2" ? 1 : 0
  name  = "${var.cluster_name}-ecs-instance-profile"
  role  = aws_iam_role.ecs_instance_role[0].name
}

resource "aws_launch_template" "ecs" {
  count         = var.launch_type == "EC2" ? 1 : 0
  name_prefix   = "${var.cluster_name}-ecs-"
  image_id      = var.ecs_ami_id
  instance_type = var.instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.ecs[0].name
  }

  user_data = base64encode(<<EOF
#!/bin/bash
echo ECS_CLUSTER=${var.cluster_name} >> /etc/ecs/ecs.config
EOF
  )

  network_interfaces {
    security_groups = var.security_groups
  }
}

resource "aws_autoscaling_group" "ecs" {
  count            = var.launch_type == "EC2" ? 1 : 0
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  vpc_zone_identifier = var.subnets

  launch_template {
    id      = aws_launch_template.ecs[0].id
    version = "$Latest"
  }
}
resource "aws_ecs_capacity_provider" "this" {
  count = var.launch_type == "EC2" ? 1 : 0

  name = "${var.cluster_name}-capacity-provider"

  auto_scaling_group_provider {
    auto_scaling_group_arn = aws_autoscaling_group.ecs[0].arn

    managed_scaling {
      status                    = var.managed_scaling_status
      target_capacity           = var.target_capacity
      minimum_scaling_step_size = var.minimum_scaling_step_size
      maximum_scaling_step_size = var.maximum_scaling_step_size
    }
    managed_termination_protection = var.managed_termination_protection
  }
}