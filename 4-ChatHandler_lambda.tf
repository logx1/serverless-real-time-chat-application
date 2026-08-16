# This automatically zips your chathandler.py file
data "archive_file" "chat_handler_zip" {
  type        = "zip"
  source_file = "chathandler.py"
  output_path = "chathandler.zip"
}

# Step 1: Create Function A (The Brain)
resource "aws_lambda_function" "chat_handler" {
  function_name = "ChatHandler"
  runtime       = "python3.12"
  handler       = "chathandler.lambda_handler"
  
  # Connects to the IAM role we created in the previous step
  role          = aws_iam_role.chat_lambda_role.arn

  # Uses the zip file created above
  filename         = data.archive_file.chat_handler_zip.output_path
  source_code_hash = data.archive_file.chat_handler_zip.output_base64sha256

  # Configure Environment Variables
  environment {
    variables = {
      ACTIVE_TABLE  = "ActiveConnections"
      # Automatically grabs the URL from the SQS queue we made earlier!
      SQS_QUEUE_URL = aws_sqs_queue.chat_log_queue.url
    }
  }
}