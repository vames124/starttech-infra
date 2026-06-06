# 1. Application Load Balancer (Public Gateway)
resource "aws_lb" "backend_alb" {
  name               = "${var.environment}-backend-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  tags = {
    Name = "${var.environment}-backend-alb"
  }
}

# 2. Target Group (Where the ALB sends traffic)
resource "aws_lb_target_group" "backend_tg" {
  name        = "${var.environment}-backend-tg"
  port        = 8080 # The port your Golang application will listen on
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    path                = "/health" # The Go app must expose this endpoint
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

# 3. ALB Listener (Listens on port 80, forwards to Target Group)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.backend_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend_tg.arn
  }
}

# 4. EC2 Launch Template (The blueprint for your backend servers)
resource "aws_launch_template" "backend_lt" {
  name_prefix   = "${var.environment}-backend-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  iam_instance_profile {
    name = var.ec2_instance_profile_name
  }

  network_interfaces {
    associate_public_ip_address = false # Enforces private subnet placement
    security_groups             = [var.backend_sg_id]
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              echo "EC2 Instance Bootstrapping..."
              # In Phase 2, your CI/CD pipeline will pull and run the Go Docker container here
              EOF
  )

  lifecycle {
    create_before_destroy = true
  }
}

# 5. Auto Scaling Group (Manages the EC2 fleet)
resource "aws_autoscaling_group" "backend_asg" {
  name_prefix         = "${var.environment}-backend-asg-"
  desired_capacity    = 2
  max_size            = 4
  min_size            = 1
  target_group_arns   = [aws_lb_target_group.backend_tg.arn]
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.backend_lt.id
    version = "$Latest"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 300

  tag {
    key                 = "Name"
    value               = "${var.environment}-backend-instance"
    propagate_at_launch = true
  }
}