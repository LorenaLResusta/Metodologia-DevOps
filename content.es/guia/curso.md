---
title: "El curso de especialización"
weight: 7
bookToc: true
---

# El curso de especialización en Despliegue de productos software en contenedores

El [Real Decreto 144/2026, de 25 de febrero](https://www.boe.es/boe/dias/2026/02/28/pdfs/BOE-A-2026-4672.pdf), establece este curso de especialización de **grado superior** (38 ECTS). Pueden acceder quienes tengan el título de Técnico Superior en **Administración de Sistemas Informáticos en Red**, **Desarrollo de Aplicaciones Multiplataforma** o **Desarrollo de Aplicaciones Web**.

## Los cinco módulos

| Código | Módulo | Horas | Especialidad del profesorado | Apuntes |
|---|---|--:|---|---|
| 5165 | **Metodología DevOps: preparación de entornos de despliegue** | 60 | Informática | Estás aquí |
| 5166 | Despliegue de plataformas de ejecución de contenedores | 60 | Sistemas y Aplicaciones Informáticas | [Despliegue de contenedores](https://lorenalresusta.github.io/Despliegue-Contenedores/) |
| 5167 | Definición de flujos de procesos en integración continua | 75 | Informática | [Integración continua](https://lorenalresusta.github.io/Integracion-Continua/) |
| 5168 | Definición de flujos de procesos de despliegue continuo | 75 | Sistemas y Aplicaciones Informáticas | |
| 5169 | Mantenimiento del sistema de contenedores desplegado | 45 | Informática y Sistemas y Aplicaciones Informáticas | [Mantenimiento de contenedores](https://lorenalresusta.github.io/Mantenimiento-Contenedores/) |

## Cómo encajan

```mermaid
flowchart LR
    A[5165 DevOps<br/>preparar entornos] --> B[5167 Integración<br/>continua]
    A --> C[5166 Plataformas<br/>de contenedores]
    B --> D[5168 Despliegue<br/>continuo]
    C --> D
    D --> E[5169 Mantenimiento<br/>del sistema]
```

Este módulo prepara **el terreno**: el repositorio, los entornos y la automatización. En **integración continua** se construye y valida el código cada vez que cambia; en **despliegue continuo** se lleva a los entornos; en **plataformas** se monta la nube privada y el orquestador donde corre; y en **mantenimiento** se vigila, se actualiza y se retira.

| Lo que haces aquí | Dónde continúa |
|---|---|
| Repositorio con ramas protegidas y comprobaciones obligatorias (UD04) | Integración continua: gestión de repositorios y validación automática |
| Flujos de trabajo de GitHub Actions (UD04, UD05) | Integración continua: código de integración y plantillas |
| Entornos de revisión y producción como código (UD05) | Despliegue continuo: parámetros por entorno |
| Infraestructura como código con OpenTofu (UD05) | Despliegue de plataformas: IaC en la nube |
| Métricas, alertas y acciones automáticas (UD06) | Mantenimiento: monitorización, alarmas e indicadores |
