############################################################################
# Locals - Nomenclatura y Transformaciones (PC-IAC-003, PC-IAC-012)
############################################################################

locals {
  # ========================================================================
  # 1. PREFIJO DE GOBERNANZA (PC-IAC-003)
  # ========================================================================
  governance_prefix = "${var.client}-${var.project}-${var.environment}"

  # ========================================================================
  # 2. TRANSFORMACIÓN DE PERMISOS
  # ========================================================================
  permissions_map = {
    for key, perm in var.permissions : key => {
      # Statement ID único (PC-IAC-003)
      statement_id = perm.statement_id != "" ? perm.statement_id : "AllowInvoke-${replace(key, "/[^a-zA-Z0-9]/", "-")}"

      # Configuración del permiso
      function_arn           = perm.function_arn
      source_arn             = perm.source_arn
      principal              = perm.principal
      action                 = perm.action
      qualifier              = perm.qualifier
      source_account         = perm.source_account
      principal_org_id       = perm.principal_org_id
      function_url_auth_type = perm.function_url_auth_type
    }
  }
}
