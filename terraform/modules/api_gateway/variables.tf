variable "aws_api_gateway_name" {
  type        = string
  description = "AWS API Gateway Name"
}

variable "aws_cloudfront_distribution_domain_name" {
  type        = string
  description = "AWS Cloudfront Distribution Domain Name"
}

variable "aws_lambda_invoke_arn" {
  type        = string
  description = "AWS Lambda Invoke ARN"
}

variable "aws_lambda_function_name" {
  type        = string
  description = "AWS Lambda Function Name"
}

variable "aws_lambda_alias" {
  type        = string
  description = "AWS Lambda Function Alias"
}
