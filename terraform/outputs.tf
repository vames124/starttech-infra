output "frontend_url" {
  value = module.storage.cloudfront_domain_name
}

output "backend_api_url" {
  value = module.compute.alb_dns_name
}

output "s3_bucket_name" {
  value = module.storage.s3_bucket_name
}

output "cloudfront_distribution_id" {
  value = module.storage.cloudfront_distribution_id
}

output "backend_log_group_name" {
  value = module.monitoring.backend_log_group_name
}