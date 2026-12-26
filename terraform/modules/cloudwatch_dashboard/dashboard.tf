resource "aws_cloudwatch_dashboard" "main-dashboard" {
  dashboard_name = var.aws_dashboard_name
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 12

        properties = {
          metrics = [
            [
              "AWS/CloudFront",
              "Requests",
              "Region",
              "Global",
              "DistributionId",
              var.aws_cloudfront_distribution_id
            ],
            [
              ".",
              "TotalErrorRate",
              ".",
              ".",
              ".",
              "."
            ],
            [
              ".",
              "4xxErrorRate",
              ".",
              ".",
              ".",
              "."
            ],
            [
              ".",
              "5xxErrorRate",
              ".",
              ".",
              ".",
              "."
            ]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_overwrite_default_region
          title  = "CloudFront metrics"
        }
      },
      {
        type   = "metric",
        x      = 12
        y      = 0
        width  = 12
        height = 12

        properties = {
          metrics = [
            [
              "AWS/ApiGateway",
              "Latency",
              "Stage",
              "$default",
              "ApiId",
              var.aws_api_gateway_id
            ],
            [
              ".",
              "5xx",
              ".",
              ".",
              ".",
              "."
            ],
            [
              ".",
              "4xx",
              ".",
              ".",
              ".",
              "."
            ],
            [
              ".",
              "Count",
              ".",
              ".",
              ".",
              "."
            ]
          ]
          region = var.aws_default_region
          title  = "API Gateway Metrics"
        }
      },
      {
        type   = "metric",
        x      = 0
        y      = 12
        width  = 12
        height = 12

        properties = {
          metrics = [
            [
              "AWS/Lambda",
              "Throttles",
              "FunctionName",
              var.aws_lambda_function_name,
              "Resource",
              var.aws_lambda_function_name
            ],
            [
              ".",
              "Duration",
              ".",
              ".",
              ".",
              "."
            ],
            [
              ".",
              "Invocations",
              ".",
              ".",
              ".",
              "."
            ],
            [
              ".",
              "Errors",
              ".",
              ".",
              ".",
              "."
            ]
          ]
          region = var.aws_default_region
          title  = "Lambda Metrics"
        }
      },
      {
        type   = "metric",
        x      = 12
        y      = 12
        width  = 12
        height = 12

        properties = {
          metrics = [
            [
              "AWS/DynamoDB",
              "ConsumedWriteCapacityUnits",
              "TableName",
              var.aws_databse_name
            ],
            [
              ".",
              "ConsumedReadCapacityUnits",
              ".",
              "."
            ],
            [
              ".",
              "ProvisionedReadCapacityUnits",
              ".",
              "."
            ],
            [
              ".",
              "ProvisionedWriteCapacityUnits",
              ".",
              "."
            ]
          ]
          region = var.aws_default_region
          title  = "DynamoDB Metrics"
        }
      }

    ]
  })
}

resource "aws_sns_topic" "cloud_resume_alerts" {
  name = "cloud-resume-alerts"

}

resource "aws_sns_topic_subscription" "cloud_resume_email" {
  topic_arn = aws_sns_topic.cloud_resume_alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "cloud-resume-lambda-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 1

  dimensions = {
    FunctionName = var.aws_lambda_function_name
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [
    aws_sns_topic.cloud_resume_alerts.arn
  ]
}

resource "aws_cloudwatch_metric_alarm" "api_gateway_5xx" {
  alarm_name          = "cloud-resume-api-gateway-5xx"
  alarm_description   = "Alert when API Gateway returns HTTP 5xx errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "5xx"
  namespace           = "AWS/ApiGateway"
  period              = 300
  statistic           = "Sum"
  threshold           = 1

  dimensions = {
    ApiId = var.aws_api_gateway_id
    Stage = "$default"
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [
    aws_sns_topic.cloud_resume_alerts.arn
  ]
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "cloud-resume-lambda-throttles"
  alarm_description   = "Alert when Lambda execution is throttled"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 1

  dimensions = {
    FunctionName = var.aws_lambda_function_name
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [
    aws_sns_topic.cloud_resume_alerts.arn
  ]
}
