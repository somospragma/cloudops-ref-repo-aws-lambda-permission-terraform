############################################################################
# Lambda Permissions - Terraform Nativo (PC-IAC-010: for_each obligatorio)
############################################################################

# ========================================================================
# LAMBDA PERMISSIONS
# ========================================================================
# Este recurso permite que servicios externos (como API Gateway) invoquen
# funciones Lambda. Las keys del for_each son estáticas (definidas por el
# usuario), evitando el error "for_each map includes keys derived from 
# resource attributes".
# ========================================================================

resource "aws_lambda_permission" "this" {
  provider = aws.project
  for_each = local.permissions_map

  # Statement ID único para identificar el permiso
  statement_id = each.value.statement_id

  # Acción permitida (normalmente lambda:InvokeFunction)
  action = each.value.action

  # ARN de la función Lambda que recibirá el permiso
  function_name = each.value.function_arn

  # Principal (servicio AWS) que puede invocar la Lambda
  principal = each.value.principal

  # ARN del recurso fuente (ej: API Gateway execution ARN)
  source_arn = each.value.source_arn

  # Opcionales
  qualifier              = each.value.qualifier
  source_account         = each.value.source_account
  principal_org_id       = each.value.principal_org_id
  function_url_auth_type = each.value.function_url_auth_type
}
