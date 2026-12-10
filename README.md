# Metodología DevOps: preparación de entornos de despliegue (5165) · Apuntes

Apuntes y prácticas del módulo **5165 · Metodología DevOps: preparación de entornos de despliegue** (60 h) del curso de especialización en **Despliegue de productos software en contenedores** ([Real Decreto 144/2026](https://www.boe.es/boe/dias/2026/02/28/pdfs/BOE-A-2026-4672.pdf)). Curso 2026/27. Sitio estático con [Hugo](https://gohugo.io/) y el tema [hugo-book](https://github.com/alex-shpak/hugo-book), con la misma estructura que el resto de asignaturas.

## Estructura

```text
content.es/
├── _index.md                      portada: unidades, RA y horas
├── guia/                          RA/CE, temporalización, entorno, proyecto, prácticas, curso de especialización
├── ud01-metodologias/             RA1 · cascada, ágil, DevOps, CI/CD
├── ud02-infraestructura/          RA2 · on premise frente a nube
├── ud03-modelos-nube/             RA3, RA4 · modelos de implementación y de servicio
├── ud04-repositorios/             RA5 · acceso, ramas protegidas, validación y dependencias
├── ud05-entornos-codigo/          RA6 · OpenTofu, parámetros, estado cifrado, flujos con entornos
└── ud06-automatizacion/           RA7 · Ansible, límites, métricas, autorreparación, proyecto final
data/curriculo.yaml                RA y CE del anexo I del RD 144/2026
static/recursos/mitienda/          código del proyecto: app, infra/ (OpenTofu), ansible/, flujos/
```

## Uso local

```bash
git submodule update --init --recursive
hugo server
```

La GitHub Action de `.github/workflows/hugo.yaml` publica el sitio en GitHub Pages (Settings → Pages → Source: GitHub Actions).
