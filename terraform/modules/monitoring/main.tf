# 1. CloudWatch Log Group for the Backend Application
resource "aws_cloudwatch_log_group" "backend_logs" {
  name              = "/var/log/${var.environment}-backend-app"
  retention_in_days = 14 # Keep logs for two weeks to manage costs

  tags = {
    Name        = "${var.environment}-backend-logs"
    Environment = var.environment
  }
}

# 2. CloudWatch Metric Alarm (High CPU Utilization)
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.environment}-backend-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = "80" # Triggers if CPU is over 80% for 4 minutes
  alarm_description   = "Monitors EC2 CPU utilization for the backend Auto Scaling Group"

  dimensions = {
    AutoScalingGroupName = var.asg_name
  }
}