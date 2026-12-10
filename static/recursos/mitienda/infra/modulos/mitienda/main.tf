# Módulo MiTienda: los recursos de UN entorno en un servidor Docker.
locals {
  prefijo = var.entorno
  etiquetas = {
    proyecto = "mitienda"
    entorno  = var.entorno
    gestor   = "opentofu"
  }
}

# ---------- Secreto de la base de datos ----------
resource "random_password" "db" {
  length  = 24
  special = false
}

# ---------- Redes ----------
resource "docker_network" "frontal" {
  name = "${local.prefijo}-frontal"
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_network" "datos" {
  name     = "${local.prefijo}-datos"
  internal = true # sin salida a Internet
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# ---------- Almacenamiento ----------
resource "docker_volume" "db" {
  name = "${local.prefijo}-datos-db"
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_volume" "cache" {
  name = "${local.prefijo}-datos-cache"
}

# ---------- Imágenes ----------
resource "docker_image" "postgres" {
  name         = "postgres:17-alpine"
  keep_locally = true
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

resource "docker_image" "api" {
  name         = var.imagen_api
  keep_locally = true
}

resource "docker_image" "web" {
  name         = var.imagen_web
  keep_locally = true
}

# ---------- Contenedores ----------
resource "docker_container" "db" {
  name    = "${local.prefijo}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"
  env = [
    "POSTGRES_DB=mitienda",
    "POSTGRES_USER=tienda",
    "POSTGRES_PASSWORD_FILE=/run/secrets/db_password",
  ]
  upload {
    file    = "/run/secrets/db_password"
    content = random_password.db.result
  }
  upload {
    file    = "/docker-entrypoint-initdb.d/01-init.sql"
    content = file("${path.module}/../../../db/init.sql")
  }
  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }
  networks_advanced {
    name    = docker_network.datos.name
    aliases = ["db"]
  }
  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U tienda -d mitienda"]
    interval = "5s"
    timeout  = "3s"
    retries  = 10
  }
  wait         = true # no sigue hasta que la base de datos está «healthy»
  wait_timeout = 120
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "cache" {
  name    = "${local.prefijo}-cache"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"
  command = ["redis-server", "--appendonly", "yes"]
  volumes {
    volume_name    = docker_volume.cache.name
    container_path = "/data"
  }
  networks_advanced {
    name    = docker_network.datos.name
    aliases = ["cache"]
  }
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "api" {
  count   = var.replicas_api
  name    = "${local.prefijo}-api-${count.index + 1}"
  image   = docker_image.api.image_id
  restart = "unless-stopped"
  memory  = var.memoria_api_mb
  env = [
    "DB_HOST=db",
    "DB_NAME=mitienda",
    "DB_USER=tienda",
    "DB_PASSWORD_FILE=/run/secrets/db_password",
    "REDIS_HOST=cache",
    "APP_VERSION=${var.version_app}",
  ]
  upload {
    file    = "/run/secrets/db_password"
    content = random_password.db.result
  }
  networks_advanced {
    name    = docker_network.frontal.name
    aliases = ["api"] # la web reparte entre todas las réplicas
  }
  networks_advanced {
    name = docker_network.datos.name
  }
  depends_on = [docker_container.db, docker_container.cache]
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "web" {
  name    = "${local.prefijo}-web"
  image   = docker_image.web.image_id
  restart = "unless-stopped"
  ports {
    internal = 8080
    external = var.puerto_web
  }
  networks_advanced {
    name = docker_network.frontal.name
  }
  depends_on = [docker_container.api]
  dynamic "labels" {
    for_each = local.etiquetas
    content {
      label = labels.key
      value = labels.value
    }
  }
}
