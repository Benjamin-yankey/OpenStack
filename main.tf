terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "ServerlessTerraform"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Create IAM role for Lambda
module "iam" {
  source = "./modules/iam"

  function_name = var.lambda_function_name
  environment   = var.environment
}

# Create Lambda function
module "lambda" {
  source = "./modules/lambda"

  function_name = var.lambda_function_name
  role_arn      = module.iam.lambda_role_arn
  environment   = var.environment

  depends_on = [module.iam]
}

# Create API Gateway
module "api_gateway" {
  source               = "./modules/api_gateway"
  api_name             = "${var.lambda_function_name}-api"
  lambda_function_arn  = module.lambda.lambda_function_arn
  lambda_function_name = module.lambda.lambda_function_name
  environment          = var.environment
  aws_region           = var.aws_region

  depends_on = [module.lambda]
}
