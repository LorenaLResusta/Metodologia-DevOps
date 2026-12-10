---
title: "Proyecto MiTienda"
weight: 5
bookToc: true
---

# Proyecto transversal: MiTienda

**MiTienda** es una pequeña tienda online (ficticia). Hoy funciona en un único servidor donde un técnico lo instaló todo a mano. Nadie sabe exactamente qué versión hay en producción, los cambios se suben por FTP un viernes por la tarde y, cuando algo falla, se arregla «en caliente». La dueña quiere dejar de improvisar y te ha contratado para **preparar la forma de trabajar y los entornos** antes de que el equipo empiece a desplegar con contenedores.

Es la misma aplicación que se usa en [Despliegue de contenedores](https://lorenalresusta.github.io/Despliegue-Contenedores/guia/proyecto-mitienda/) y en [Mantenimiento](https://lorenalresusta.github.io/Mantenimiento-Contenedores/), así que lo que prepares aquí te servirá en el resto del curso.

## 1. La aplicación

```mermaid
flowchart LR
    U((Usuario)) -->|HTTP| W[web<br/>nginx<br/>:8080]
    W -->|/api/| A[api<br/>Python + gunicorn<br/>:8000]
    A -->|SQL| D[(db<br/>PostgreSQL 17)]
    A -->|INCR| C[(cache<br/>Redis 7)]
```

| Servicio | Imagen | Qué hace |
|---|---|---|
| `web` | construida a partir de `nginxinc/nginx-unprivileged` | Sirve la página y reenvía `/api/` a la API |
| `api` | construida a partir de `python:3.13-slim` | Lista productos, procesa compras, cuenta visitas. `/api/salud` informa del estado |
| `db` | `postgres:17-alpine` | Catálogo y stock (con estado: necesita volumen) |
| `cache` | `redis:7-alpine` | Contador de visitas |

## 2. Ficheros de partida

Descarga el código y súbelo a tu repositorio en la UD04:

{{< descarga "recursos/mitienda/compose.yaml" >}}
{{< descarga "recursos/mitienda/api/app.py" >}}
{{< descarga "recursos/mitienda/api/Dockerfile" >}}
{{< descarga "recursos/mitienda/api/requirements.txt" >}}
{{< descarga "recursos/mitienda/web/Dockerfile" >}}
{{< descarga "recursos/mitienda/web/nginx.conf" >}}
{{< descarga "recursos/mitienda/web/index.html" >}}
{{< descarga "recursos/mitienda/db/init.sql" >}}

## 3. Las tareas, unidad a unidad

| Unidad | Tarea del proyecto | Resultado |
|---|---|---|
| UD01 | Plan de trabajo: épicas, historias de usuario, definición de terminado y tablero | Tablero de GitHub Projects con el *backlog* |
| UD02 | Inventario de la instalación actual y decisión razonada de ubicación | `docs/ubicacion.md` |
| UD03 | Modelo de nube y de servicio para cada componente, con costes | `docs/modelo-nube.md` |
| UD04 | Repositorio del equipo: perfiles, rama protegida, validaciones y análisis de seguridad | Repositorio `mitienda` con sus reglas |
| UD05 | Entornos de revisión y producción creados con OpenTofu desde un flujo de trabajo | Carpeta `infra/` y flujo `entornos.yml` |
| UD06 | Servidores configurados con Ansible, límites, métricas y reparación automática | Carpeta `ansible/`, panel de Grafana y `docs/operacion.md` |

Al terminar, el repositorio queda así:

```text
mitienda/
├── .github/
│   ├── CODEOWNERS
│   ├── dependabot.yml
│   └── workflows/  calidad.yml · seguridad.yml · entornos.yml
├── .pre-commit-config.yaml
├── api/  web/  db/  compose.yaml       # la aplicación
├── infra/                              # UD05 · OpenTofu
│   ├── modulos/mitienda/
│   └── entornos/  revision.tfvars · produccion.tfvars
├── ansible/                            # UD06
│   ├── inventario.yml
│   ├── servidores.yml
│   └── roles/docker/
└── docs/  ubicacion.md · modelo-nube.md · operacion.md · imagenes.md
```
