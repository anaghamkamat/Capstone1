resource "aws_ecs_cluster" "main" {
  name = "cap01-shopnest"
}
resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/cap01-shopnest"
  retention_in_days = 7
}
resource "aws_ecs_task_definition" "app" {
  family                   = "cap01-shopnest"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn
  container_definitions = jsonencode([{
    name      = "shopnest"
    image     = var.container_image
    essential = true
    portMappings = [{
      containerPort = var.app_port
      hostPort      = var.app_port
      protocol      = "tcp"
    }]
    environment = [
      { name = "PORT", value = tostring(var.app_port) },
      { name = "LOG_FORMAT", value = "json" },
      { name = "SIGNING_KEY_SOURCE", value = "s3://${aws_s3_bucket.secrets.bucket}/secrets/signing.key" }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.app.name
        awslogs-region        = var.aws_region
        awslogs-stream-prefix = "app"
      }
    }
  }])
}
resource "aws_ecs_service" "app" {
  name            = "cap01-shopnest-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"
  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "shopnest"
    container_port   = var.app_port
  }
  depends_on = [
    aws_lb_listener.http,
    aws_iam_role_policy_attachment.execution,
    aws_s3_bucket_server_side_encryption_configuration.secrets
  ]
}
