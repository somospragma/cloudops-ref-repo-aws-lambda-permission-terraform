############################################################################
# Variables de Gobernanza (PC-IAC-002)
############################################################################

variable "client" {
  description = "Nombre del cliente o unidad de negocio"
  type        = string

  validation {
    condition     = length(var.client) > 0 && length(var.client) <= 10
    error_message = "El cliente debe tener entre 1 y 10 caracteres."
  }
}

variable "project" {
  description = "Nombre del proyecto"
  type        = string

  validation {
    condition     = length(var.project) > 0 && length(var.project) <= 15
    error_message = "El proyecto debe tener entre 1 y 15 caracteres."
  }
}

variable "environment" {
  description = "Ambiente de despliegue (dev, qa, stg, pdn, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "qa", "stg", "pdn", "prod"], var.environment)
    error_message = "El ambiente debe ser uno de: dev, qa, stg, pdn, prod."
  }
}

############################################################################
# Variable de Configuración Principal (PC-IAC-002, PC-IAC-010)
############################################################################

variable "permissions" {
  description = <<-EOT
    Mapa de permisos Lambda a crear. Cada key debe ser estática (conocida en plan time).
    
    IMPORTANTE: Las keys del mapa deben ser valores estáticos, NO derivados de 
    atributos de recursos. Esto evita el error "for_each map includes keys 
    derived from resource attributes".
    
    Ejemplo:
    permissions = {
      "hub-sync-api" = {
        function_arn = module.lambda.arns["hub-sync"]
        source_arn   = "$${module.apigateway.execution_arn}/*/*"
      }
    }
  EOT

  type = map(object({
    # ARN de la función Lambda (requerido)
    function_arn = string

    # ARN del recurso que invoca la Lambda (requerido)
    # Para API Gateway: "$${execution_arn}/*/*" o "$${execution_arn}/*/METHOD/path"
    source_arn = string

    # Principal que puede invocar la Lambda (default: apigateway.amazonaws.com)
    principal = optional(string, "apigateway.amazonaws.com")

    # Acción permitida (default: lambda:InvokeFunction)
    action = optional(string, "lambda:InvokeFunction")

    # ID del statement (default: auto-generado basado en la key)
    statement_id = optional(string, "")

    # Alias o versión de Lambda (default: null = $LATEST)
    qualifier = optional(string, null)

    # Account ID del source (para cross-account)
    source_account = optional(string, null)

    # Organization ID del principal
    principal_org_id = optional(string, null)

    # Auth type para Function URL (AWS_IAM o NONE)
    function_url_auth_type = optional(string, null)
  }))

  default = {}

  # Validaciones (PC-IAC-002)
  validation {
    condition = alltrue([
      for key, perm in var.permissions :
      length(perm.function_arn) > 0
    ])
    error_message = "function_arn es requerido y no puede estar vacío."
  }

  validation {
    condition = alltrue([
      for key, perm in var.permissions :
      length(perm.source_arn) > 0
    ])
    error_message = "source_arn es requerido y no puede estar vacío."
  }

  validation {
    condition = alltrue([
      for key, perm in var.permissions :
      contains([
        "apigateway.amazonaws.com",
        "events.amazonaws.com",
        "sns.amazonaws.com",
        "sqs.amazonaws.com",
        "s3.amazonaws.com",
        "cognito-idp.amazonaws.com",
        "elasticloadbalancing.amazonaws.com",
        "logs.amazonaws.com",
        "iot.amazonaws.com"
      ], perm.principal)
    ])
    error_message = "principal debe ser un servicio AWS válido (ej: apigateway.amazonaws.com, events.amazonaws.com, sns.amazonaws.com)."
  }

  validation {
    condition = alltrue([
      for key, perm in var.permissions :
      perm.function_url_auth_type == null || contains(["AWS_IAM", "NONE"], perm.function_url_auth_type)
    ])
    error_message = "function_url_auth_type debe ser AWS_IAM o NONE si se especifica."
  }
}
