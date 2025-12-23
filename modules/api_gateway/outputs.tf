output "api_id" {
  description = "ID of the API Gateway"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_invoke_url" {
  description = "URL to invoke the API"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "api_stage_name" {
  description = "Stage name of the API deployment"
  value       = aws_api_gateway_stage.main.stage_name
}

output "api_execution_arn" {
  description = "Execution ARN of the API Gateway"
  value       = aws_api_gateway_rest_api.main.execution_arn
}
