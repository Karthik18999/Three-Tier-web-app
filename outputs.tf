# outputs.tf
output "s3_frontend_url" {
  value = "http://${aws_s3_bucket_website_configuration.frontend.website_endpoint}"
}

output "alb_backend_dns" {
  value = "http://${aws_lb.app.dns_name}"
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

