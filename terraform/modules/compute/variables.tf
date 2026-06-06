variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the ASG"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security Group ID for the ALB"
  type        = string
}

variable "backend_sg_id" {
  description = "Security Group ID for the backend EC2 instances"
  type        = string
}

variable "ec2_instance_profile_name" {
  description = "IAM instance profile for CloudWatch logging"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI ID (e.g., Ubuntu 22.04 LTS for eu-west-2)"
  type        = string
  default     = "ami-0e5f882be1900e43b" 
}