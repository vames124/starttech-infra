output "alb_sg_id" {
  description = "Security Group ID for the Application Load Balancer"
  value       = aws_security_group.alb_sg.id
}

output "backend_sg_id" {
  description = "Security Group ID for the backend EC2 instances"
  value       = aws_security_group.backend_sg.id
}

output "redis_sg_id" {
  description = "Security Group ID for the Redis cluster"
  value       = aws_security_group.redis_sg.id
}

output "ec2_instance_profile_name" {
  description = "Name of the IAM instance profile for EC2"
  value       = aws_iam_instance_profile.ec2_profile.name
}