output "contenedores" {
  description = "Contenedores creados en este entorno"
  value = concat(
    [docker_container.web.name, docker_container.db.name, docker_container.cache.name],
    docker_container.api[*].name,
  )
}
