# One preview: a container on ECS Fargate in the devbox's agents' VPC, with a
# public address that only the devbox may reach. No load balancer: the
# devbox's Caddy proxies the preview on the tailnet, so a preview costs
# nothing once it is removed. The cluster, image repository, log group and the
# role the task pulls and logs with are the devbox's, made once with it.

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_partition" "current" {}

# The agents' VPC: the one VPC tagged caves:devbox in this account and region.
data "aws_vpc" "agents" {
  filter {
    name   = "tag-key"
    values = ["caves:devbox"]
  }
}

data "aws_subnets" "agents" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.agents.id]
  }
}

locals {
  account = data.aws_caller_identity.current.account_id
  region  = data.aws_region.current.region
  label   = "${var.prefix}-preview-${var.name}"
  cluster = "arn:${data.aws_partition.current.partition}:ecs:${local.region}:${local.account}:cluster/${var.prefix}-previews"
  # Under /agent-sandbox/, the one path the agents' sandbox role may pass.
  task_role = "arn:${data.aws_partition.current.partition}:iam::${local.account}:role/agent-sandbox/${var.prefix}-preview-task"
  tags = merge(var.tags, {
    "caves:devbox"  = data.aws_vpc.agents.tags["caves:devbox"]
    "caves:preview" = var.name
  })
}

resource "aws_security_group" "preview" {
  name        = local.label
  description = "Preview ${var.name}: its port, from the devbox only"
  vpc_id      = data.aws_vpc.agents.id
  tags        = merge(local.tags, { Name = local.label })

  ingress {
    description = "The devbox, which proxies the preview"
    from_port   = var.port
    to_port     = var.port
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  # Pulling the image, and whatever the app calls out to.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_ecs_task_definition" "preview" {
  family                   = local.label
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = local.task_role
  tags                     = local.tags
  # Whoever applies a preview may create and change, never delete (ADLC's
  # write-no-delete): an older revision is left registered, never
  # deregistered. Revisions cost nothing.
  skip_destroy = true

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([{
    name         = "app"
    image        = var.image
    essential    = true
    portMappings = [{ containerPort = var.port, protocol = "tcp" }]
    environment  = [for key in sort(keys(var.environment)) : { name = key, value = var.environment[key] }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = "/${var.prefix}/previews"
        awslogs-region        = local.region
        awslogs-stream-prefix = var.name
      }
    }
  }])
}

resource "aws_ecs_service" "preview" {
  name            = "preview-${var.name}"
  cluster         = local.cluster
  task_definition = aws_ecs_task_definition.preview.arn
  desired_count   = 1
  launch_type     = "FARGATE"
  # One task at most, ever: a new deploy stops the old task first.
  deployment_minimum_healthy_percent = 0
  deployment_maximum_percent         = 100
  enable_ecs_managed_tags            = true
  propagate_tags                     = "SERVICE"
  tags                               = local.tags

  network_configuration {
    subnets          = data.aws_subnets.agents.ids
    security_groups  = [aws_security_group.preview.id]
    assign_public_ip = true
  }
}
