############################################################################
# Configuración de providers para el ejemplo (PC-IAC-001)
############################################################################

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
}

# Provider principal con alias requerido por el módulo
provider "aws" {
  alias  = "principal"
  region = var.region

  default_tags {
    tags = var.common_tags
  }
}
