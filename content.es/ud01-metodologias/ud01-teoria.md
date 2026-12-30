---
title: "UD01 · Teoría"
weight: 1
bookToc: true
---

# UD01 · Metodologías de desarrollo y DevOps

## Resumen del tema

Durante décadas el software se construyó como un edificio: primero todos los planos, luego la obra y, al final, la entrega. Funcionaba cuando los requisitos no cambiaban, pero en Internet cambian cada semana. Las **metodologías ágiles** propusieron entregar poco y a menudo; **DevOps** dio el paso siguiente: que desarrollo y operaciones trabajen como un solo equipo y que la entrega sea **automática**. Los **contenedores** y la **CI/CD** son las herramientas que lo hacen posible.

{{< ra "RA1:a,b,c,d,e" >}}

> [!TIP]
> **Desde cero.** Piensa en una receta de cocina. En **cascada** escribes el menú completo de una boda, cocinas todo y lo sirves el día de la boda: si a los invitados no les gusta, ya es tarde. En **ágil** sirves un plato, preguntas, corriges y sirves el siguiente. **DevOps** es tener la cocina tan bien organizada (y tan automatizada) que puedes servir un plato nuevo cada pocos minutos sin quemar nada.

### Objetivos de aprendizaje

- Describir la metodología en cascada, sus fases y sus problemas.
- Explicar los valores ágiles y el funcionamiento de Scrum y Kanban.
- Elegir herramientas de gestión de proyectos para cada forma de trabajar.
- Explicar qué es DevOps y qué papel tienen la integración y el despliegue continuos.
- Describir cómo se despliega una aplicación en contenedores dentro de un flujo CI/CD.

---

## 1. El ciclo de vida del software

Todo software pasa por las mismas actividades, se organicen como se organicen: **análisis** de requisitos, **diseño**, **implementación** (programación), **pruebas**, **despliegue** (puesta en producción) y **mantenimiento**. Una **metodología** decide en qué orden se hacen, cuánto duran, quién las hace y cómo se documentan.

## 2. La metodología en cascada

En el modelo en **cascada** (*waterfall*), descrito por Winston Royce en 1970, cada fase empieza cuando termina la anterior y produce un documento que sirve de entrada a la siguiente.

```mermaid
flowchart TD
    A[Requisitos<br/>documento de requisitos] --> B[Diseño<br/>documento de diseño]
    B --> C[Implementación<br/>código]
    C --> D[Pruebas<br/>informe de pruebas]
    D --> E[Despliegue<br/>acta de entrega]
    E --> F[Mantenimiento]
```

### 2.1 Organización

- Un **jefe de proyecto** planifica el proyecto completo al principio: alcance, coste y fechas (diagrama de Gantt).
- Cada fase la ejecuta un **equipo especializado** (analistas, diseñadores, programadores, probadores, sistemas) y entrega su trabajo al siguiente.
- Los cambios de requisitos pasan por un **control de cambios** formal porque obligan a rehacer documentos ya aprobados.

### 2.2 Ventajas y problemas

| Ventajas | Problemas |
|---|---|
| Fácil de planificar y de presupuestar | El cliente no ve nada útil hasta el final |
| Mucha documentación, útil en sectores regulados | Los errores de requisitos se descubren tarde, cuando corregirlos es carísimo |
| Funciona si los requisitos son estables (obra pública, sistemas embebidos) | Integración y pruebas al final: semanas de «infierno de integración» |
| Roles y responsabilidades muy claros | Desarrollo «lanza» el código a operaciones, que lo recibe sin conocerlo |

Variantes como el **modelo en V** (cada fase de desarrollo tiene su fase de pruebas asociada) o el modelo **en espiral** (iteraciones guiadas por el análisis de riesgos) intentaron suavizar estos problemas sin abandonar la planificación previa.

## 3. Las metodologías ágiles

En 2001, diecisiete desarrolladores firmaron el **[Manifiesto Ágil](https://agilemanifesto.org/iso/es/manifesto.html)**. Valoran más:

1. **Individuos e interacciones** que procesos y herramientas.
2. **Software funcionando** que documentación extensiva.
3. **Colaboración con el cliente** que negociación contractual.
4. **Respuesta ante el cambio** que seguir un plan.

El manifiesto se acompaña de doce principios. Los que más importan en este curso son: *entregar software funcional frecuentemente, entre dos semanas y dos meses*, *la atención continua a la excelencia técnica* y *los equipos autoorganizados*.

### 3.1 Scrum

**Scrum** organiza el trabajo en iteraciones de duración fija llamadas **sprints** (de una a cuatro semanas). Al final de cada sprint se entrega un **incremento** que funciona.

| Elemento | Qué es |
|---|---|
| **Product Owner** | Representa al cliente. Ordena el *product backlog* por valor. |
| **Scrum Master** | Facilita el proceso y elimina impedimentos. No es un jefe. |
| **Developers** | El equipo que construye el incremento (programación, pruebas, sistemas). |
| **Product backlog** | Lista ordenada de todo lo que se quiere hacer, normalmente como **historias de usuario**. |
| **Sprint backlog** | Lo que el equipo se compromete a hacer en el sprint. |
| **Definición de terminado** (*Definition of Done*) | Condiciones que cumple todo trabajo «terminado»: probado, revisado, desplegado en revisión… |

Los **eventos** marcan el ritmo: *sprint planning* (qué y cómo), *daily scrum* (15 minutos diarios), *sprint review* (enseñar el incremento al cliente) y *sprint retrospective* (mejorar la forma de trabajar).

Una **historia de usuario** se escribe así:

```text
Como cliente de MiTienda
quiero ver el stock de cada producto
para no comprar algo que está agotado.

Criterios de aceptación:
- La lista muestra «Agotado» cuando el stock es 0.
- El botón Comprar está desactivado si no hay stock.
```

{{< ilustra id="ud01-scrum" alt="Un sprint de Scrum. De la pila del producto se eligen unas tareas para la pila del sprint, se trabaja de una a cuatro semanas con una reunión corta cada día, y al final hay algo que funciona, una revisión y una retrospectiva. Después empieza otro." pie="Cada vuelta termina con algo que se puede enseñar." >}}

### 3.2 Kanban

**Kanban** nace en la fabricación de Toyota. No tiene sprints: el trabajo **fluye** por un tablero de columnas y se limita el **trabajo en curso** (*WIP*, *work in progress*) para que nada se quede a medias.

```text
| Pendiente      | En curso (máx. 3) | En revisión (máx. 2) | Hecho        |
|----------------|-------------------|----------------------|--------------|
| Historia 12    | Historia 8        | Historia 5           | Historia 1   |
| Historia 13    | Historia 9        |                      | Historia 2   |
| Error 4        |                   |                      | Historia 3   |
```

Kanban encaja muy bien en **equipos de operaciones**, donde el trabajo llega de forma imprevisible (incidencias, peticiones). Muchos equipos combinan ambos (*Scrumban*).

{{< ilustra id="ud01-kanban" alt="Tablero Kanban con tres columnas: por hacer, en curso y hecho. En curso tiene un límite de dos tarjetas y ya está lleno: antes de empezar otra hay que terminar una." pie="El límite de «en curso» obliga a terminar antes de empezar." >}}

### 3.3 Otras prácticas ágiles

- **Programación extrema (XP)**: programación en parejas, desarrollo guiado por pruebas (TDD), integración continua y entregas pequeñas. De aquí viene la idea de integrar varias veces al día.
- **Lean**: eliminar desperdicios (esperas, trabajo a medias, defectos) y optimizar el flujo completo.

## 4. Herramientas de gestión de proyectos

| Forma de trabajar | Necesidad | Herramientas |
|---|---|---|
| **Tradicional** | Planificación completa, dependencias, ruta crítica, costes | Diagramas de Gantt y PERT con **GanttProject**, **ProjectLibre**, Microsoft Project |
| **Ágil** | *Backlog*, sprints, tableros, estimaciones, gráficas *burndown* | **GitHub Projects**, **GitLab Issues y Boards**, **Jira**, **Taiga**, **OpenProject**, Trello |
| **Comunicación** | Conversación del equipo, avisos automáticos | Slack, Microsoft Teams, Mattermost, Matrix |
| **Documentación** | Decisiones, manuales, procedimientos | Wiki del repositorio, Confluence, Markdown en el propio repositorio |

> [!NOTE]
> En este curso usamos **GitHub Projects** porque vive junto al código: una *issue* puede cerrarse sola cuando se fusiona el *pull request* que la resuelve (`Closes #12`). Esa conexión entre tarea y cambio de código es la base de la trazabilidad que estudiarás en [Integración continua](https://lorenalresusta.github.io/Integracion-Continua/).

## 5. DevOps

Ágil hizo que desarrollo entregara cada dos semanas, pero el software seguía tardando meses en llegar a producción: el equipo de **operaciones** (sistemas) recibía un paquete que no conocía, con instrucciones incompletas, y su objetivo era la **estabilidad**, justo lo contrario del cambio constante. A ese choque se le llama el **muro de la confusión**.

**DevOps** (de *Development* y *Operations*, término popularizado por Patrick Debois en 2009) es una **cultura** y un conjunto de **prácticas** para que un mismo equipo construya, despliegue y opere el software, con la entrega automatizada de principio a fin.

### 5.1 El ciclo DevOps

```mermaid
flowchart LR
    P[Planificar] --> C[Programar] --> B[Construir] --> T[Probar]
    T --> R[Publicar] --> D[Desplegar] --> O[Operar] --> M[Monitorizar]
    M -.->|aprendizaje| P
```

El dibujo habitual es un **ocho tumbado** (∞): la mitad izquierda es desarrollo, la derecha operaciones, y la monitorización alimenta la siguiente planificación.

### 5.2 Los pilares: CALMS

| Letra | Pilar | En la práctica |
|---|---|---|
| **C** | *Culture* · cultura | Responsabilidad compartida, sin culpables: tras un fallo se analiza el proceso, no a la persona |
| **A** | *Automation* · automatización | Todo lo que se repite se automatiza: pruebas, construcción, infraestructura, despliegue |
| **L** | *Lean* | Lotes pequeños, flujo continuo, eliminar esperas |
| **M** | *Measurement* · medición | Métricas de entrega y de servicio para decidir con datos |
| **S** | *Sharing* · compartir | Conocimiento y herramientas comunes entre desarrollo y operaciones |

### 5.3 Cómo se mide: las métricas DORA

El programa de investigación **DORA** (*DevOps Research and Assessment*, hoy en Google Cloud) identificó cuatro métricas que distinguen a los equipos que entregan bien:

| Métrica | Pregunta | Equipos de élite |
|---|---|---|
| **Frecuencia de despliegue** | ¿Cada cuánto llega un cambio a producción? | Varias veces al día |
| **Tiempo de espera de los cambios** (*lead time*) | ¿Cuánto tarda un *commit* en estar en producción? | Menos de un día |
| **Tasa de fallos en los cambios** | ¿Qué porcentaje de despliegues provoca un fallo? | Baja (en torno al 5 %) |
| **Tiempo de recuperación** | ¿Cuánto se tarda en restaurar el servicio tras un fallo? | Menos de una hora |

Las dos primeras miden **velocidad** y las dos últimas **estabilidad**. La conclusión más importante de DORA es que **no hay que elegir**: los mejores equipos son a la vez los más rápidos y los más estables, porque entregan cambios pequeños y automatizados.

{{< ilustra id="ud01-dora" alt="Las cuatro métricas DORA. Dos de velocidad: cada cuánto se despliega y cuánto tarda un cambio en llegar. Dos de estabilidad: qué parte de los cambios falla y cuánto se tarda en recuperar." pie="Dos miden rapidez y dos miden estabilidad: hacen falta las cuatro." >}}

## 6. Integración y despliegue continuos (CI/CD)

### 6.1 Integración continua (CI)

Cada persona integra su trabajo en la rama principal **al menos una vez al día**, y cada integración se **construye y prueba automáticamente**. Si algo se rompe, se sabe en minutos y se sabe qué cambio lo rompió.

### 6.2 Entrega continua y despliegue continuo (CD)

- **Entrega continua** (*continuous delivery*): cada cambio que supera la CI queda **listo** para desplegarse en producción; el paso final lo aprueba una persona.
- **Despliegue continuo** (*continuous deployment*): ni siquiera hay aprobación manual; si las pruebas pasan, el cambio llega solo a producción.

```mermaid
flowchart LR
    A[commit] --> B[CI: compilar,<br/>analizar, probar]
    B --> C[artefacto<br/>imagen de contenedor]
    C --> D[entorno de<br/>revisión]
    D --> E{¿aprobación?}
    E -->|entrega continua:<br/>manual| F[producción]
    E -->|despliegue continuo:<br/>automática| F
```

### 6.3 Por qué CI/CD es ágil

Las metodologías ágiles piden **entregas frecuentes de software que funciona**. Sin automatización, entregar cada pocos días exige tanto trabajo manual que el equipo acaba juntando cambios y volviendo a la cascada. La CI/CD hace que entregar sea **barato y seguro**: por eso es una práctica ágil, no solo una herramienta.

## 7. Contenedores en un flujo CI/CD

Un **contenedor** empaqueta la aplicación con todo lo que necesita (bibliotecas, configuración por defecto, intérprete) en una **imagen** inmutable. En un flujo CI/CD, la imagen es el **artefacto** que viaja de un entorno a otro:

1. La CI **construye la imagen** a partir del `Dockerfile` y le pone una etiqueta única (por ejemplo, el *hash* del *commit*).
2. La **analiza** (vulnerabilidades, buenas prácticas) y la **publica** en un registro (GitHub Container Registry, Docker Hub, Harbor).
3. El CD **despliega exactamente esa imagen** en revisión y, después, en producción, cambiando solo la configuración (variables, secretos).

| Sin contenedores | Con contenedores |
|---|---|
| «En mi máquina funciona» | La misma imagen corre igual en todas partes |
| Cada servidor se configura a mano y acaba siendo distinto | El servidor solo necesita un motor de contenedores |
| Volver atrás es reinstalar | Volver atrás es arrancar la imagen anterior |
| Escalar es instalar otro servidor | Escalar es arrancar más réplicas |

Las plataformas de ejecución (Docker Engine, Podman, Kubernetes) las estudias en [Despliegue de contenedores](https://lorenalresusta.github.io/Despliegue-Contenedores/). En este módulo preparas **todo lo que hay alrededor**: repositorio, entornos y automatización.

{{< ilustra id="ud01-problema" alt="Una aplicación que funciona en el portátil de Ana, con PHP 8.4, falla en el de Luis, con PHP 7, y en el servidor, sin la biblioteca. Dentro de un contenedor viaja con todo lo que necesita y funciona igual en los tres." pie="El contenedor lleva dentro lo que la aplicación necesita." >}}

## Resumen

- La **cascada** planifica todo al principio y entrega al final; es previsible pero rígida.
- Las metodologías **ágiles** (Scrum, Kanban) entregan en ciclos cortos y se adaptan al cambio.
- **DevOps** une desarrollo y operaciones con una cultura común y mucha automatización, y se mide con las **métricas DORA**.
- La **CI** integra y prueba cada cambio; la **CD** lo deja listo para producción o lo despliega solo.
- La **imagen de contenedor** es el artefacto que recorre el flujo sin cambiar.

## Autoevaluación

{{< quiz >}}
- q: "En un proyecto en cascada, ¿cuándo suele descubrirse que un requisito estaba mal entendido?"
  options: ["En el análisis", "En el diseño", "En las pruebas o en la entrega, cuando corregirlo es más caro", "Nunca, porque los documentos se aprueban"]
  answer: 2
  explain: "Las pruebas y la validación del cliente llegan al final del proceso, cuando ya se ha diseñado y programado sobre el requisito equivocado."
- q: "¿Quién ordena el *product backlog* en Scrum?"
  options: ["El Scrum Master", "El Product Owner", "El jefe de proyecto", "Los desarrolladores por votación"]
  answer: 1
  explain: "El Product Owner representa al cliente y ordena el backlog según el valor de cada elemento."
- q: "Un equipo de sistemas recibe incidencias imprevisibles todos los días. ¿Qué metodología encaja mejor?"
  options: ["Cascada", "Scrum con sprints de un mes", "Kanban con límite de trabajo en curso", "Modelo en V"]
  answer: 2
  explain: "Kanban gestiona un flujo continuo de trabajo sin compromisos de sprint, ideal para trabajo que llega de forma imprevisible."
- q: "¿Qué diferencia la entrega continua del despliegue continuo?"
  options: ["La entrega continua no ejecuta pruebas", "En la entrega continua el paso a producción lo aprueba una persona", "El despliegue continuo solo sirve para contenedores", "No hay diferencia"]
  answer: 1
  explain: "En ambos casos todo está automatizado y probado; la entrega continua deja el último paso en manos de una aprobación manual."
- q: "¿Cuáles de estas métricas DORA miden la estabilidad?"
  options: ["Frecuencia de despliegue y tiempo de espera", "Tasa de fallos en los cambios y tiempo de recuperación", "Número de líneas y número de commits", "Horas trabajadas y tareas cerradas"]
  answer: 1
  explain: "Frecuencia y tiempo de espera miden velocidad; tasa de fallos y tiempo de recuperación miden estabilidad."
- q: "En un flujo CI/CD con contenedores, ¿qué cambia entre el entorno de revisión y el de producción?"
  options: ["Se vuelve a construir la imagen", "Solo la configuración: variables y secretos", "El Dockerfile", "El código fuente"]
  answer: 1
  explain: "Se despliega exactamente la misma imagen; lo que cambia de un entorno a otro es la configuración que recibe."
{{< /quiz >}}

## Vídeos y recursos para aprender desde cero

{{< recurso tipo="Vídeo" titulo="¿Qué es DevOps?" autor="Pelado Nerd · YouTube (español)" url="https://www.youtube.com/results?search_query=pelado+nerd+que+es+devops" desc="Introducción amena a la cultura DevOps y a sus herramientas." >}}
{{< recurso tipo="Vídeo" titulo="Scrum en 10 minutos" autor="YouTube (español)" url="https://www.youtube.com/results?search_query=scrum+en+10+minutos+espa%C3%B1ol" desc="Roles, eventos y artefactos de Scrum, explicados con ejemplos." >}}
{{< recurso tipo="Docs" titulo="La Guía de Scrum (en español)" autor="Ken Schwaber y Jeff Sutherland" url="https://scrumguides.org/download.html" desc="El documento oficial y breve que define Scrum." >}}
{{< recurso tipo="Docs" titulo="Capacidades DevOps de DORA" autor="DORA · dora.dev" url="https://dora.dev/" desc="Las métricas y las prácticas que distinguen a los equipos de alto rendimiento." >}}

> Los enlaces de vídeo abren una búsqueda en YouTube: elige el resultado más reciente y claro.

> [!TIP]
> **Ponte a prueba.** ¿Has terminado la unidad? Intenta ganar la medalla en el [juego](/ud01-metodologias/ud01-juego/): quiz, parejas y caza de errores.

## Referencias

- Manifiesto por el Desarrollo Ágil de Software: <https://agilemanifesto.org/iso/es/manifesto.html>
- Schwaber, K. y Sutherland, J. *La Guía de Scrum* (2020).
- Kim, G., Humble, J., Debois, P. y Willis, J. *The DevOps Handbook*, 2.ª ed. IT Revolution, 2021.
- Forsgren, N., Humble, J. y Kim, G. *Accelerate*. IT Revolution, 2018.
- Documentación de GitHub Projects: <https://docs.github.com/es/issues/planning-and-tracking-with-projects>
