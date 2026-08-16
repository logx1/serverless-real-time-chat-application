# Serverless Chat Application

This is a serverless real-time chat application built using AWS components. The infrastructure is defined using HashiCorp Terraform.

## Architecture

```text
       +-------------------------------------------------+
       |         API Gateway (WebSockets API)            |
       |  Routes: $connect, $disconnect, setName, etc.   |
       +-----------------------+-------------------------+
                               |
                               | (API Proxy Integration)
                               v
                     +-------------------+
                     |    ChatHandler    |
                     |     (Lambda)      |
                     +---------+---------+
                               |
             +-----------------+-----------------+
             |                                   |
             v                                   v
   +-------------------+               +-------------------+
   | ActiveConnections |               |   ChatLogQueue    |
   |    (DynamoDB)     |               |      (SQS)        |
   +-------------------+               +---------+---------+
                                                 |
                                                 v
                                       +-------------------+
                                       |   ChatArchiver    |
                                       |     (Lambda)      |
                                       +---------+---------+
                                                 |
                                                 v
                                       +-------------------+
                                       |    ChatHistory    |
                                       |    (DynamoDB)     |
                                       +-------------------+
```


The project leverages a serverless architecture to ensure high availability, scalability, and ease of deployment.

- **API Gateway (WebSockets):** Handles real-time, persistent bidirectional communication with clients.
- **AWS Lambda:**
  - **ChatHandler:** Handles connect, disconnect, and custom messages (`setName`, `sendMessage`) events from the WebSocket API. It broadcasts messages to active users and offloads messages to an SQS queue.
  - **ChatArchiver:** Consumes messages from the SQS queue and saves them to DynamoDB for persistent chat history.
- **Amazon DynamoDB:**
  - **ActiveConnections:** Stores the active connections and usernames.
  - **ChatHistory:** Stores the full history of chat messages.
- **Amazon SQS (Simple Queue Service):** Decouples message ingestion from storage. `ChatLogQueue` queues messages produced by `ChatHandler` for processing by `ChatArchiver`.
- **AWS IAM:** Defines the required roles and policies for Lambda functions to interact securely with API Gateway, SQS, and DynamoDB.

## Resources Created

When applying the Terraform configuration, the following resources will be provisioned:

- `aws_dynamodb_table.Active_Connections` (ActiveConnections)
- `aws_dynamodb_table.Chat_History` (ChatHistory)
- `aws_sqs_queue.chat_log_queue` (ChatLogQueue)
- `aws_iam_role.chat_lambda_role` (and associated policy attachments)
- `aws_lambda_function.chat_handler`
- `aws_lambda_function.chat_archiver`
- `aws_lambda_event_source_mapping.sqs_trigger`
- `aws_apigatewayv2_api.websocket_api` (RealTimeChatAPI)
- `aws_apigatewayv2_integration.lambda_integration`
- `aws_apigatewayv2_route` (routes for `$connect`, `$disconnect`, `setName`, `sendMessage`)
- `aws_apigatewayv2_stage.production`
- `aws_api_gateway_usage_plan.chat_plan`
- `aws_api_gateway_api_key.chat_user_key`
- `aws_api_gateway_usage_plan_key.main`

## Setup and Deployment

You will need [Terraform](https://developer.hashicorp.com/terraform/install) to deploy the infrastructure and AWS CLI configured with sufficient permissions.

1.  **Initialize Terraform:**
    Downloads provider plugins and prepares the directory.
    ```bash
    terraform init
    ```

2.  **Plan the Deployment:**
    Preview the resources that will be created.
    ```bash
    terraform plan
    ```

3.  **Apply the Deployment:**
    Provision the resources on AWS. You will be prompted to confirm.
    ```bash
    terraform apply
    ```

## Outputs

After a successful deployment, Terraform will output useful variables:

-   `websocket_url`: The WebSocket URL needed to connect chat clients.
-   `api_key_value`: The API key string required for the connection (marked as sensitive; use `terraform output -raw api_key_value` to view).
-   `chat_log_queue_url`: The URL of the created SQS queue.
