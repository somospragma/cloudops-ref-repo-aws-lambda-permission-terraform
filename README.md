# cloudops-ref-repo-aws-lambda-permission-terraform

Módulo de Terraform para gestionar permisos de invocación de funciones Lambda desde API Gateway.

## Descripción

Este módulo crea recursos `aws_lambda_permission` que permiten a API Gateway invocar funciones Lambda. Está diseñado para ser usado **después** de crear las funciones Lambda y el API Gateway, evitando el problema de `for_each` con claves desconocidas en tiempo de plan.

## Arquitectura

```
┌─────────────────┐     ┌──────────────────────┐     ┌─────────────────┐
│   API Gateway   │────▶│  Lambda Permission   │────▶│     Lambda      │
│   (source_arn)  │     │   (este módulo)      │     │  (function_arn) │
└─────────────────┘     └──────────────────────┘     └─────────────────┘
```

## Uso

```hcl
module "lambda-permissions" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-lambda-permission-terraform.git?ref=v1.0.0"

  providers = {
    aws.project = aws.principal
  }

  client      = "pragma"
  project     = "sopp"
  environment = "dev"

  permissions = {
    "hub-sync-api" = {
      function_arn      = module.lambda-hub.lambda_function_arns["hub-sync"]
      source_arn        = "${module.apigateway-hub.api_execution_arns["hub"]}/*/*"
      principal         = "apigateway.amazonaws.com"
    }
    "hub-webhook-api" = {
      function_arn      = module.lambda-hub.lambda_function_arns["hub-webhook"]
      source_arn        = "${module.apigateway-hub.api_execution_arns["hub"]}/*/*"
      principal         = "apigateway.amazonaws.com"
    }
  }

  depends_on = [module.lambda-hub, module.apigateway-hub]
}
```

## Requisitos

| Nombre | Versión |
|--------|---------|
| terraform | >= 1.3.0 |
| aws | >= 5.0.0 |

## Providers

| Nombre | Versión |
|--------|---------|
| aws.project | >= 5.0.0 |

## Variables de Entrada

### Variables de Gobernanza (Obligatorias)

| Nombre | Descripción | Tipo | Requerido |
|--------|-------------|------|-----------|
| client | Nombre del cliente o unidad de negocio (máx 10 caracteres) | `string` | Sí |
| project | Nombre del proyecto (máx 15 caracteres) | `string` | Sí |
| environment | Ambiente de despliegue (dev, qa, stg, pdn, prod) | `string` | Sí |

### Variables de Configuración

| Nombre | Descripción | Tipo | Requerido |
|--------|-------------|------|-----------|
| permissions | Mapa de permisos Lambda a crear | `map(object)` | Sí |

### Estructura del objeto `permissions`

```hcl
permissions = {
  "<key-estatica>" = {
    function_arn      = string           # ARN de la función Lambda (requerido)
    source_arn        = string           # ARN del recurso que invoca (requerido)
    principal         = optional(string) # Principal (default: "apigateway.amazonaws.com")
    action            = optional(string) # Acción permitida (default: "lambda:InvokeFunction")
    statement_id      = optional(string) # ID del statement (default: auto-generado)
    qualifier         = optional(string) # Alias o versión de Lambda (default: null)
    source_account    = optional(string) # Account ID del source (default: null)
    principal_org_id  = optional(string) # Organization ID (default: null)
    function_url_auth = optional(string) # Auth type para Function URL (default: null)
  }
}
```

## Outputs

| Nombre | Descripción |
|--------|-------------|
| permission_ids | Mapa de IDs de permisos creados |
| permission_info | Información detallada de cada permiso |

## Ejemplo Completo

Ver el directorio `sample/` para un ejemplo completo de implementación.

## Reglas PC-IAC Aplicadas

- **PC-IAC-001**: Estructura de archivos obligatoria (18 archivos)
- **PC-IAC-002**: Variables de gobernanza con validaciones
- **PC-IAC-003**: Nomenclatura `{client}-{project}-{environment}-lambdaperm-{key}`
- **PC-IAC-004**: Tags aplicados donde sea soportado
- **PC-IAC-010**: Uso de `for_each` con `map(object)`

## Licencia

Copyright © 2025 Pragma S.A. Todos los derechos reservados.
