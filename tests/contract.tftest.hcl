############################################################################
# Contrato del módulo (sin AWS): statement_id, claves de for_each, opcionales
# y validaciones de gobernanza. Requiere Terraform >= 1.7 (mock_provider).
############################################################################

mock_provider "aws" {
  alias = "project"
}

variables {
  client      = "pragma"
  project     = "my-project"
  environment = "pdn"

  permissions = {
    "orders-api" = {
      function_arn = "arn:aws:lambda:us-east-1:111111111111:function:orders"
      source_arn   = "arn:aws:execute-api:us-east-1:111111111111:abc123/*/*"
      statement_id = "AllowExecutionFromAPIGateway-orders"
    }
    "users.api/v1" = {
      function_arn = "arn:aws:lambda:us-east-1:111111111111:function:users"
      source_arn   = "arn:aws:execute-api:us-east-1:111111111111:abc123/*/*"
    }
  }
}

# statement_id explícito se usa tal cual, sin prefijos ni sufijos
run "explicit_statement_id_is_used_verbatim" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_lambda_permission.this["orders-api"].statement_id == "AllowExecutionFromAPIGateway-orders"
    error_message = "El statement_id explícito debe usarse sin modificaciones."
  }
}

# Sin statement_id: AllowInvoke-<key> con no alfanuméricos reemplazados por "-"
run "default_statement_id_is_derived_from_key" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_lambda_permission.this["users.api/v1"].statement_id == "AllowInvoke-users-api-v1"
    error_message = "El statement_id por defecto debe ser AllowInvoke-<key saneada>."
  }
}

# Las claves del for_each son exactamente las claves del mapa de entrada
run "for_each_keys_match_input_keys" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = toset(keys(aws_lambda_permission.this)) == toset(["orders-api", "users.api/v1"])
    error_message = "Las claves del for_each deben ser las del mapa permissions."
  }
}

# Valores por defecto y opcionales en null
run "defaults_and_optionals_are_null" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_lambda_permission.this["orders-api"].principal == "apigateway.amazonaws.com"
    error_message = "El principal por defecto debe ser apigateway.amazonaws.com."
  }

  assert {
    condition     = aws_lambda_permission.this["orders-api"].action == "lambda:InvokeFunction"
    error_message = "La acción por defecto debe ser lambda:InvokeFunction."
  }

  assert {
    condition     = aws_lambda_permission.this["orders-api"].function_name == "arn:aws:lambda:us-east-1:111111111111:function:orders"
    error_message = "function_name debe ser el function_arn recibido."
  }

  assert {
    condition = alltrue([
      for k, p in aws_lambda_permission.this : (
        p.qualifier == null &&
        p.source_account == null &&
        p.principal_org_id == null &&
        p.function_url_auth_type == null
      )
    ])
    error_message = "qualifier, source_account, principal_org_id y function_url_auth_type deben ser null si no se informan."
  }
}

# Los opcionales informados se propagan
run "optionals_are_propagated" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    permissions = {
      "events-rule" = {
        function_arn           = "arn:aws:lambda:us-east-1:111111111111:function:events"
        source_arn             = "arn:aws:events:us-east-1:111111111111:rule/r"
        principal              = "events.amazonaws.com"
        qualifier              = "live"
        source_account         = "111111111111"
        principal_org_id       = "o-exampleorgid"
        function_url_auth_type = "AWS_IAM"
      }
    }
  }

  assert {
    condition = (
      aws_lambda_permission.this["events-rule"].principal == "events.amazonaws.com" &&
      aws_lambda_permission.this["events-rule"].qualifier == "live" &&
      aws_lambda_permission.this["events-rule"].source_account == "111111111111" &&
      aws_lambda_permission.this["events-rule"].principal_org_id == "o-exampleorgid" &&
      aws_lambda_permission.this["events-rule"].function_url_auth_type == "AWS_IAM"
    )
    error_message = "Los opcionales informados deben propagarse al recurso."
  }
}

# Mapa vacío (default): no crea recursos
run "empty_permissions_creates_nothing" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    permissions = {}
  }

  assert {
    condition     = length(aws_lambda_permission.this) == 0
    error_message = "Con permissions vacío no debe crearse ningún recurso."
  }
}

# Gobernanza: guion en project y "pdn" como ambiente son válidos
run "governance_accepts_dash_in_project_and_pdn" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = local.governance_prefix == "pragma-my-project-pdn"
    error_message = "El prefijo de gobernanza debe ser client-project-environment."
  }
}

run "client_too_long_is_rejected" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = "clientetoolong"
  }

  expect_failures = [var.client]
}

run "client_empty_is_rejected" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = ""
  }

  expect_failures = [var.client]
}

run "project_too_long_is_rejected" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    project = "proyecto-demasiado-largo"
  }

  expect_failures = [var.project]
}

run "environment_invalid_is_rejected" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    environment = "production"
  }

  expect_failures = [var.environment]
}

run "environment_accepts_all_documented_values" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    environment = "stg"
  }

  assert {
    condition     = local.governance_prefix == "pragma-my-project-stg"
    error_message = "stg debe ser un ambiente válido."
  }
}

# Validaciones de permissions
run "invalid_principal_is_rejected" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    permissions = {
      "bad" = {
        function_arn = "arn:aws:lambda:us-east-1:111111111111:function:x"
        source_arn   = "arn:aws:execute-api:us-east-1:111111111111:abc/*/*"
        principal    = "ec2.amazonaws.com"
      }
    }
  }

  expect_failures = [var.permissions]
}

run "invalid_function_url_auth_type_is_rejected" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    permissions = {
      "bad" = {
        function_arn           = "arn:aws:lambda:us-east-1:111111111111:function:x"
        source_arn             = "arn:aws:execute-api:us-east-1:111111111111:abc/*/*"
        function_url_auth_type = "BASIC"
      }
    }
  }

  expect_failures = [var.permissions]
}
