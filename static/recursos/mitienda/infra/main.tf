module "mitienda" {
  source = "./modulos/mitienda"

  entorno        = var.entorno
  puerto_web     = var.puerto_web
  imagen_web     = "${var.registro}/mitienda-web:${var.version_app}"
  imagen_api     = "${var.registro}/mitienda-api:${var.version_app}"
  version_app    = var.version_app
  replicas_api   = var.replicas_api
  memoria_api_mb = var.memoria_api_mb
}

output "url" {
  description = "Dirección de la tienda en este entorno"
  value       = "http://${var.servidor}:${var.puerto_web}"
}

output "contenedores" {
  value = module.mitienda.contenedores
}
