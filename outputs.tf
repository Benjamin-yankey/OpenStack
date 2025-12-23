
output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = module.lambda.lambda_function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = module.lambda.lambda_function_arn
}

output "api_gateway_url" {
  description = "URL to invoke the API"
  value       = module.api_gateway.api_invoke_url
}

output "api_gateway_stage" {
  description = "API Gateway deployment stage"
  value       = module.api_gateway.api_stage_name
}

output "test_command" {
  description = "Command to test your API"
  value       = "curl '${module.api_gateway.api_invoke_url}?name=YourName'"
}
