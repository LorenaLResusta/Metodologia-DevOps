---
title: "Metodología DevOps"
weight: 1
bookToc: true
---

# Metodología DevOps: preparación de entornos de despliegue

Apuntes y prácticas del módulo **5165 · Metodología DevOps: preparación de entornos de despliegue**, del curso de especialización de FP de grado superior en **Despliegue de productos software en contenedores** ([Real Decreto 144/2026](https://www.boe.es/boe/dias/2026/02/28/pdfs/BOE-A-2026-4672.pdf)). Curso **2026/27**.

Al terminar sabrás **por qué** las empresas trabajan con DevOps, **dónde** conviene ejecutar cada servicio (en tus servidores o en la nube, y con qué modelo) y, sobre todo, **cómo preparar** los entornos en los que se desplegará el software: repositorios protegidos y validados, entornos de revisión y producción creados con código, y servidores configurados y vigilados de forma automática.

| Característica | Valor |
|---|---|
| **Duración** | **60 horas** (7 ECTS) · ≈ 20 h de teoría y 40 h de prácticas |
| **Resultados de aprendizaje** | 7 (RA1 a RA7). Consulta la [guía](/guia/ra-ce/) |
| **Profesorado** | Especialidad de **Informática** |
| **Entorno de laboratorio** | VirtualBox 7 · Debian 13 · Git · GitHub · Docker Engine · OpenTofu · Ansible · Prometheus y Grafana |
| **Proyecto común** | [MiTienda: preparar sus entornos de revisión y producción](/guia/proyecto-mitienda/) |

> [!NOTE]
> El curso de especialización tiene cinco módulos. Este es el primero y prepara el terreno para los demás: lo que aquí dejas listo (repositorio, entornos, automatización) es lo que usarás en [Integración continua (5167)](https://lorenalresusta.github.io/Integracion-Continua/), [Despliegue de plataformas de contenedores (5166)](https://lorenalresusta.github.io/Despliegue-Contenedores/) y [Mantenimiento del sistema de contenedores (5169)](https://lorenalresusta.github.io/Mantenimiento-Contenedores/). El [portal de FP](https://lorenalresusta.github.io/FP/) reúne todas las asignaturas.

## El hilo del módulo

```mermaid
flowchart LR
    A[Cómo se trabaja<br/>DevOps y CI/CD<br/>UD01] --> B[Dónde se ejecuta<br/>propia o nube<br/>UD02]
    B --> C[Qué nube y<br/>qué servicio<br/>UD03]
    C --> D[Repositorio<br/>protegido y validado<br/>UD04]
    D --> E[Entornos<br/>como código<br/>UD05]
    E --> F[Automatizar<br/>y vigilar<br/>UD06]
```

Las tres primeras unidades responden a **decisiones** (cómo trabajamos, dónde y con qué modelo). Las tres últimas las **llevan a la práctica** sobre el proyecto MiTienda, hasta tener dos entornos idénticos, creados con código y vigilados.

## Unidades didácticas

Cada unidad tiene una página de **teoría** (conceptos, diagramas, ejemplos y autoevaluación) y una de **prácticas** clasificadas en **guiadas**, **autónomas**, **retos** y **tarea del proyecto**.

<div class="sad-cards">
  <div class="sad-card"><span class="sad-card-ra">RA1 · 8 h</span><h3>UD01 · Metodologías de desarrollo y DevOps</h3><p>Cascada, Scrum y Kanban, cultura DevOps, CI/CD y despliegue en contenedores.</p><div class="sad-card-links"><a href="ud01-metodologias/ud01-teoria/">Teoría</a> · <a href="ud01-metodologias/ud01-practicas/">Prácticas</a> · <a href="ud01-metodologias/ud01-juego/">Juego</a></div></div>
  <div class="sad-card"><span class="sad-card-ra">RA2 · 7 h</span><h3>UD02 · Infraestructura propia o en la nube</h3><p>On premise frente a nube, modelo de negocio, componentes, infraestructura frente a arquitectura.</p><div class="sad-card-links"><a href="ud02-infraestructura/ud02-teoria/">Teoría</a> · <a href="ud02-infraestructura/ud02-practicas/">Prácticas</a> · <a href="ud02-infraestructura/ud02-juego/">Juego</a></div></div>
  <div class="sad-card"><span class="sad-card-ra">RA3 · RA4 · 9 h</span><h3>UD03 · Modelos de nube y de servicio</h3><p>Nube pública, privada, híbrida y multinube; IaaS, PaaS, SaaS y Serverless; gobernanza y costes.</p><div class="sad-card-links"><a href="ud03-modelos-nube/ud03-teoria/">Teoría</a> · <a href="ud03-modelos-nube/ud03-practicas/">Prácticas</a> · <a href="ud03-modelos-nube/ud03-juego/">Juego</a></div></div>
  <div class="sad-card"><span class="sad-card-ra">RA5 · 12 h</span><h3>UD04 · Repositorios: acceso y validación</h3><p>Usuarios y perfiles, ramas protegidas, revisión, linters, análisis de seguridad y de dependencias.</p><div class="sad-card-links"><a href="ud04-repositorios/ud04-teoria/">Teoría</a> · <a href="ud04-repositorios/ud04-practicas/">Prácticas</a> · <a href="ud04-repositorios/ud04-juego/">Juego</a></div></div>
  <div class="sad-card"><span class="sad-card-ra">RA6 · 12 h</span><h3>UD05 · Entornos como código</h3><p>Infraestructura como código con OpenTofu, entornos de revisión y producción, secretos y flujos de trabajo.</p><div class="sad-card-links"><a href="ud05-entornos-codigo/ud05-teoria/">Teoría</a> · <a href="ud05-entornos-codigo/ud05-practicas/">Prácticas</a> · <a href="ud05-entornos-codigo/ud05-juego/">Juego</a></div></div>
  <div class="sad-card"><span class="sad-card-ra">RA7 · 12 h</span><h3>UD06 · Automatización, configuración y operación</h3><p>Ansible, gestión de paquetes y dependencias, límites de contenedores, métricas, documentación y autorreparación.</p><div class="sad-card-links"><a href="ud06-automatizacion/ud06-teoria/">Teoría</a> · <a href="ud06-automatizacion/ud06-practicas/">Prácticas</a> · <a href="ud06-automatizacion/ud06-juego/">Juego</a></div></div>
</div>

## Tu progreso

Cada unidad tiene un **juego** con tres retos: quiz, parejas y caza de errores. Complétalos para ganar su medalla y subir de nivel. Las marcas se guardan solo en este navegador.

{{< progreso >}}

## Relación entre unidades y resultados de aprendizaje

| Unidad | RA1 | RA2 | RA3 | RA4 | RA5 | RA6 | RA7 | Horas |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|--:|
| UD01 Metodologías de desarrollo y DevOps | ● | | | | ○ | | | 8 |
| UD02 Infraestructura propia o en la nube | | ● | ○ | | | | | 7 |
| UD03 Modelos de nube y de servicio | | ○ | ● | ● | | | | 9 |
| UD04 Repositorios: acceso y validación | ○ | | | | ● | | | 12 |
| UD05 Entornos como código | | | | ○ | | ● | | 12 |
| UD06 Automatización, configuración y operación | | | | | ○ | ○ | ● | 12 |
| **Total** | | | | | | | | **60** |

● contribución principal · ○ contribución secundaria. El detalle por criterio está en [Resultados de aprendizaje y criterios de evaluación](/guia/ra-ce/).

## Cómo estudiar este módulo

1. Lee la **teoría** de la unidad con el ordenador al lado: casi todos los ejemplos se pueden probar.
2. Haz el **test de autoevaluación** del final. Si fallas una pregunta, la explicación te dice qué repasar.
3. Haz las **prácticas guiadas** en clase y las **autónomas** por tu cuenta. Lee siempre la **Comprobación** antes de empezar.
4. Avanza en la **tarea del proyecto** de cada unidad: al final del módulo tendrás MiTienda con su repositorio, sus dos entornos y su automatización.
