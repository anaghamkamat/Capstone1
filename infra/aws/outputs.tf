output "alb_dns_name" { value = aws_lb.app.dns_name }
output "ecr_repository_url" { value = aws_ecr_repository.app.repository_url }
output "ecs_cluster_name" { value = aws_ecs_cluster.main.name }
output "ecs_service_name" { value = aws_ecs_service.app.name }
output "secrets_bucket_name" { value = aws_s3_bucket.secrets.bucket }
output "kms_key_arn" { value = aws_kms_key.signing.arn }
