############################################################################
# Variables del ejemplo (PC-IAC-001, PC-IAC-002)
############################################################################

# ========================================================================
# Variables de Gobernanza
# ========================================================================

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
  description = "Ambiente de despliegue"
  type        = string

  validation {
    condition     = contains(["dev", "qa", "stg", "pdn", "prod"], var.environment)
    error_message = "El ambiente debe ser uno de: dev, qa, stg, pdn, prod."
  }
}

variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

# ========================================================================
# Tags Comunes (PC-IAC-004)
# ========================================================================

variable "common_tags" {
  description = "Tags comunes para todos los recursos"
  type        = map(string)
  default     = {}
}

# ========================================================================
# Variables de Recursos
# ========================================================================

variable "lambda_arns" {
  description = "Mapa de ARNs de funciones Lambda (key => arn)"
  type        = map(string)

  validation {
    condition     = length(var.lambda_arns) > 0
    error_message = "Debe proporcionar al menos un ARN de Lambda."
  }
}

variable "api_execution_arn" {
  description = "ARN de ejecución del API Gateway"
  type        = string

  validation {
    condition     = can(regex("^arn:aws:execute-api:", var.api_execution_arn))
    error_message = "El api_execution_arn debe ser un ARN válido de API Gateway."
  }
}
