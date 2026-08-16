# This automatically zips your chatarchiver.py file
data "archive_file" "chat_archiver_zip" {
  type        = "zip"
  source_file = "chatarchiver.py"
  output_path = "chatarchiver.zip"
}

# Step 1: Create the ChatArchiver Function
resource "aws_lambda_function" "chat_archiver" {
  function_name = "ChatArchiver"
  runtime       = "python3.12"
  handler       = "chatarchiver.lambda_handler"
  
  # Connects to the exact same IAM role used for the other function
  role          = aws_iam_role.chat_lambda_role.arn

  # Uses the zip file created above
  filename         = data.archive_file.chat_archiver_zip.output_path
  source_code_hash = data.archive_file.chat_archiver_zip.output_base64sha256
}

# Add Trigger: Connects the ChatLogQueue to this Lambda Function
resource "aws_lambda_event_source_mapping" "sqs_trigger" {
  event_source_arn = aws_sqs_queue.chat_log_queue.arn
  function_name    = aws_lambda_function.chat_archiver.arn
}