############################################################################
# Data sources del ejemplo (PC-IAC-001)
############################################################################

# Obtener información de la cuenta actual
data "aws_caller_identity" "current" {
  provider = aws.principal
}

# Obtener la región actual
data "aws_region" "current" {
  provider = aws.principal
}
