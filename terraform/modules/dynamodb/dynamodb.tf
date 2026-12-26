resource "aws_dynamodb_table" "visit-count" {
  name           = var.aws_databse_name
  billing_mode   = "PROVISIONED"
  read_capacity  = 1
  write_capacity = 1
  hash_key       = "id"

  attribute {
    name = "id"
    type = "N"
  }
}
