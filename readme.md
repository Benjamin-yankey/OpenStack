# Serverless Application Deployment with Terraform on AWS

A complete Infrastructure as Code (IaC) project that deploys a serverless application on AWS using Terraform modules. This project demonstrates professional DevOps practices including modular architecture, version control, and automated deployment.

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Installation](#installation)
- [Configuration](#configuration)
- [Deployment](#deployment)
- [Testing](#testing)
- [API Gateway Deep Dive](#api-gateway-deep-dive)
- [Modules Documentation](#modules-documentation)
- [Version Control](#version-control)
- [Cost Estimates](#cost-estimates)
- [Troubleshooting](#troubleshooting)
- [Clean Up](#clean-up)
- [Advanced Usage](#advanced-usage)

---

## Overview

This project deploys a complete serverless application stack on AWS:

- **AWS Lambda**: Serverless compute running Python code
- **API Gateway**: RESTful API endpoint to trigger Lambda
- **IAM Roles**: Security and permissions management
- **CloudWatch Logs**: Monitoring and debugging

All infrastructure is defined as code using Terraform with reusable modules.

### Key Features

✅ Modular, reusable Terraform code  
✅ Automated deployment and updates  
✅ Version controlled infrastructure  
✅ Production-ready security practices  
✅ Easy to customize and extend  
✅ Cost-effective (stays within AWS free tier)

---

## Architecture

```
User/Client
    ↓
    ↓ HTTPS Request
    ↓
API Gateway (REST API)
    ↓
    ↓ Trigger
    ↓
AWS Lambda Function
    ↓
    ↓ Logs
    ↓
CloudWatch Logs
```

**Flow:**

1. User makes HTTP request to API Gateway URL
2. API Gateway validates request and triggers Lambda
3. Lambda executes Python code
4. Lambda returns response to API Gateway
5. API Gateway returns response to user
6. All execution logs go to CloudWatch

---

## Prerequisites

### Required Tools

1. **Terraform** (v1.0+)

   ```bash
   # macOS
   brew install terraform

   # Ubuntu/Debian
   wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
   echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
   sudo apt update && sudo apt install terraform

   # Windows (Chocolatey)
   choco install terraform
   ```

2. **AWS CLI** (v2)

   ```bash
   # macOS
   brew install awscli

   # Ubuntu/Debian
   sudo apt install awscli

   # Windows
   # Download from: https://aws.amazon.com/cli/
   ```

3. **Git** (for version control)

### AWS Account Setup

1. **Create AWS Account**: https://aws.amazon.com/free/
2. **Create IAM User**:

   - Go to AWS Console → IAM → Users → Add User
   - Username: `terraform-user`
   - Access type: Programmatic access
   - Permissions: `AdministratorAccess` (for learning)
   - Save Access Key ID and Secret Access Key

3. **Configure AWS CLI**:

   ```bash
   aws configure
   ```

   Enter:

   - AWS Access Key ID: `[Your Access Key]`
   - AWS Secret Access Key: `[Your Secret Key]`
   - Default region: `us-east-1`
   - Default output format: `json`

4. **Verify Configuration**:
   ```bash
   aws sts get-caller-identity
   ```

---

## Project Structure

```
serverless-terraform-project/
├── README.md                    # This file
├── .gitignore                   # Git ignore patterns
├── main.tf                      # Root module - orchestrates everything
├── variables.tf                 # Input variable definitions
├── outputs.tf                   # Output value definitions
├── terraform.tfvars            # Variable values (DO NOT commit)
└── modules/
    ├── iam/                     # IAM roles and policies module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── lambda/                  # Lambda function module
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── lambda_function.py   # Python Lambda code
    └── api_gateway/             # API Gateway module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## Installation

### Step 1: Clone or Create Project

```bash
# Create project directory
mkdir serverless-terraform-project
cd serverless-terraform-project

# Create module directories
mkdir -p modules/iam modules/lambda modules/api_gateway
```

### Step 2: Create All Files

Copy the provided code into respective files following the project structure above.

**Root Directory Files:**

- `main.tf` - Main configuration
- `variables.tf` - Variable definitions
- `outputs.tf` - Output definitions
- `terraform.tfvars` - Your specific values
- `.gitignore` - Git ignore patterns

**Module Files:**
Create the three module directories with their respective `main.tf`, `variables.tf`, and `outputs.tf` files, plus `lambda_function.py` in the lambda module.

---

## Configuration

### terraform.tfvars

Edit this file with your specific values:

```hcl
aws_region           = "us-east-1"              # Your preferred AWS region
lambda_function_name = "my-serverless-app"      # Name for your Lambda function
environment          = "dev"                     # Environment: dev, staging, prod
```

### Available Variables

| Variable               | Description               | Default                | Required |
| ---------------------- | ------------------------- | ---------------------- | -------- |
| `aws_region`           | AWS region for deployment | `us-east-1`            | No       |
| `lambda_function_name` | Name of Lambda function   | `hello-world-function` | No       |
| `environment`          | Environment name          | `dev`                  | No       |

---

## Deployment

### Step 1: Initialize Terraform

Downloads required providers and initializes modules:

```bash
terraform init
```

**Expected output:**

```
Initializing modules...
Initializing the backend...
Initializing provider plugins...
Terraform has been successfully initialized!
```

### Step 2: Validate Configuration

Checks for syntax errors:

```bash
terraform validate
```

**Expected output:**

```
Success! The configuration is valid.
```

### Step 3: Plan Deployment

Preview what will be created:

```bash
terraform plan
```

**You should see approximately 15 resources to be created:**

- 1 IAM Role
- 2 IAM Role Policy Attachments
- 1 IAM Role Policy
- 1 Lambda Function
- 1 CloudWatch Log Group
- 1 API Gateway REST API
- 2 API Gateway Resources
- 2 API Gateway Methods
- 2 API Gateway Integrations
- 1 API Gateway Deployment
- 1 Lambda Permission

### Step 4: Apply Configuration

Deploy the infrastructure:

```bash
terraform apply
```

Type `yes` when prompted.

**Deployment time:** 30-60 seconds

**Expected output:**

```
Apply complete! Resources: 15 added, 0 changed, 0 destroyed.

Outputs:

api_gateway_stage = "dev"
api_gateway_url = "https://abc123xyz.execute-api.us-east-1.amazonaws.com/dev"
lambda_function_arn = "arn:aws:lambda:us-east-1:123456789012:function:my-serverless-app"
lambda_function_name = "my-serverless-app"
test_command = "curl 'https://abc123xyz.execute-api.us-east-1.amazonaws.com/dev?name=YourName'"
```

---

## Testing

### Test via Command Line

Use the `test_command` from the output:

```bash
curl 'https://YOUR-API-URL.execute-api.us-east-1.amazonaws.com/dev?name=Alice'
```

**Expected response:**

```json
{
  "message": "Hello, Alice!",
  "timestamp": "2025-12-23T10:30:45.123456",
  "event_received": "GET",
  "deployed_with": "Terraform"
}
```

### Test via Browser

Open your API URL in a browser:

```
https://YOUR-API-URL.execute-api.us-east-1.amazonaws.com/dev?name=Bob
```

### Test Different Query Parameters

```bash
# Default greeting
curl 'https://YOUR-API-URL/dev'

# Custom name
curl 'https://YOUR-API-URL/dev?name=World'

# Different paths (all work due to proxy+ configuration)
curl 'https://YOUR-API-URL/dev/hello'
curl 'https://YOUR-API-URL/dev/test/path'
```

### View Logs

**AWS Console:**

1. Go to CloudWatch → Log Groups
2. Click `/aws/lambda/my-serverless-app`
3. View the latest log stream

**CLI:**

```bash
aws logs tail /aws/lambda/my-serverless-app --follow
```

---

## API Gateway Deep Dive

### Understanding the API Gateway Configuration

The API Gateway acts as the "front door" to your Lambda function. Here's how each component works:

#### 1. REST API Resource

```hcl
resource "aws_api_gateway_rest_api" "main" {
  name        = var.api_name
  description = "API Gateway for ${var.lambda_function_name}"
}
```

**What it does:**

- Creates a new REST API in AWS
- This is the main container for all your API endpoints
- Gives you a unique API ID (e.g., `abc123xyz`)

**Real-world analogy:** Like creating a new website domain - it's the foundation everything else builds on.

#### 2. API Gateway Resource (Path)

```hcl
resource "aws_api_gateway_resource" "proxy" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  parent_id   = aws_api_gateway_rest_api.main.root_resource_id
  path_part   = "{proxy+}"
}
```

**What it does:**

- Creates a catch-all path that matches ANY URL path
- `{proxy+}` means "match everything after the base URL"
- Examples it will catch:
  - `/hello`
  - `/users/123`
  - `/api/v1/data`
  - Literally any path you throw at it

**Why this matters:**
You don't have to define every single endpoint manually. One resource handles all paths, making your API flexible.

**Real-world analogy:** Like a wildcard receptionist who can handle any type of request instead of needing a different person for each department.

#### 3. API Gateway Methods

```hcl
# Method for proxy paths
resource "aws_api_gateway_method" "proxy" {
  rest_api_id   = aws_api_gateway_rest_api.main.id
  resource_id   = aws_api_gateway_resource.proxy.id
  http_method   = "ANY"
  authorization = "NONE"
}

# Method for root path
resource "aws_api_gateway_method" "proxy_root" {
  rest_api_id   = aws_api_gateway_rest_api.main.id
  resource_id   = aws_api_gateway_rest_api.main.root_resource_id
  http_method   = "ANY"
  authorization = "NONE"
}
```

**What it does:**

- Defines what HTTP methods are allowed (GET, POST, PUT, DELETE, etc.)
- `"ANY"` means all methods are accepted
- `authorization = "NONE"` means no authentication required (public API)
- We need TWO methods:
  - One for the root path (`/`)
  - One for all other paths (`/*`)

**Why two methods?**
API Gateway treats the root path (`/`) differently from other paths. You must explicitly handle both.

**Request flow example:**

```
User makes GET request to /hello
    ↓
API Gateway checks: "Is there a method for ANY /hello?"
    ↓
Yes! The proxy method matches
    ↓
Proceed to integration...
```

#### 4. API Gateway Integration

```hcl
resource "aws_api_gateway_integration" "lambda" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  resource_id = aws_api_gateway_method.proxy.resource_id
  http_method = aws_api_gateway_method.proxy.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = var.lambda_function_arn
}
```

**What it does:**

- Connects the API Gateway method to your Lambda function
- `type = "AWS_PROXY"` means:
  - API Gateway passes the entire HTTP request to Lambda
  - Lambda gets ALL information: headers, body, query parameters, etc.
  - Lambda returns the complete HTTP response
- `integration_http_method = "POST"` - API Gateway ALWAYS uses POST to invoke Lambda (even if the user made a GET request)

**The Lambda ARN format:**

```
arn:aws:lambda:us-east-1:123456789012:function:my-serverless-app
```

This tells API Gateway exactly which Lambda function to invoke.

**Data flow:**

```
HTTP Request
    ↓
API Gateway receives it
    ↓
Converts to Lambda event format:
{
  "httpMethod": "GET",
  "path": "/hello",
  "queryStringParameters": {"name": "Alice"},
  "headers": {...},
  "body": null
}
    ↓
Sends POST to Lambda
    ↓
Lambda processes and returns:
{
  "statusCode": 200,
  "headers": {...},
  "body": "{\"message\": \"Hello, Alice!\"}"
}
    ↓
API Gateway converts back to HTTP response
    ↓
User receives HTTP 200 with JSON body
```

#### 5. API Gateway Deployment

```hcl
resource "aws_api_gateway_deployment" "main" {
  depends_on = [
    aws_api_gateway_integration.lambda,
    aws_api_gateway_integration.lambda_root,
  ]

  rest_api_id = aws_api_gateway_rest_api.main.id
  stage_name  = var.environment
}
```

**What it does:**

- Actually "publishes" your API to make it accessible
- Creates a stage (like `dev`, `staging`, or `prod`)
- Generates the final URL you can call

**Why `depends_on`?**
Terraform must wait until ALL integrations are created before deploying. Otherwise, you'd deploy an incomplete API.

**The final URL format:**

```
https://{api-id}.execute-api.{region}.amazonaws.com/{stage}

Example:
https://abc123xyz.execute-api.us-east-1.amazonaws.com/dev
```

**Stages explained:**

- `dev` - Development environment
- `staging` - Pre-production testing
- `prod` - Production (live users)

You can deploy the same API to multiple stages with different configurations.

#### 6. Lambda Permission

```hcl
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.main.execution_arn}/*/*"
}
```

**What it does:**

- Grants API Gateway permission to invoke your Lambda function
- Without this, API Gateway would get an "Access Denied" error

**Why is this needed?**
AWS uses least-privilege security. By default, NOTHING can invoke your Lambda. You must explicitly grant permission.

**The ARN pattern explained:**

```
${aws_api_gateway_rest_api.main.execution_arn}/*/*

Breaks down to:
arn:aws:execute-api:us-east-1:123456789012:abc123xyz/*/*

Where:
- abc123xyz = API Gateway ID
- First * = Stage (any stage: dev, prod, etc.)
- Second * = Path (any path: /, /hello, /users/123)
```

This grants permission for ANY stage and ANY path of this specific API.

### Complete Request Flow Summary

```
1. User → https://abc123.execute-api.us-east-1.amazonaws.com/dev?name=Alice

2. API Gateway receives request
   - Matches REST API (abc123)
   - Matches stage (dev)
   - Matches resource ({proxy+} catches all paths)
   - Matches method (ANY)

3. API Gateway checks permissions
   - "Can I invoke this Lambda?"
   - Lambda permission says "Yes"

4. API Gateway invokes Lambda
   - Converts HTTP request to Lambda event
   - Sends POST to Lambda function

5. Lambda executes
   - Runs lambda_handler()
   - Processes the event
   - Returns formatted response

6. API Gateway receives Lambda response
   - Converts Lambda response to HTTP
   - Adds proper headers

7. User receives final HTTP response
   - Status: 200 OK
   - Body: {"message": "Hello, Alice!", ...}
```

### Why Use API Gateway Proxy Integration?

The `AWS_PROXY` integration type means Lambda receives the FULL HTTP request and must return a FULL HTTP response.

**Advantages:**

- ✅ Full control over response format
- ✅ Access to all HTTP headers
- ✅ Can return any status code
- ✅ Simplifies API Gateway configuration

**What Lambda receives:**

```json
{
  "resource": "/",
  "path": "/",
  "httpMethod": "GET",
  "headers": {
    "Host": "abc123.execute-api.us-east-1.amazonaws.com",
    "User-Agent": "curl/7.64.1"
  },
  "queryStringParameters": {
    "name": "Alice"
  },
  "body": null,
  "isBase64Encoded": false
}
```

**What Lambda must return:**

```json
{
  "statusCode": 200,
  "headers": {
    "Content-Type": "application/json"
  },
  "body": "{\"message\": \"Hello, Alice!\"}"
}
```

---

## Modules Documentation

### IAM Module

**Purpose:** Creates IAM roles and policies for Lambda execution.

**Resources created:**

- IAM Role for Lambda
- Basic Lambda execution policy attachment
- CloudWatch logging policy

**Why needed:**
Lambda needs permissions to:

- Write logs to CloudWatch
- Execute within your AWS account

**Key configuration:**

```hcl
assume_role_policy = jsonencode({
  Statement = [{
    Action = "sts:AssumeRole"
    Effect = "Allow"
    Principal = {
      Service = "lambda.amazonaws.com"
    }
  }]
})
```

This says: "Allow the Lambda service to assume this role."

### Lambda Module

**Purpose:** Creates and manages the Lambda function.

**Resources created:**

- Lambda function (Python 3.11 runtime)
- CloudWatch log group
- Zip archive of function code

**Key features:**

- Auto-zips Python code
- 30-second timeout
- 128 MB memory (configurable)
- Environment variables support

**How code deployment works:**

1. Terraform reads `lambda_function.py`
2. Creates a zip file in memory
3. Calculates hash of zip file
4. Uploads to Lambda
5. If hash changes = new deployment

### API Gateway Module

**Purpose:** Creates REST API and connects it to Lambda.

**Resources created:**

- REST API
- Resources (URL paths)
- Methods (HTTP verbs)
- Integrations (Lambda connections)
- Deployment (makes API live)
- Permissions (Lambda invoke rights)

**Key configuration:**

- Proxy integration for maximum flexibility
- Supports all HTTP methods
- No authentication (public API)
- Automatic stage deployment

---

## Version Control

### Initialize Git Repository

```bash
git init
git add .
git commit -m "Initial commit: Serverless Terraform project"
```

### Create .gitignore

The included `.gitignore` prevents committing:

- Terraform state files (contain sensitive data)
- `.tfvars` files (contain credentials)
- Zip files
- IDE configurations

### Push to GitHub

```bash
# Create repo on GitHub first, then:
git remote add origin https://github.com/yourusername/serverless-terraform.git
git branch -M main
git push -u origin main
```

### Best Practices

- ✅ Commit infrastructure code
- ✅ Commit module definitions
- ✅ Write descriptive commit messages
- ❌ Never commit `terraform.tfvars`
- ❌ Never commit `.terraform/` directory
- ❌ Never commit state files

---

## Cost Estimates

### AWS Free Tier (First 12 Months)

| Service         | Free Tier                                      | Pricing After Free Tier |
| --------------- | ---------------------------------------------- | ----------------------- |
| Lambda          | 1M requests/month + 400,000 GB-seconds compute | $0.20 per 1M requests   |
| API Gateway     | 1M API calls/month (12 months)                 | $1.00 per 1M requests   |
| CloudWatch Logs | 5 GB ingestion, 5 GB storage                   | $0.50 per GB ingested   |

### Estimated Monthly Cost

**For this project (light usage):**

- Development/Learning: **$0.00** (stays within free tier)
- Production (1M requests): **~$1.20/month**

**Cost optimization tips:**

- Use CloudWatch log retention (set to 7 days in this project)
- Delete old deployments
- Use API caching if needed

---

## Troubleshooting

### Issue: "Error: error configuring Terraform AWS Provider"

**Cause:** AWS credentials not configured properly.

**Solution:**

```bash
# Verify credentials
aws sts get-caller-identity

# Reconfigure if needed
aws configure
```

### Issue: "Error creating Lambda function"

**Cause:** `lambda_function.py` not found or has syntax errors.

**Solution:**

```bash
# Check file exists
ls modules/lambda/lambda_function.py

# Test Python syntax
python3 modules/lambda/lambda_function.py
```

### Issue: "403 Forbidden" when calling API

**Cause:** Lambda permission not properly created or still propagating.

**Solution:**

1. Wait 30-60 seconds after deployment
2. Check Lambda permissions in AWS Console
3. Re-run `terraform apply` to recreate permissions

### Issue: "Internal Server Error" from API

**Cause:** Lambda function has runtime error.

**Solution:**

```bash
# Check CloudWatch logs
aws logs tail /aws/lambda/my-serverless-app --follow

# Or view in AWS Console:
# CloudWatch → Log Groups → /aws/lambda/my-serverless-app
```

### Issue: "Error: Provider produced inconsistent result"

**Cause:** Terraform state out of sync.

**Solution:**

```bash
# Refresh state
terraform refresh

# If that doesn't work, re-initialize
rm -rf .terraform
terraform init
```

### Issue: "Error: Insufficient permissions"

**Cause:** IAM user doesn't have required permissions.

**Solution:**
Ensure your IAM user has these policies:

- `AWSLambdaFullAccess`
- `IAMFullAccess`
- `AmazonAPIGatewayAdministrator`
- `CloudWatchLogsFullAccess`

---

## Clean Up

### Destroy All Resources

**Important:** This deletes everything and stops all costs.

```bash
terraform destroy
```

Review the resources to be destroyed and type `yes`.

### Partial Cleanup

**Remove only specific resources:**

```bash
# Remove just the API Gateway
terraform destroy -target=module.api_gateway

# Remove Lambda function
terraform destroy -target=module.lambda
```

### Verify Cleanup

```bash
# Check AWS resources
aws lambda list-functions
aws apigateway get-rest-apis
aws iam list-roles | grep my-serverless-app
```

---

## Advanced Usage

### Multiple Environments

Create separate `.tfvars` files:

**dev.tfvars:**

```hcl
environment = "dev"
lambda_function_name = "my-app-dev"
```

**prod.tfvars:**

```hcl
environment = "prod"
lambda_function_name = "my-app-prod"
```

**Deploy:**

```bash
# Deploy dev
terraform apply -var-file="dev.tfvars"

# Deploy prod
terraform apply -var-file="prod.tfvars"
```

### Add DynamoDB Integration

Create `modules/dynamodb/main.tf`:

```hcl
resource "aws_dynamodb_table" "main" {
  name           = "${var.function_name}-table"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Environment = var.environment
  }
}
```

Update Lambda to use DynamoDB:

1. Add DynamoDB permissions to IAM role
2. Pass table name as environment variable
3. Update Python code to interact with table

### Add Custom Domain

```hcl
resource "aws_api_gateway_domain_name" "main" {
  domain_name = "api.yourdomain.com"
  certificate_arn = var.certificate_arn
}

resource "aws_api_gateway_base_path_mapping" "main" {
  api_id      = aws_api_gateway_rest_api.main.id
  stage_name  = aws_api_gateway_deployment.main.stage_name
  domain_name = aws_api_gateway_domain_name.main.domain_name
}
```

### CI/CD with GitHub Actions

Create `.github/workflows/terraform.yml`:

```yaml
name: Terraform Deploy

on:
  push:
    branches: [main]

jobs:
  terraform:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v2

      - name: Terraform Init
        run: terraform init
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}

      - name: Terraform Apply
        run: terraform apply -auto-approve
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
```

---

## Additional Resources

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Lambda Developer Guide](https://docs.aws.amazon.com/lambda/)
- [API Gateway Developer Guide](https://docs.aws.amazon.com/apigateway/)
- [Terraform Module Best Practices](https://www.terraform.io/docs/modules/index.html)
