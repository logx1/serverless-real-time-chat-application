# Step 1: Create the API
resource "aws_apigatewayv2_api" "websocket_api" {
  name                       = "RealTimeChatAPI"
  protocol_type              = "WEBSOCKET"
  route_selection_expression = "$request.body.action"
}

# Step 3: Attach Integration (Connects the API to Function A / ChatHandler)
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.websocket_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.chat_handler.invoke_arn
}

# Step 2 & 5: Create Routes & Secure the $connect Route
resource "aws_apigatewayv2_route" "connect_route" {
  api_id           = aws_apigatewayv2_api.websocket_api.id
  route_key        = "$connect"
  target           = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
  api_key_required = true # Step 5: Secure the connection
}

# Create the remaining 3 routes efficiently
resource "aws_apigatewayv2_route" "other_routes" {
  for_each = toset(["$disconnect", "setName", "sendMessage"])

  api_id    = aws_apigatewayv2_api.websocket_api.id
  route_key = each.value
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# Step 4: Add Stages & Deploy
resource "aws_apigatewayv2_stage" "production" {
  api_id      = aws_apigatewayv2_api.websocket_api.id
  name        = "production"
  auto_deploy = true # Automatically handles the "Deploy API" step
}

# Step 6: Usage Plans & API Keys
resource "aws_api_gateway_usage_plan" "chat_plan" {
  name = "ChatPlan"

  api_stages {
    api_id = aws_apigatewayv2_api.websocket_api.id
    stage  = aws_apigatewayv2_stage.production.name
  }

  throttle_settings {
    rate_limit  = 50
    burst_limit = 100
  }

  quota_settings {
    limit  = 5000
    period = "DAY"
  }
}

resource "aws_api_gateway_api_key" "chat_user_key" {
  name = "ChatUserKey"
}

# Links the API Key to the Usage Plan
resource "aws_api_gateway_usage_plan_key" "main" {
  key_id        = aws_api_gateway_api_key.chat_user_key.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.chat_plan.id
}

# --- BEHIND THE SCENES FIX --- 
# The AWS Console automatically does this, but Terraform needs it explicitly.
# This allows API Gateway to "press the play button" on your Lambda function.
resource "aws_lambda_permission" "apigw_invoke" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.chat_handler.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.websocket_api.execution_arn}/*/*"
}

# --- ACTION REQUIRED OUTPUTS ---
# These will print perfectly to your terminal when you run `terraform apply`

output "websocket_url" {
  description = "The WebSocket URL needed to connect clients"
  value       = aws_apigatewayv2_stage.production.invoke_url
}

output "api_key_value" {
  description = "The ChatUserKey string (Keep this secret!)"
  value       = aws_api_gateway_api_key.chat_user_key.value
  sensitive   = true # You will need to run `terraform output -raw api_key_value` to see it!
}