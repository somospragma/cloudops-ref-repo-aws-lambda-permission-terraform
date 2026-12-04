############################################################################
# Ejemplo de uso del módulo Lambda Permission (PC-IAC-001)
############################################################################

# ========================================================================
# MÓDULO LAMBDA PERMISSIONS
# ========================================================================
# Este módulo crea permisos para que API Gateway pueda invocar Lambdas.
# IMPORTANTE: Las keys del mapa permissions deben ser estáticas.
# ========================================================================

module "lambda-permissions" {
  source = "../"

  providers = {
    aws.project = aws.principal
  }

  # Variables de gobernanza (PC-IAC-002)
  client      = var.client
  project     = var.project
  environment = var.environment

  # Configuración de permisos
  # Las keys son estáticas, los valores pueden ser dinámicos
  permissions = {
    # Permiso para la función hub-sync
    "hub-sync-api" = {
      function_arn = var.lambda_arns["hub-sync"]
      source_arn   = "${var.api_execution_arn}/*/*"
      principal    = "apigateway.amazonaws.com"
    }

    # Permiso para la función hub-webhook
    "hub-webhook-api" = {
      function_arn = var.lambda_arns["hub-webhook"]
      source_arn   = "${var.api_execution_arn}/*/*"
      principal    = "apigateway.amazonaws.com"
    }

    # Permiso para la función hub-auth
    "hub-auth-api" = {
      function_arn = var.lambda_arns["hub-auth"]
      source_arn   = "${var.api_execution_arn}/*/*"
      principal    = "apigateway.amazonaws.com"
    }
  }
}
