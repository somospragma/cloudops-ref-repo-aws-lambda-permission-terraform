############################################################################
# Valores de variables para el ejemplo (PC-IAC-001)
############################################################################

# Variables de gobernanza
client      = "pragma"
project     = "sopp"
environment = "dev"
region      = "us-east-1"

# Tags comunes (PC-IAC-004)
common_tags = {
  Client      = "pragma"
  Project     = "sopp"
  Environment = "dev"
  Owner       = "cloudops"
  CostCenter  = "9952"
}

# ARNs de Lambda (estos valores deben ser reemplazados con los reales)
lambda_arns = {
  "hub-sync"    = "arn:aws:lambda:us-east-1:123456789012:function:pragma-sopp-dev-lambda-hub-sync"
  "hub-webhook" = "arn:aws:lambda:us-east-1:123456789012:function:pragma-sopp-dev-lambda-hub-webhook"
  "hub-auth"    = "arn:aws:lambda:us-east-1:123456789012:function:pragma-sopp-dev-lambda-hub-auth"
}

# ARN de ejecución del API Gateway (reemplazar con el real)
api_execution_arn = "arn:aws:execute-api:us-east-1:123456789012:abc123def4"
