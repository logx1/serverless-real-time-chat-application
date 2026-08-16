resource "aws_sqs_queue" "chat_log_queue" {
  name = "ChatLogQueue"
}

output "chat_log_queue_url" {
  description = "The URL of the ChatLogQueue"
  value       = aws_sqs_queue.chat_log_queue.url
}