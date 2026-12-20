variable "aws_function_name" {
  type        = string
  description = "AWS Lambda Visitor Count Name"
  #   default     = "visitor-count"
}

variable "aws_database_name" {
  type        = string
  description = "AWS Databse Name"
  #   default     = "visitor-count"
}

variable "aws_database_arn" {
  type        = string
  description = "AWS DynamoDB Table ARN"
}
