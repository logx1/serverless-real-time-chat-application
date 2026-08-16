resource "aws_dynamodb_table" "Active_Connections" {
  name         = "ActiveConnections"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "connectionId"

  attribute {
    name = "connectionId"
    type = "S"
  }
}



resource "aws_dynamodb_table" "Chat_History" {
  name         = "ChatHistory"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "messageId"

  attribute {
    name = "messageId"
    type = "S"
  }
}