variable "email_endpoint" {
  description = "email to alert"
}

provider "aws" {
	region  = "us-east-1"
	profile = "asmigar"
	default_tags {
		tags = {
			Organisation = "Asmigar"
		}
	}
}

resource "aws_sns_topic" "billing_alert" {
  name = "billing-alert"
  tags = {
    Purpose     = "BillingAlerts"
  }
}

resource "aws_sns_topic_subscription" "email_alerts" {
  topic_arn = aws_sns_topic.billing_alert.arn
  protocol  = "email"
  endpoint  = var.email_endpoint
}

resource "aws_cloudwatch_metric_alarm" "estimated_charges" {
  alarm_name          = "estimated-charges"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = "86400"
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "Alarm when AWS service-specific charges exceed 0USD"
  alarm_actions       = [aws_sns_topic.billing_alert.arn]
  treat_missing_data  = "notBreaching"
  dimensions = {
    Currency    = "USD"
  }
}
