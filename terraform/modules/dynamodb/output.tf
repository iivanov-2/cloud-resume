output "aws_dynamodb_name" {
  value = aws_dynamodb_table.visit-count.name
}

output "aws_dynamodb_arn" {
  value = aws_dynamodb_table.visit-count.arn
}
