############################################################################
# Outputs del módulo (PC-IAC-001)
############################################################################

output "permission_ids" {
  description = "Mapa de IDs de permisos Lambda creados (key => statement_id)"
  value = {
    for key, perm in aws_lambda_permission.this : key => perm.statement_id
  }
}

output "permission_info" {
  description = "Información detallada de cada permiso Lambda creado"
  value = {
    for key, perm in aws_lambda_permission.this : key => {
      statement_id  = perm.statement_id
      function_name = perm.function_name
      principal     = perm.principal
      source_arn    = perm.source_arn
      action        = perm.action
    }
  }
}
