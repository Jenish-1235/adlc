output "cluster" {
  description = "The cluster the preview runs in."
  value       = local.cluster
}

output "service" {
  description = "The preview's ECS service: its running task has the public address."
  value       = aws_ecs_service.preview.name
}

output "security_group_id" {
  description = "The security group that lets only the devbox reach the preview."
  value       = aws_security_group.preview.id
}
