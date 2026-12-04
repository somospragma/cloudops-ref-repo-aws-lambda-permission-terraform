# Changelog

Todos los cambios notables de este módulo serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-05-21

### Added
- Versión inicial del módulo de permisos Lambda para API Gateway
- Soporte para múltiples permisos usando `for_each` con claves estáticas
- Variables de gobernanza (`client`, `project`, `environment`) según PC-IAC-002
- Nomenclatura según PC-IAC-003: `{client}-{project}-{environment}-lambdaperm-{key}`
- Validaciones obligatorias en variables según PC-IAC-002
- Outputs con información de permisos creados
- Directorio `sample/` con ejemplo de uso completo
- `statement_id` explícito se usa tal cual; si se omite, se genera
  `AllowInvoke-<key>` (caracteres no alfanuméricos de la key reemplazados por `-`)

### Compatibilidad
- Primera versión publicada en `main`. El contenido es idéntico al del commit
  `868f3b9` de la rama `feature/init-module`: quien ya fija el módulo a ese
  commit y migra a `v1.0.0` obtiene el mismo plan (mismas claves de `for_each`,
  mismos `statement_id`, mismos nombres de variables y outputs).
