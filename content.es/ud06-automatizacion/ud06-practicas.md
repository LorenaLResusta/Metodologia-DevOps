---
title: "UD06 · Prácticas"
weight: 2
bookToc: true
---

# UD06 · Prácticas

{{< ra "RA7:a,b,c,d,e,f,g" >}}

Última unidad: los servidores se configuran solos, los contenedores tienen límites, todo se mide y, cuando la API se cae, el sistema la levanta y deja constancia. Terminas con el proyecto final de MiTienda documentado y defendido.

| Práctica | Tipo | Nivel | Horas | CE principales |
|---|---|---|--:|---|
| [6.1 Ansible desde cero](#práctica-61--ansible-desde-cero) | Guiada | ●○○ | 1,5 | RA7: a |
| [6.2 Servidores Docker con roles y un flujo de mantenimiento](#práctica-62--servidores-docker-con-roles-y-un-flujo-de-mantenimiento) | Guiada | ●●○ | 2 | RA7: a, b, c |
| [6.3 Límites, seguridad y niveles de servicio](#práctica-63--límites-seguridad-y-niveles-de-servicio) | Guiada | ●●○ | 1,5 | RA7: d |
| [6.4 Métricas, paneles e informe de capacidad](#práctica-64--métricas-paneles-e-informe-de-capacidad) | Guiada | ●●○ | 2 | RA7: e |
| [6.5 Acciones automáticas ante errores](#práctica-65--acciones-automáticas-ante-errores) | Guiada | ●●● | 1 | RA7: g |
| [Proyecto final · MiTienda lista para operar](#proyecto-final--mitienda-lista-para-operar) | Proyecto | ●●● | 0,5 + defensa | RA7: f y todos |
| **Total** | | | **8,5 h** | |

## Preparación

En `ctl`, Ansible (`sudo apt install ansible`, que incluye las colecciones `community.general` y `community.docker`) y Docker. Los dos entornos de MiTienda de la UD05 en marcha.

```bash
ansible --version | head -1
ansible-galaxy collection list | grep -E "community\.(docker|general)"
mkdir -p ~/devops/ud06
```

---

## Práctica 6.1 · Ansible desde cero

{{< practica num="6.1" tipo="Guiada" duracion="1,5 h" nivel="1" ra="RA7: a" entorno="Ansible · Debian 13" entrega="no" >}}

#### Objetivo

Instalar y configurar Ansible, escribir un inventario y gestionar paquetes en varios servidores a la vez.

#### Contexto

Luis tiene que instalar `jq` y `htop` en los dos servidores. Hoy son dos; el año que viene serán veinte.

#### Desarrollo

{{% steps %}}

1. **Configuración e inventario.** En el repositorio `mitienda`, crea la carpeta `ansible/` con estos dos ficheros:

    {{< descarga "recursos/mitienda/ansible/ansible.cfg" >}}
    {{< descarga "recursos/mitienda/ansible/inventario.yml" >}}

    ```bash
    cd ~/devops/ud04/mitienda/ansible
    ansible-inventory --graph
    ```

2. **Primer contacto.** El módulo `ping` comprueba SSH y Python, no la red:

    ```bash
    ansible servidores_docker -m ansible.builtin.ping
    ```

3. **Órdenes sueltas** (*ad hoc*) para explorar:

    ```bash
    ansible servidores_docker -m ansible.builtin.command -a "uptime"
    ansible servidores_docker -m ansible.builtin.setup -a "filter=ansible_distribution*"
    ansible prod -m ansible.builtin.setup -a "filter=ansible_memtotal_mb"
    ```

4. **Gestionar paquetes.** Primero en modo comprobación, después de verdad. Fíjate en el color y en `changed`:

    ```bash
    ansible servidores_docker -b -K -m ansible.builtin.apt -a "name=jq,htop state=present update_cache=true" --check
    ansible servidores_docker -b -K -m ansible.builtin.apt -a "name=jq,htop state=present update_cache=true"
    ansible servidores_docker -b -K -m ansible.builtin.apt -a "name=jq,htop state=present"     # ahora: ok, sin cambios
    ```

    > [!TIP]
    > Para no escribir la contraseña de `sudo` con `-K`, permite a `devops` usar `sudo` sin contraseña en los servidores del laboratorio (`/etc/sudoers.d/devops` con `devops ALL=(ALL) NOPASSWD:ALL`). En producción real se restringe a las órdenes necesarias.

5. **Quitar un paquete** con `state=absent` y comprobar el resultado con `dpkg -l`.

6. **Tu primer *playbook*.** Crea `paquetes.yml`:

    ```yaml
    - name: Herramientas de diagnóstico
      hosts: servidores_docker
      become: true
      tasks:
        - name: Paquetes de diagnóstico instalados
          ansible.builtin.apt:
            name: [jq, htop, ncdu, tcpdump]
            state: present
            update_cache: true
            cache_valid_time: 3600
    ```

    ```bash
    ansible-playbook paquetes.yml --check --diff
    ansible-playbook paquetes.yml
    ansible-playbook paquetes.yml      # changed=0
    ```

{{% /steps %}}

#### Comprobación

- [ ] `ansible servidores_docker -m ping` responde `pong` en los dos servidores.
- [ ] La tercera ejecución del *playbook* muestra `changed=0` en los dos.
- [ ] Sabes explicar la diferencia entre `--check` y una ejecución normal.

#### Errores habituales

- **`UNREACHABLE … Permission denied`.** Falta tu clave en el servidor o `remote_user` no es `devops`.
- **`Missing sudo password`.** Usa `-K` o configura `sudo` sin contraseña.
- **`Could not get lock /var/lib/dpkg/lock`.** `unattended-upgrades` está trabajando: espera un minuto.

#### Ampliación

Usa `ansible-doc ansible.builtin.apt` para averiguar cómo instalar una **versión concreta** de un paquete y cómo **retenerla** para que no se actualice.

---

## Práctica 6.2 · Servidores Docker con roles y un flujo de mantenimiento

{{< practica num="6.2" tipo="Guiada" duracion="2 h" nivel="2" ra="RA7: a, b, c" entorno="Ansible · roles · GitHub Actions" entrega="no" >}}

#### Objetivo

Organizar la configuración en roles reutilizables, desplegarla con un flujo de trabajo y programar el mantenimiento, verificando que cada flujo produce el resultado esperado.

#### Contexto

Los servidores se instalaron a mano en la guía de entorno. Ahora su configuración pasará a ser código: si mañana hay que montar un tercer servidor, bastará con añadirlo al inventario.

#### Desarrollo

{{% steps %}}

1. **Los roles.** Copia en `ansible/` el *playbook* y los tres roles:

    {{< descarga "recursos/mitienda/ansible/servidores.yml" >}}
    {{< descarga "recursos/mitienda/ansible/roles/base/defaults/main.yml" >}}
    {{< descarga "recursos/mitienda/ansible/roles/base/tasks/main.yml" >}}
    {{< descarga "recursos/mitienda/ansible/roles/docker/defaults/main.yml" >}}
    {{< descarga "recursos/mitienda/ansible/roles/docker/tasks/main.yml" >}}
    {{< descarga "recursos/mitienda/ansible/roles/docker/handlers/main.yml" >}}
    {{< descarga "recursos/mitienda/ansible/roles/docker/templates/daemon.json.j2" >}}
    {{< descarga "recursos/mitienda/ansible/roles/exportadores/tasks/main.yml" >}}

    Respeta la estructura de carpetas: Ansible busca `tasks/main.yml`, `handlers/main.yml`, `defaults/main.yml` y `templates/` dentro de cada rol.

2. **Lee antes de ejecutar.** ¿Qué tarea avisa al *handler*? ¿Qué hace `no-new-privileges` en `daemon.json`? ¿Por qué el repositorio de Docker se añade con su clave en `/etc/apt/keyrings`?

3. **Comprobar y aplicar en revisión.**

    ```bash
    ansible-lint servidores.yml || true       # pipx install ansible-lint, si no lo tienes
    ansible-playbook servidores.yml --limit rev --check --diff
    ansible-playbook servidores.yml --limit rev
    ```

    Como Docker ya estaba instalado, verás `changed` solo en lo nuevo: `daemon.json` (y el reinicio de Docker), los exportadores y las actualizaciones automáticas. Gracias a `live-restore`, los contenedores de MiTienda **siguen en marcha** durante el reinicio del demonio:

    ```bash
    curl -s http://rev:8080/api/salud
    ```

4. **Idempotencia.** Repite la ejecución: `changed=0`. Si alguna tarea sale siempre como `changed`, corrígela.

5. **Producción.** `ansible-playbook servidores.yml --limit prod`.

6. **Un servidor desconfigurado.** Simula que alguien ha tocado a mano un servidor y deja que Ansible lo corrija:

    ```bash
    ssh prod 'echo "{}" | sudo tee /etc/docker/daemon.json && sudo systemctl restart docker'
    ansible-playbook servidores.yml --limit prod --check --diff     # muestra la diferencia
    ansible-playbook servidores.yml --limit prod
    ```

7. **Flujo de despliegue de la configuración.** Crea `.github/workflows/configuracion.yml`, que usa el ejecutor de `ctl`:

    ```yaml
    name: configuracion
    on:
      push:
        branches: [main]
        paths: ["ansible/**"]
      schedule:
        - cron: "0 4 * * 1"          # mantenimiento: lunes a las 04:00 UTC
      workflow_dispatch:
    permissions:
      contents: read
    concurrency:
      group: configuracion
    jobs:
      revision:
        runs-on: [self-hosted, laboratorio]
        environment: revision
        defaults:
          run:
            working-directory: ansible
        steps:
          - uses: actions/checkout@v5
          - run: ansible-playbook servidores.yml --syntax-check
          - run: ansible-playbook servidores.yml --limit rev
          - name: Verificar idempotencia
            run: ansible-playbook servidores.yml --limit rev | tee salida.txt && grep -q "changed=0" salida.txt
          - name: Mantenimiento programado
            if: github.event_name == 'schedule'
            run: ansible-playbook actualizar.yml --limit rev
      produccion:
        needs: revision
        runs-on: [self-hosted, laboratorio]
        environment: produccion
        defaults:
          run:
            working-directory: ansible
        steps:
          - uses: actions/checkout@v5
          - run: ansible-playbook servidores.yml --limit prod
          - name: Mantenimiento programado
            if: github.event_name == 'schedule'
            run: ansible-playbook actualizar.yml --limit prod
    ```

    Y el *playbook* de mantenimiento, que actualiza de uno en uno y comprueba la tienda tras cada servidor:

    {{< descarga "recursos/mitienda/ansible/actualizar.yml" >}}

8. **Ejecútalo a mano** (`gh workflow run configuracion`) y aprueba la parte de producción. Comprueba en los registros que la verificación de idempotencia pasa.

{{% /steps %}}

#### Comprobación

- [ ] La segunda ejecución de `servidores.yml` da `changed=0` en los dos servidores.
- [ ] El `daemon.json` alterado a mano vuelve a su contenido tras ejecutar el *playbook*.
- [ ] La tienda sigue respondiendo durante el reinicio de Docker.
- [ ] El flujo `configuracion` termina en verde con su paso de idempotencia.

#### Errores habituales

- **`couldn't resolve module/action 'community.docker.docker_container'`.** Falta la colección: `ansible-galaxy collection install community.docker`.
- **Docker no arranca tras aplicar la plantilla.** Error de sintaxis en `daemon.json`: `ssh rev sudo dockerd --validate --config-file /etc/docker/daemon.json`.
- **El flujo no encuentra `ansible-playbook`.** Instálalo con `apt` (para todos los usuarios), no con `pipx` del usuario `devops`.

#### Ampliación

Crea un `requirements.yml` con las colecciones y sus versiones, e instálalas en el flujo con `ansible-galaxy collection install -r requirements.yml`.

---

## Práctica 6.3 · Límites, seguridad y niveles de servicio

{{< practica num="6.3" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA7: d" entorno="OpenTofu · Docker · ApacheBench" entrega="no" >}}

#### Objetivo

Aplicar límites de consumo y reglas de seguridad a los contenedores de MiTienda, y definir y medir sus niveles de servicio.

#### Contexto

En las rebajas del año pasado, un error en la API llenó la memoria del servidor y se llevó por delante la base de datos. Además, la dueña quiere saber «cómo de rápida» es la tienda.

#### Desarrollo

{{% steps %}}

1. **Endurecer la API.** En `infra/modulos/mitienda/main.tf`, añade al recurso `docker_container.api`:

    ```hcl
      memory_swap = var.memoria_api_mb      # sin swap extra: el límite es real
      read_only   = true                    # el código no se puede modificar
      tmpfs = {
        "/tmp" = "rw,noexec,nosuid,size=16m"
      }
      capabilities {
        drop = ["ALL"]
      }
      security_opts = ["no-new-privileges:true"]
      log_opts = {
        "max-size" = "10m"
        "max-file" = "3"
      }
    ```

    Aplica en revisión con un PR (el flujo `entornos` lo desplegará) y comprueba:

    ```bash
    ssh rev docker inspect revision-api-1 --format \
      'RO={{.HostConfig.ReadonlyRootfs}} CAP={{.HostConfig.CapDrop}} MEM={{.HostConfig.Memory}} SEC={{.HostConfig.SecurityOpt}}'
    curl -s http://rev:8080/api/salud
    ```

2. **Prueba las reglas.**

    ```bash
    ssh rev docker exec revision-api-1 touch /app/hackeado          # Read-only file system
    ssh rev docker exec revision-api-1 id                            # uid=10001, no root
    ssh rev docker exec revision-api-1 \
      python -c "b = bytearray(600 * 1024 * 1024)"                   # Killed: supera el límite
    ssh rev docker stats --no-stream --filter label=entorno=revision
    ```

3. **Límites en los demás servicios.** Decide y aplica un límite de memoria razonable para `db`, `cache` y `web` a partir de lo que muestra `docker stats` (consumo actual más un margen). Anota tu razonamiento.

4. **Define los niveles de servicio** de MiTienda en `docs/operacion.md`:

    | SLI | SLO |
    |---|---|
    | Disponibilidad de `/api/salud` (comprobaciones correctas / totales) | 99,5 % mensual |
    | Latencia de `/api/productos` (percentil 95) | < 300 ms |
    | Tasa de errores 5xx | < 1 % |

    Calcula el **presupuesto de errores** mensual en minutos.

5. **Mide con carga.** Desde `ctl`:

    ```bash
    sudo apt install -y apache2-utils
    ab -n 2000 -c 20 http://rev:8080/api/productos | grep -E "Requests per second|Failed|95%|99%"
    ab -n 2000 -c 20 http://prod:8080/api/productos | grep -E "Requests per second|Failed|95%|99%"
    ```

    ¿Se cumple el SLO de latencia? ¿Hay diferencia entre revisión (1 réplica) y producción (2 réplicas)?

{{% /steps %}}

#### Comprobación

- [ ] La API no puede escribir en su sistema de archivos, no tiene capacidades y su memoria está limitada.
- [ ] El proceso que intenta reservar 600 MB muere y la API sigue respondiendo.
- [ ] Todos los contenedores de MiTienda tienen límite de memoria.
- [ ] `docs/operacion.md` tiene los SLI, los SLO, el presupuesto de errores y los resultados de la prueba de carga.

#### Errores habituales

- **La API no arranca con `read_only`.** gunicorn necesita escribir en `/tmp`: revisa el `tmpfs`.
- **`ab` muestra muchos `Failed requests`.** Con respuestas de longitud variable, `ab` cuenta como fallo la diferencia de longitud; mira la línea `Non-2xx responses`, que es la que importa.

#### Ampliación

Añade un **límite de CPU** a la API y repite la prueba de carga. ¿Cuánto empeora la latencia? Es un dato para el informe de capacidad.

---

## Práctica 6.4 · Métricas, paneles e informe de capacidad

{{< practica num="6.4" tipo="Guiada" duracion="2 h" nivel="2" ra="RA7: e" entorno="Prometheus · node_exporter · cAdvisor · Grafana" entrega="no" >}}

#### Objetivo

Recoger métricas de los servidores y de los contenedores, construir un panel y elaborar un informe de rendimiento y planificación de la capacidad.

#### Contexto

La dueña pregunta si los servidores aguantarán la campaña de Navidad, con el triple de visitas. Hay que contestar con datos.

#### Desarrollo

{{% steps %}}

1. **Exportadores.** Ya los instaló el rol `exportadores` en la práctica 6.2. Compruébalo:

    ```bash
    curl -s http://rev:9100/metrics | grep -m3 node_memory
    curl -s http://rev:8088/metrics | grep -m3 container_memory_working_set_bytes
    ```

2. **La pila de monitorización en `ctl`.** Copia en `ansible/monitorizacion/`:

    {{< descarga "recursos/mitienda/ansible/monitorizacion/compose.yaml" >}}
    {{< descarga "recursos/mitienda/ansible/monitorizacion/prometheus.yml" >}}
    {{< descarga "recursos/mitienda/ansible/monitorizacion/alertas.yml" >}}
    {{< descarga "recursos/mitienda/ansible/monitorizacion/alertmanager.yml" >}}

    ```bash
    cd ~/devops/ud04/mitienda/ansible/monitorizacion
    mkdir -p secrets && openssl rand -base64 18 > secrets/grafana_admin.txt
    docker compose up -d
    ```

3. **Prometheus.** Abre `http://ctl:9090` → **Status → Targets**: todos los destinos deben estar **UP**. Prueba en **Query**:

    ```text
    sum by (name) (rate(container_cpu_usage_seconds_total{name=~".*-api-.*"}[5m]))
    100 * container_memory_working_set_bytes{name=~".*-api-.*"} / container_spec_memory_limit_bytes{name=~".*-api-.*"}
    100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)
    ```

4. **Grafana.** Entra en `http://ctl:3000` (usuario `admin` y la contraseña del fichero). **Connections → Data sources → Prometheus**, URL `http://prometheus:9090`. Después:
    - Importa el panel de la comunidad **Node Exporter Full** (**Dashboards → New → Import**, ID `1860`).
    - Crea un panel propio **MiTienda** con cuatro gráficas: CPU por contenedor de la API, memoria frente al límite, peticiones de red por contenedor y disco libre por servidor. Usa la variable `entorno` para filtrar.

5. **Carga y observación.** Lanza una prueba larga y observa el panel mientras se ejecuta:

    ```bash
    ab -t 300 -c 30 http://prod:8080/api/productos > /dev/null
    ```

6. **Informe de rendimiento y capacidad.** En `docs/capacidad.md`, con capturas del panel:
    - Consumo en reposo y en carga de CPU y memoria, por contenedor y por servidor.
    - Recurso que se agota antes (el **cuello de botella**).
    - Proyección para el triple de carga: ¿cuántas réplicas de la API y cuánta memoria harán falta? ¿cabe en `prod`?
    - Previsión de disco con `predict_linear` a 30 días.
    - Recomendación final en una frase.

{{% /steps %}}

#### Comprobación

- [ ] Todos los destinos de Prometheus están **UP**.
- [ ] El panel MiTienda muestra datos de los dos entornos y filtra por `entorno`.
- [ ] El informe identifica el cuello de botella y hace una proyección con números.

#### Errores habituales

- **Destinos `DOWN` con `connection refused`.** El exportador no está en marcha en ese servidor o el cortafuegos bloquea el puerto.
- **Grafana no conecta con Prometheus usando `localhost`.** Dentro del contenedor de Grafana, `localhost` es el propio Grafana: usa `http://prometheus:9090`.
- **cAdvisor no muestra los nombres de los contenedores.** Revisa los volúmenes de solo lectura de `/var/run` y `/var/lib/docker`.

#### Ampliación

Añade a la API métricas propias con `prometheus-client` (peticiones y latencia por *endpoint*) y calcula el SLI de latencia directamente en Grafana.

---

## Práctica 6.5 · Acciones automáticas ante errores

{{< practica num="6.5" tipo="Guiada" duracion="1 h" nivel="3" ra="RA7: g" entorno="Alertmanager · webhook · Ansible" entrega="no" >}}

#### Objetivo

Incorporar acciones automáticas ante eventos de error: cuando la API cae, una alerta dispara un *playbook* que guarda evidencias, la recupera y comprueba el resultado.

#### Contexto

La política `restart: unless-stopped` recupera la API si su proceso muere, pero no si alguien la **para** por error o si queda detenida tras un fallo. Quieres que se recupere sola en menos de dos minutos y que quede registrado.

#### Desarrollo

{{% steps %}}

1. **Primer nivel: la política de reinicio.** Mata el proceso principal y observa:

    ```bash
    ssh rev 'docker kill --signal=KILL revision-api-1; sleep 3; docker ps --filter name=revision-api-1 --format "{{.Status}}"'
    ```

    Vuelve a estar *Up*: Docker lo reinició. Ahora **detenlo** con `docker stop`: esta vez Docker **no** lo arranca, porque una parada manual se respeta.

2. **El receptor de *webhooks*.** En `ctl`:

    ```bash
    sudo apt install -y webhook
    sudo mkdir -p /opt/mitienda /var/log/mitienda
    sudo cp -r ~/devops/ud04/mitienda/ansible /opt/mitienda/
    sudo chown -R runner: /opt/mitienda /var/log/mitienda
    ```

    Copia en `/opt/mitienda/` la definición de los *hooks* y los dos scripts, y el *playbook* de reparación en `/opt/mitienda/ansible/`:

    {{< descarga "recursos/mitienda/ansible/monitorizacion/hooks.json" >}}
    {{< descarga "recursos/mitienda/ansible/monitorizacion/reparar.sh" >}}
    {{< descarga "recursos/mitienda/ansible/monitorizacion/registrar.sh" >}}
    {{< descarga "recursos/mitienda/ansible/reparar.yml" >}}

3. **Servicio.** Crea `/etc/systemd/system/webhook-mitienda.service`:

    ```ini
    [Unit]
    Description=Acciones automáticas de MiTienda
    After=network-online.target

    [Service]
    User=runner
    ExecStart=/usr/bin/webhook -hooks /opt/mitienda/hooks.json -ip 0.0.0.0 -port 9000 -verbose
    Restart=on-failure

    [Install]
    WantedBy=multi-user.target
    ```

    ```bash
    sudo chmod +x /opt/mitienda/*.sh
    sudo systemctl daemon-reload && sudo systemctl enable --now webhook-mitienda
    ```

    > [!WARNING]
    > El puerto 9000 solo debe ser accesible desde `ctl` (Alertmanager llega por la red de Docker del propio `ctl`). Ciérralo al exterior con el cortafuegos: cualquiera que pueda llamar al *webhook* puede lanzar el *playbook*.

4. **Revisa la cadena** antes de probarla: regla `ApiCaida` en `alertas.yml` → ruta `reparar` en `alertmanager.yml` → *hook* `reparar` → `reparar.sh` → `reparar.yml`. ¿Qué evidencias guarda el *playbook* antes de reiniciar? ¿Qué hace si la alerta llega como `resolved`?

5. **Provoca el fallo.**

    ```bash
    ssh rev docker stop revision-api-1
    date
    ```

    Sigue la secuencia en `http://ctl:9090/alerts` (*pending* → *firing*), en `http://ctl:9093` y en los registros:

    ```bash
    journalctl -u webhook-mitienda -f
    tail -f /var/log/mitienda/acciones.log
    ```

6. **Verifica la recuperación** y mide cuánto ha tardado desde el `docker stop`:

    ```bash
    curl -s http://rev:8080/api/salud
    ls -l /var/log/mitienda/reparacion-revision-*.log
    ```

7. **Documenta** la acción en el *runbook* de `docs/operacion.md`: qué la dispara, qué hace, cuánto tarda y qué hacer si **no** consigue reparar el servicio.

{{% /steps %}}

#### Comprobación

- [ ] Tras `docker stop`, la API vuelve a responder sola en menos de dos minutos.
- [ ] Hay un fichero de evidencias con los registros de la API anteriores a la reparación.
- [ ] `acciones.log` registra la ejecución del *playbook* con `failed=0`.
- [ ] El *runbook* describe la acción automática y el plan B.

#### Errores habituales

- **La alerta nunca pasa a *firing*.** cAdvisor tarda en dejar de informar de un contenedor parado: espera al menos 1,5 minutos y revisa la expresión en **Graph**.
- **Alertmanager no llega al *webhook*.** Desde el contenedor, prueba `docker compose exec alertmanager wget -qO- http://host.docker.internal:9000/hooks/registrar`.
- **El *playbook* falla con `Permission denied`.** El usuario `runner` no puede escribir en `/var/log/mitienda` o no tiene su clave en `rev`.

#### Ampliación

Evita bucles de reparación: si `reparar.sh` se ha ejecutado más de dos veces en diez minutos para el mismo entorno, que no actúe y abra una *issue* en el repositorio con `gh issue create` y los registros adjuntos.

---

## Proyecto final · MiTienda lista para operar

{{< practica etiqueta="Proyecto" num="final" tipo="Proyecto" duracion="0,5 h + defensa de 15 min" nivel="3" ra="RA7: f; RA5, RA6, RA7" entorno="Todo el módulo" entrega="Repositorio mitienda + defensa oral" >}}

#### Enunciado

Deja el repositorio `mitienda` de tu organización listo para que otro equipo pueda **operarlo sin preguntarte nada**:

1. **`docs/imagenes.md`**: catálogo de imágenes. Para cada una (`mitienda-api`, `mitienda-web`, `postgres`, `redis`, exportadores): imagen base, usuario con el que se ejecuta, puertos, variables y secretos, etiquetas publicadas, política de versiones y resultado del último análisis de Trivy. Añade las etiquetas OCI (`org.opencontainers.image.source`, `.version`, `.revision`) a los `Dockerfile`.
2. **`docs/operacion.md`** completo: entornos, cómo se despliega cada uno, cómo se verifica, **cómo se vuelve a la versión anterior**, niveles de servicio, alertas y *runbook* de cada una.
3. **`docs/capacidad.md`** (práctica 6.4).
4. Todos los flujos en verde: `calidad`, `seguridad`, `publicar`, `entornos` y `configuracion`.

#### Defensa

En 15 minutos, delante de la profesora:

- Haz un cambio pequeño en la web, llévalo de la rama a producción (con PR, revisión, validaciones, revisión y aprobación) y enséñalo en la sección **Deployments**.
- Detén la API de producción y enseña la recuperación automática y sus evidencias.
- Vuelve a la versión anterior siguiendo tu propio `docs/operacion.md`.
- Responde a dos preguntas sobre las decisiones que has tomado.
