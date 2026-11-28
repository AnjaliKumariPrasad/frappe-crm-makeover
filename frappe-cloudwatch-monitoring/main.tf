
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = var.ec2_role_name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_sns_topic" "alerts" {
  name = "frappe-monitoring-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "Frappe-High-CPU"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = var.instance_id
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "memory" {
  alarm_name          = "Frappe-High-Memory"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "mem_used_percent"
  namespace           = "CWAgent"
  period              = 60
  statistic           = "Average"
  threshold           = 85
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = var.instance_id
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "docker" {
  alarm_name          = "Frappe-Docker-Stopped"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Running"
  namespace           = "FrappeCRM/Docker"
  period              = 60
  statistic           = "Minimum"
  threshold           = 1
  treat_missing_data  = "breaching"

  dimensions = {
    InstanceId    = var.instance_id
    ContainerName = var.container_name
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "health" {
  alarm_name          = "Frappe-EC2-Status-Failed"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = var.instance_id
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_dashboard" "frappe" {
  dashboard_name = "Frappe-CRM-Monitoring"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "EC2 CPU Usage"
          region = var.aws_region
          period = 300
          stat   = "Average"

          metrics = [
            ["AWS/EC2", "CPUUtilization",
             "InstanceId", var.instance_id]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "EC2 Memory Usage"
          region = var.aws_region
          period = 60
          stat   = "Average"

          metrics = [
            ["CWAgent", "mem_used_percent",
             "InstanceId", var.instance_id]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Docker Container Status"
          region = var.aws_region
          period = 60
          stat   = "Minimum"

          metrics = [
            ["FrappeCRM/Docker", "Running",
             "InstanceId", var.instance_id,
             "ContainerName", var.container_name]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "EC2 Health Status"
          region = var.aws_region
          period = 60
          stat   = "Maximum"

          metrics = [
            ["AWS/EC2", "StatusCheckFailed",
             "InstanceId", var.instance_id]
          ]
        }
      }
    ]
  })
}

output "dashboard_url" {
  value = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards/dashboard/Frappe-CRM-Monitoring"
}

output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
