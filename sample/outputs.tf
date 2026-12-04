############################################################################
# Outputs del ejemplo (PC-IAC-001)
############################################################################

output "permission_ids" {
  description = "IDs de los permisos Lambda creados"
  value       = module.lambda-permissions.permission_ids
}

output "permission_info" {
  description = "Información detallada de los permisos creados"
  value       = module.lambda-permissions.permission_info
}
