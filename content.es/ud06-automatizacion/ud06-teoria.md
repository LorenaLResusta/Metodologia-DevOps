---
title: "UD06 · Teoría"
weight: 1
bookToc: true
---

# UD06 · Automatización, configuración y operación

## Resumen del tema

Un servidor configurado a mano empieza a **desviarse** del resto el primer día: un paquete actualizado aquí, un fichero editado allá. Las herramientas de **gestión de la configuración** como Ansible describen cómo debe estar cada servidor y lo dejan así cada vez que se ejecutan. Con eso como base se automatiza el **mantenimiento** (actualizaciones, despliegues), se imponen **límites** a los contenedores, se **miden** el rendimiento y la capacidad, y se programan **acciones automáticas** ante los errores.

{{< ra "RA7:a,b,c,d,e,f,g" >}}

> [!TIP]
> **Desde cero.** Ansible es como una **lista de comprobación de un piloto**: «tren de aterrizaje bajado, flaps a 15°». No dice «baja el tren»: dice cómo debe **estar**. Si ya está bajado, no hace nada. Por eso puedes repasarla cuantas veces quieras sin romper nada.

### Objetivos de aprendizaje

- Instalar software de automatización y gestionar paquetes, configuración y dependencias con Ansible.
- Crear flujos de mantenimiento y despliegue de la configuración y verificar sus resultados.
- Aplicar límites de consumo, reglas de seguridad y niveles de servicio a los contenedores.
- Recoger métricas para informes de rendimiento y planificación de la capacidad.
- Documentar los despliegues y las imágenes, e incorporar acciones automáticas ante errores.

---

## 1. Gestión de la configuración

| Herramienta | Modelo | Lenguaje | Agente en los servidores |
|---|---|---|---|
| **Ansible** | *Push*: el nodo de control se conecta y aplica | YAML | No: solo SSH y Python |
| **Puppet** | *Pull*: cada servidor pide su configuración | DSL propio | Sí |
| **Chef** | *Pull* | Ruby | Sí |
| **Salt** | *Push* y *pull* | YAML | Normalmente sí |

**OpenTofu y Ansible se complementan**: OpenTofu crea la infraestructura (máquinas, redes, contenedores) y Ansible configura lo que hay **dentro** de los servidores (paquetes, ficheros, servicios, usuarios). En este módulo, Ansible prepara `rev` y `prod` y OpenTofu despliega MiTienda sobre ellos.

## 2. Ansible

### 2.1 Piezas

| Pieza | Qué es | Ejemplo |
|---|---|---|
| **Nodo de control** | Donde se instala Ansible y se ejecuta | `ctl` |
| **Inventario** | Lista de servidores agrupados | `inventario.yml` con el grupo `servidores_docker` |
| **Módulo** | Unidad de trabajo idempotente | `apt`, `copy`, `template`, `service`, `user`, `community.docker.docker_container` |
| **Tarea** | Una llamada a un módulo con un nombre | «Docker arrancado y habilitado» |
| ***Playbook*** | Fichero YAML con *plays*: qué tareas en qué servidores | `servidores.yml` |
| **Rol** | Paquete reutilizable de tareas, plantillas, variables y *handlers* | `roles/docker` |
| ***Handler*** | Tarea que solo se ejecuta si otra ha cambiado algo | Reiniciar Docker si cambia `daemon.json` |
| **Hechos** (*facts*) | Datos que Ansible descubre de cada servidor | Distribución, arquitectura, memoria |
| **Colección** | Conjunto de módulos y roles distribuidos juntos | `community.docker`, `community.general` |

### 2.2 Un *playbook*

```yaml
- name: Configuración base y Docker
  hosts: servidores_docker
  become: true                  # sudo
  tasks:
    - name: Paquetes básicos instalados
      ansible.builtin.apt:
        name: [curl, jq, htop]
        state: present
        update_cache: true

    - name: Configuración del demonio
      ansible.builtin.template:
        src: daemon.json.j2
        dest: /etc/docker/daemon.json
        mode: "0644"
      notify: Reiniciar Docker

  handlers:
    - name: Reiniciar Docker
      ansible.builtin.service:
        name: docker
        state: restarted
```

Al ejecutarlo, cada tarea termina en uno de estos estados:

| Estado | Significado |
|---|---|
| `ok` | Ya estaba como se pedía: no se ha tocado nada |
| `changed` | Se ha cambiado algo para dejarlo como se pedía |
| `failed` | Error; Ansible se detiene en ese servidor |
| `skipping` | No se cumplía la condición `when` |

### 2.3 Idempotencia y modo comprobación

Un *playbook* bien escrito es **idempotente**: la segunda ejecución da `changed=0`. Para lograrlo:

- Usa **módulos** en lugar de `command` o `shell` siempre que exista uno.
- Si no hay más remedio que usar `command`, indica con `creates`, `changed_when` o `failed_when` cuándo cambia algo.
- Ejecuta con `--check --diff` para ver **qué cambiaría** sin cambiarlo: es el `tofu plan` de Ansible.

{{< ilustra id="ud06-idempotencia" alt="Un playbook dice que nginx tiene que estar instalado. La primera vez no está: lo instala, changed. La segunda vez ya está: no hace nada, ok. El resultado es el mismo." pie="Repetirlo no estropea nada: solo hace lo que falta." >}}

## 3. Paquetes, configuración y dependencias

| Qué se gestiona | Cómo | Módulo |
|---|---|---|
| **Paquetes del sistema** | Desde repositorios firmados, con versión cuando importa | `apt`, `apt_repository`, `get_url` (clave del repositorio) |
| **Actualizaciones de seguridad** | Automáticas (`unattended-upgrades`) y revisadas | `copy` de su configuración |
| **Ficheros de configuración** | Plantillas con variables por grupo o servidor | `template` (Jinja2) |
| **Servicios** | Arrancados y habilitados | `service`, `systemd_service` |
| **Usuarios y permisos** | Usuarios, grupos, claves SSH | `user`, `authorized_key` |
| **Dependencias de Ansible** | Colecciones con versión fija | `requirements.yml` + `ansible-galaxy collection install -r` |
| **Dependencias de la aplicación** | Dentro de la imagen, no en el servidor | `requirements.txt` y `Dockerfile` |

> [!NOTE]
> Con contenedores, el servidor necesita **muy poco**: el sistema base, Docker y los exportadores de métricas. Las dependencias de la aplicación viajan **dentro de la imagen**. Cuanto menos se instala en el servidor, menos hay que mantener.

## 4. Flujos de mantenimiento y despliegue

La configuración también se despliega con un flujo, igual que la infraestructura:

```mermaid
flowchart LR
    A[PR que cambia ansible/] --> B[ansible-lint<br/>--syntax-check]
    B --> C[fusión en main]
    C --> D[--check --diff<br/>en revisión]
    D --> E[aplicar en revisión<br/>y verificar]
    E --> F{aprobación}
    F --> G[aplicar en producción<br/>y verificar]
    H[programado<br/>cada semana] --> I[actualizar.yml<br/>serial: 1]
```

- **Despliegue de la configuración**: cada cambio en `ansible/` se valida en el PR y se aplica primero en revisión y después, con aprobación, en producción.
- **Mantenimiento programado**: un flujo semanal actualiza paquetes **servidor a servidor** (`serial: 1`) y comprueba que la tienda responde tras cada uno; si falla en revisión, no toca producción.
- **Verificación**: cada flujo termina comprobando el resultado (estado del servicio, `/api/salud`, segunda ejecución con `changed=0`).

## 5. Reglas de seguridad, niveles de servicio y consumo

### 5.1 Límites de consumo

Sin límites, un contenedor con una fuga de memoria se come el servidor entero y tira a todos los demás.

| Límite | Docker | OpenTofu (`docker_container`) | Efecto |
|---|---|---|---|
| Memoria | `--memory 256m` | `memory = 256` | Si lo supera, el núcleo lo mata (*OOM kill*) |
| CPU | `--cpus 0.5` | `cpu_shares` / `cpu_set` | Se le limita el tiempo de CPU |
| Procesos | `--pids-limit 100` | (en `docker run` y Compose) | Evita bombas de procesos |
| Registros | `--log-opt max-size=10m` | `log_opts` | Evita llenar el disco de registros |

### 5.2 Reglas de seguridad

| Regla | Cómo | Por qué |
|---|---|---|
| Usuario sin privilegios | `USER 10001` en la imagen | Un fallo en la app no da `root` |
| Sin nuevos privilegios | `no-new-privileges` en el demonio o `--security-opt` | Bloquea escaladas con binarios `setuid` |
| Capacidades mínimas | `--cap-drop ALL` y añadir solo las necesarias | Menos poder dentro del contenedor |
| Sistema de archivos de solo lectura | `--read-only` + `tmpfs` para lo temporal | No se pueden modificar los binarios |
| Redes separadas | Red de datos `internal` | La base de datos no sale a Internet |
| Sin contenedores privilegiados | Evitar `--privileged` salvo excepciones justificadas (cAdvisor) | Un contenedor privilegiado es casi `root` en el anfitrión |

### 5.3 Niveles de servicio

| Término | Qué es | Ejemplo para MiTienda |
|---|---|---|
| **SLI** (indicador) | Una métrica que se mide | Porcentaje de peticiones a `/api/` que responden con éxito en menos de 300 ms |
| **SLO** (objetivo) | El valor que el equipo se compromete a cumplir | 99,5 % al mes |
| **SLA** (acuerdo) | El compromiso con el cliente, con consecuencias | 99 % al mes, con descuento si no se cumple |
| **Presupuesto de errores** | Lo que se puede fallar sin incumplir el SLO | 0,5 % de 30 días ≈ 3,6 horas al mes |

Los límites y las reglas de seguridad son las **condiciones** en las que se ejecuta el contenedor; los niveles de servicio dicen **cómo de bien** debe hacerlo. Si el presupuesto de errores se agota, se congelan los cambios nuevos y se dedica el esfuerzo a la estabilidad.

## 6. Métricas, rendimiento y capacidad

### 6.1 La pila de monitorización

```mermaid
flowchart LR
    N[node_exporter<br/>servidor] --> P[(Prometheus<br/>series temporales)]
    C[cAdvisor<br/>contenedores] --> P
    D[Docker<br/>metrics-addr] --> P
    P --> G[Grafana<br/>paneles e informes]
    P --> A[Alertmanager<br/>avisos y acciones]
```

- **Prometheus** recoge métricas cada pocos segundos (*scrape*) de **exportadores** y las guarda como series temporales. Se consultan con **PromQL**.
- **node_exporter**: CPU, memoria, disco y red del servidor.
- **cAdvisor**: consumo de cada contenedor.
- **Grafana**: paneles visuales e informes.
- **Alertmanager**: agrupa las alertas y las envía (correo, chat, *webhook*).

### 6.2 Métricas para el informe de rendimiento

Para cada recurso conviene mirar tres cosas (método **USE**): **utilización**, **saturación** y **errores**. Y para cada servicio, el método **RED**: **tasa** de peticiones, **errores** y **duración**.

```text
# CPU usada por cada contenedor de la API (núcleos)
sum by (name) (rate(container_cpu_usage_seconds_total{name=~".*-api-.*"}[5m]))

# Memoria usada frente al límite (%)
100 * container_memory_working_set_bytes{name=~".*-api-.*"}
    / container_spec_memory_limit_bytes{name=~".*-api-.*"}

# Disco libre en cada servidor (%)
100 * node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"}
```

### 6.3 Planificación de la capacidad

Con las métricas de varias semanas se responde: ¿cuánto margen queda? ¿cuándo se acabará el disco? ¿cuántas réplicas hacen falta en rebajas? `predict_linear` de PromQL proyecta una tendencia:

```text
# ¿Se llenará el disco en los próximos 7 días?
predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 7 * 24 * 3600) < 0
```

Una regla práctica: **ningún recurso por encima del 70 % de forma sostenida**; si se supera, se amplía o se añaden réplicas antes del siguiente pico.

{{< ilustra id="ud06-capacidad" alt="El uso del disco sube mes a mes. La línea de tendencia dice cuándo llegará al 80 por ciento, el umbral de aviso, y cuándo se llenará. Hay que ampliar antes del aviso." pie="La tendencia dice cuánto tiempo queda para actuar." >}}

## 7. Documentar los despliegues y las imágenes

La documentación **vive en el repositorio**, junto al código que describe, y se actualiza en el mismo PR que el cambio:

| Documento | Contenido |
|---|---|
| `docs/operacion.md` | Cómo se despliega cada entorno, cómo se verifica, cómo se vuelve atrás, qué alertas existen y qué hacer con cada una (*runbook*) |
| `docs/imagenes.md` | Catálogo de imágenes: nombre, base, usuario, puertos, variables, etiquetas publicadas y política de versiones |
| Etiquetas OCI en el `Dockerfile` | `org.opencontainers.image.source`, `.version`, `.revision`, `.description` |
| Historial de despliegues | **Deployments** de GitHub: qué versión está en cada entorno y quién la aprobó |
| Registro de cambios | `CHANGELOG.md` o notas de versión de las etiquetas |

## 8. Acciones automáticas ante errores

Lo ideal es que el sistema **se repare solo** de los fallos conocidos y avise a una persona solo cuando no puede:

| Nivel | Mecanismo | Ejemplo |
|---|---|---|
| **Contenedor** | Política de reinicio + *healthcheck* | `restart: unless-stopped` arranca de nuevo un proceso que muere |
| **Orquestador** | Sondas y réplicas | Kubernetes sustituye un Pod que no supera la sonda (lo verás en [Despliegue](https://lorenalresusta.github.io/Despliegue-Contenedores/)) |
| **Monitorización** | Alerta que dispara una acción | Alertmanager llama a un *webhook* que ejecuta un *playbook* de reparación |
| **Flujo de despliegue** | Verificación y vuelta atrás | Si `/api/salud` falla tras desplegar, se vuelve a la versión anterior |

Reglas para que la automatización no empeore las cosas:

- **Recoger evidencias antes de actuar** (registros, estado), para poder analizar el fallo después.
- **Limitar los reintentos**: si la reparación no funciona dos veces seguidas, se para y se avisa a una persona.
- **Registrar cada acción** automática con fecha y resultado.
- Revisar cada incidente en una **reunión sin culpables** (*postmortem*) y convertir lo aprendido en una nueva automatización o una mejora.

## Resumen

- **Ansible** configura servidores por SSH, sin agentes, con *playbooks* y roles **idempotentes**; `--check --diff` muestra qué cambiaría.
- Gestiona **paquetes, configuración, servicios, usuarios y dependencias**; la aplicación lleva las suyas dentro de la imagen.
- La configuración se despliega con **flujos** (validar, revisión, aprobación, producción) y el **mantenimiento** se programa servidor a servidor.
- **Límites** (memoria, CPU, procesos, registros), **reglas de seguridad** y **niveles de servicio** (SLI, SLO, SLA).
- **Prometheus, exportadores y Grafana** dan las métricas para los informes de rendimiento y capacidad.
- Se **documenta** en el repositorio y se **automatiza la reacción** ante errores conocidos.

## Autoevaluación

{{< quiz >}}
- q: "Ejecutas el mismo playbook dos veces seguidas. ¿Qué indica que está bien escrito?"
  options: ["Que la segunda vez da changed=0", "Que tarda lo mismo", "Que la segunda vez falla", "Que reinicia los servidores"]
  answer: 0
  explain: "Un playbook idempotente no cambia nada si el sistema ya está en el estado descrito."
- q: "¿Para qué sirve un handler?"
  options: ["Para ejecutar tareas en paralelo", "Para ejecutar una acción solo si otra tarea ha cambiado algo", "Para guardar secretos", "Para conectar por SSH"]
  answer: 1
  explain: "Por ejemplo, reiniciar Docker solo cuando ha cambiado su fichero de configuración."
- q: "¿Qué hace `serial: 1` en el playbook de actualización?"
  options: ["Actualiza todos a la vez", "Actualiza los servidores de uno en uno, de modo que un fallo no afecta a todos", "Numera las tareas", "Desactiva los handlers"]
  answer: 1
  explain: "Si la actualización falla en el primer servidor, Ansible se detiene antes de tocar el siguiente."
- q: "Un contenedor supera su límite de memoria. ¿Qué ocurre?"
  options: ["Se amplía el límite", "El núcleo mata el proceso (OOM) y la política de reinicio lo vuelve a arrancar", "Se pausa", "Usa el disco como memoria sin límite"]
  answer: 1
  explain: "El límite se aplica con cgroups: al superarlo actúa el OOM killer."
- q: "El SLO es 99,5 % mensual. ¿Qué es el presupuesto de errores?"
  options: ["El dinero para reparar fallos", "El 0,5 % del tiempo (unas 3,6 horas al mes) que se puede fallar sin incumplir el objetivo", "El número de alertas permitidas", "El coste de la monitorización"]
  answer: 1
  explain: "Es el margen de fallo que permite el objetivo; si se agota, se prioriza la estabilidad."
- q: "¿Qué debe hacer una acción automática de reparación ANTES de reiniciar un servicio?"
  options: ["Nada", "Guardar los registros y el estado para analizar el fallo después", "Borrar los registros", "Desactivar las alertas"]
  answer: 1
  explain: "Si reinicias sin guardar evidencias, pierdes la información para encontrar la causa."
{{< /quiz >}}

## Vídeos y recursos para aprender desde cero

{{< recurso tipo="Vídeo" titulo="Ansible desde cero" autor="Pelado Nerd · YouTube (español)" url="https://www.youtube.com/results?search_query=pelado+nerd+ansible" desc="Inventarios, playbooks y roles con ejemplos." >}}
{{< recurso tipo="Docs" titulo="Primeros pasos con Ansible" autor="Ansible Docs" url="https://docs.ansible.com/ansible/latest/getting_started/index.html" desc="Instalación, inventario y primer playbook." >}}
{{< recurso tipo="Docs" titulo="Primeros pasos con Prometheus" autor="Prometheus" url="https://prometheus.io/docs/prometheus/latest/getting_started/" desc="Configurar un scrape y consultar con PromQL." >}}
{{< recurso tipo="Libro" titulo="Site Reliability Engineering" autor="Google (gratuito en línea)" url="https://sre.google/sre-book/table-of-contents/" desc="Capítulos de SLO, presupuestos de errores y postmortems sin culpables." >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado la unidad? Intenta ganar la medalla en el [juego](/ud06-automatizacion/ud06-juego/): quiz, parejas y caza de errores.

## Referencias

- Documentación de Ansible: <https://docs.ansible.com/>
- Colección `community.docker`: <https://docs.ansible.com/ansible/latest/collections/community/docker/>
- Prometheus. *Alerting rules* y *Querying basics*.
- Beyer, B. et al. *Site Reliability Engineering*. O'Reilly, 2016.
