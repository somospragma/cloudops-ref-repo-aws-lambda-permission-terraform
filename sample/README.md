# Ejemplo de Uso del Módulo Lambda Permission

Este directorio contiene un ejemplo completo de cómo usar el módulo `cloudops-ref-repo-aws-lambda-permission-terraform`.

## Descripción

Este ejemplo demuestra cómo crear permisos Lambda para permitir que API Gateway invoque funciones Lambda.

## Pre-requisitos

1. Terraform >= 1.3.0
2. AWS CLI configurado con credenciales válidas
3. Funciones Lambda ya creadas
4. API Gateway ya creado

## Estructura

```
sample/
├── README.md           # Este archivo
├── data.tf             # Data sources
├── main.tf             # Invocación del módulo
├── outputs.tf          # Outputs del ejemplo
├── providers.tf        # Configuración de providers
├── terraform.tfvars    # Valores de variables
└── variables.tf        # Variables del ejemplo
```

## Uso

1. Actualizar `terraform.tfvars` con los valores correctos
2. Inicializar Terraform:
   ```bash
   terraform init
   ```
3. Revisar el plan:
   ```bash
   terraform plan
   ```
4. Aplicar:
   ```bash
   terraform apply
   ```

## Notas Importantes

- Las keys del mapa `permissions` deben ser **estáticas** (conocidas en plan time)
- Los ARNs de Lambda y API Gateway se pasan como valores, no como referencias a recursos
- `terraform.tfvars` contiene valores de muestra (ARNs ficticios); reemplazarlos por los reales
- Este módulo debe ejecutarse **después** de crear Lambda y API Gateway
