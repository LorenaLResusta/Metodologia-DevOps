---
title: "UD05 · Prácticas"
weight: 2
bookToc: true
---

# UD05 · Prácticas

{{< ra "RA6:a,b,c,d,e" >}}

En esta unidad MiTienda pasa de «instalada a mano» a **dos entornos idénticos que salen del mismo código**. Empiezas con un contenedor, aprendes a guardar el estado de forma segura, despliegas los dos entornos desde `ctl` y terminas dejando que GitHub Actions lo haga por ti, con una persona que aprueba antes de tocar producción.

| Práctica | Tipo | Nivel | Horas | CE principales |
|---|---|---|--:|---|
| [5.1 Primeros pasos con OpenTofu](#práctica-51--primeros-pasos-con-opentofu) | Guiada | ●○○ | 1,5 | RA6: a, d |
| [5.2 Estado compartido y cifrado](#práctica-52--estado-compartido-y-cifrado) | Guiada | ●●○ | 1,5 | RA6: b, c |
| [5.3 Revisión y producción con un módulo y dos ficheros de parámetros](#práctica-53--revisión-y-producción-con-un-módulo-y-dos-ficheros-de-parámetros) | Guiada | ●●○ | 2 | RA6: a, c, d, e |
| [5.4 Un flujo de trabajo que crea los entornos](#práctica-54--un-flujo-de-trabajo-que-crea-los-entornos) | Guiada | ●●● | 2 | RA6: b, d, e |
| [5.5 Reto: un entorno efímero por rama](#práctica-55--reto-un-entorno-efímero-por-rama) | Reto | ●●● | 1 | RA6: b, d, e |
| [Tarea del proyecto · Los entornos de MiTienda](#tarea-del-proyecto--los-entornos-de-mitienda) | Proyecto | ●●○ | 0,5 | RA6: a-e |
| **Total** | | | **8,5 h** | |

## Preparación

En `ctl` necesitas OpenTofu y acceso SSH sin contraseña a `rev` y `prod` con el usuario `devops`, que debe pertenecer al grupo `docker` en ambas ([entorno](/guia/entorno/)).

```bash
tofu version
ssh rev docker ps && ssh prod docker ps
mkdir -p ~/devops/ud05 && cd ~/devops/ud05
```

---

## Práctica 5.1 · Primeros pasos con OpenTofu

{{< practica num="5.1" tipo="Guiada" duracion="1,5 h" nivel="1" ra="RA6: a, d" entorno="OpenTofu · proveedor kreuzwerker/docker · Docker Engine" entrega="no" >}}

#### Objetivo

Describir infraestructura en un fichero de OpenTofu, crearla en un servidor remoto y entender el plan, la idempotencia y el estado.

#### Contexto

Antes de describir MiTienda entera, pruebas la herramienta con un servidor web.

#### Desarrollo

{{% steps %}}

1. **El código.** En `~/devops/ud05/hola/main.tf`:

    ```hcl
    terraform {
      required_providers {
        docker = {
          source  = "kreuzwerker/docker"
          version = "~> 3.6"
        }
      }
    }

    provider "docker" {
      host     = "ssh://devops@rev:22"
      ssh_opts = ["-o", "StrictHostKeyChecking=accept-new"]
    }

    variable "mensaje" {
      type    = string
      default = "Hola desde OpenTofu"
    }

    resource "docker_network" "pruebas" {
      name = "pruebas"
    }

    resource "docker_image" "nginx" {
      name         = "nginxinc/nginx-unprivileged:1.29-alpine"
      keep_locally = true
    }

    resource "docker_container" "web" {
      name    = "pruebas-web"
      image   = docker_image.nginx.image_id
      restart = "unless-stopped"
      env     = ["MENSAJE=${var.mensaje}"]
      ports {
        internal = 8080
        external = 8081
      }
      networks_advanced {
        name = docker_network.pruebas.name
      }
    }

    output "url" {
      value = "http://rev:8081"
    }
    ```

2. **Inicializar, dar formato y validar.**

    ```bash
    cd ~/devops/ud05/hola
    tofu init
    tofu fmt && tofu validate
    ls -a      # .terraform/ (proveedores) y .terraform.lock.hcl (versiones exactas)
    ```

3. **Plan y aplicación.** Lee el plan línea a línea antes de confirmar:

    ```bash
    tofu plan
    tofu apply          # escribe «yes»
    curl -sI http://rev:8081 | head -1
    ssh rev docker ps --filter name=pruebas
    ```

4. **Idempotencia.** Vuelve a ejecutar `tofu apply`. Debe decir **No changes**.

5. **Un cambio.** Aplica con otro mensaje y observa el símbolo del plan:

    ```bash
    tofu apply -var 'mensaje=Segunda versión'
    ```

    ¿Ha actualizado el contenedor o lo ha sustituido (`-/+`)? ¿Por qué crees que es así?

6. **Deriva.** Borra el contenedor «por la puerta de atrás» y pregunta a OpenTofu:

    ```bash
    ssh rev docker rm -f pruebas-web
    tofu plan          # detecta que falta y propone crearlo
    tofu apply -auto-approve
    ```

7. **El estado.** Explora qué recuerda OpenTofu:

    ```bash
    tofu state list
    tofu state show docker_container.web | head -30
    grep -c MENSAJE terraform.tfstate     # el estado guarda todos los atributos, en claro
    ```

8. **Destruir.**

    ```bash
    tofu destroy
    ssh rev docker ps -a --filter name=pruebas
    ```

{{% /steps %}}

#### Comprobación

- [ ] El segundo `apply` sin cambios dice **No changes**.
- [ ] Después de borrar el contenedor a mano, `tofu plan` propone `1 to add`.
- [ ] Sabes explicar qué hay en `.terraform.lock.hcl` y por qué se sube a Git, y qué hay en `terraform.tfstate` y por qué **no** se sube.

#### Errores habituales

- **`error during connect … ssh`.** El usuario no tiene clave SSH en `rev` o no pertenece al grupo `docker`. Prueba `ssh rev docker ps`.
- **`port is already allocated`.** Otro contenedor usa el 8081 (quizá el de la práctica 1.3).
- **`Failed to query available provider packages`.** Sin acceso al registro de OpenTofu: revisa la conexión a Internet de `ctl`.

#### Ampliación

Añade un volumen con `docker_volume` y móntalo en el contenedor. Cambia luego su nombre: ¿qué propone el plan? ¿Qué pasaría con los datos?

---

## Práctica 5.2 · Estado compartido y cifrado

{{< practica num="5.2" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA6: b, c" entorno="OpenTofu · backend pg · PostgreSQL 17" entrega="no" >}}

#### Objetivo

Guardar el estado en un servidor compartido, con bloqueo, separado por entorno y cifrado, y pasar las credenciales sin escribirlas en el código.

#### Contexto

El estado de la práctica 5.1 está en tu carpeta, en claro. Si Luis aplica desde su equipo, no lo verá; si tu disco falla, se pierde. Lo vas a mover a PostgreSQL, en `ctl`, que es donde se ejecutará también el flujo de despliegue.

#### Desarrollo

{{% steps %}}

1. **PostgreSQL para el estado.**

    ```bash
    sudo apt install -y postgresql
    CLAVE_PG=$(openssl rand -hex 16)
    sudo -u postgres psql -c "CREATE USER tofu PASSWORD '$CLAVE_PG';"
    sudo -u postgres psql -c "CREATE DATABASE estado_tofu OWNER tofu;"
    echo "export PG_CONN_STR='postgres://tofu:$CLAVE_PG@localhost/estado_tofu?sslmode=disable'" >> ~/.secretos-tofu
    chmod 600 ~/.secretos-tofu
    ```

2. **Clave de cifrado** del estado (una por entorno; de momento, la de pruebas):

    ```bash
    echo "export TF_VAR_clave_estado='$(openssl rand -base64 32)'" >> ~/.secretos-tofu
    source ~/.secretos-tofu
    ```

    > [!WARNING]
    > Si pierdes esta clave, **pierdes el estado**. Guárdala en el gestor de contraseñas del equipo (en el aula, en tu gestor personal) y, en la práctica 5.4, como secreto del entorno de GitHub.

3. **Backend remoto.** Vuelve a crear los recursos de la práctica 5.1 (`tofu apply`) y añade al bloque `terraform` de `main.tf`:

    ```hcl
      backend "pg" {
        schema_name = "pruebas"
      }
    ```

    La cadena de conexión **no** se escribe: la toma de `PG_CONN_STR`. Migra el estado:

    ```bash
    tofu init -migrate-state         # responde «yes»
    rm terraform.tfstate*            # ya no hace falta la copia local
    sudo -u postgres psql -d estado_tofu -c "select name, length(data) from pruebas.states;"
    ```

4. **Bloqueo.** Abre dos terminales. En la primera ejecuta `tofu apply` y **no** respondas. En la segunda ejecuta también `tofu apply`: debe esperar o fallar con `Error acquiring the state lock`. Responde `no` en la primera.

5. **Cifrado del estado.** Añade la variable y el bloque `encryption`. Como el estado actual **no** está cifrado, se necesita un **método de migración** temporal:

    ```hcl
    variable "clave_estado" {
      type      = string
      sensitive = true
    }
    ```

    ```hcl
      encryption {
        key_provider "pbkdf2" "clave" {
          passphrase = var.clave_estado
        }
        method "aes_gcm" "cifrado" {
          keys = key_provider.pbkdf2.clave
        }
        method "unencrypted" "migracion" {}
        state {
          method = method.aes_gcm.cifrado
          fallback {
            method = method.unencrypted.migracion
          }
        }
      }
    ```

    ```bash
    tofu apply          # lee el estado en claro y lo guarda cifrado
    sudo -u postgres psql -d estado_tofu -At -c "select left(data, 80) from pruebas.states;"
    ```

    Ahora el contenido es ilegible. **Quita** el método `unencrypted` y el `fallback`, y añade `enforced = true` dentro de `state`, para que nadie pueda guardar el estado en claro por error. Ejecuta `tofu plan` para comprobar que sigue funcionando.

6. **Prueba la clave equivocada.**

    ```bash
    TF_VAR_clave_estado=otra-clave-cualquiera-de-prueba tofu plan    # error de descifrado
    ```

7. **Un esquema por entorno.** Cada entorno usará su propio esquema (`mitienda_revision`, `mitienda_produccion`) y su propia clave. Con este diseño, un error en revisión **no puede** tocar el estado de producción.

8. Destruye los recursos de pruebas: `tofu destroy`.

{{% /steps %}}

#### Comprobación

- [ ] El estado está en la tabla `pruebas.states` y no queda ningún `terraform.tfstate` en la carpeta.
- [ ] La segunda ejecución simultánea no consigue el bloqueo.
- [ ] El contenido guardado es ilegible y una clave errónea impide trabajar.
- [ ] Ni la contraseña de PostgreSQL ni la clave de cifrado aparecen en ningún fichero `.tf`.

#### Errores habituales

- **`pq: permission denied for database`.** El usuario `tofu` no es propietario de la base de datos o no puede crear esquemas.
- **`encryption … variable not set`.** No has hecho `source ~/.secretos-tofu` en esa terminal.
- **`Error decrypting state`.** Has activado `enforced` antes de migrar con el método `unencrypted`.

#### Ampliación

Cambia la clave de cifrado (rotación) usando la clave antigua como `fallback`. Documenta los pasos.

---

## Práctica 5.3 · Revisión y producción con un módulo y dos ficheros de parámetros

{{< practica num="5.3" tipo="Guiada" duracion="2 h" nivel="2" ra="RA6: a, c, d, e" entorno="OpenTofu · GitHub Container Registry · Docker Engine" entrega="no" >}}

#### Objetivo

Crear los dos entornos de MiTienda a partir de un único módulo y de un fichero de parámetros por entorno, con sus definiciones de seguridad, y verificar que se accede a todos los recursos.

#### Contexto

Es el momento de la verdad: la aplicación completa, en `rev` y en `prod`, salida del mismo código.

#### Desarrollo

{{% steps %}}

1. **Imágenes en el registro.** OpenTofu desplegará imágenes ya construidas. Añade a tu repositorio `mitienda` el flujo que las publica, súbelo por PR y, al fusionar, anota la etiqueta (hash corto del *commit*) que aparece en **Packages**. Haz públicos los dos paquetes (`mitienda-api` y `mitienda-web`).

    {{< descarga "recursos/mitienda/flujos/publicar.yml" >}}

2. **El código de la infraestructura.** Crea en el repositorio la carpeta `infra/` con estos ficheros:

    {{< descarga "recursos/mitienda/infra/versiones.tf" >}}
    {{< descarga "recursos/mitienda/infra/variables.tf" >}}
    {{< descarga "recursos/mitienda/infra/main.tf" >}}
    {{< descarga "recursos/mitienda/infra/modulos/mitienda/main.tf" >}}
    {{< descarga "recursos/mitienda/infra/modulos/mitienda/variables.tf" >}}
    {{< descarga "recursos/mitienda/infra/modulos/mitienda/salidas.tf" >}}
    {{< descarga "recursos/mitienda/infra/modulos/mitienda/versiones.tf" >}}

    Y los **ficheros de parámetros** de cada entorno en `infra/entornos/`:

    {{< descarga "recursos/mitienda/infra/entornos/revision.tfvars" >}}
    {{< descarga "recursos/mitienda/infra/entornos/produccion.tfvars" >}}
    {{< descarga "recursos/mitienda/infra/entornos/revision.tfbackend" >}}
    {{< descarga "recursos/mitienda/infra/entornos/produccion.tfbackend" >}}

3. **Lee el módulo antes de ejecutarlo** y responde: ¿qué red no tiene salida a Internet? ¿Dónde se genera la contraseña de la base de datos y cómo llega a los contenedores sin aparecer en el código? ¿Qué etiquetas lleva cada recurso? ¿Qué cambia entre `revision.tfvars` y `produccion.tfvars`?

4. **Entorno de revisión.** Cada entorno tiene su clave de cifrado:

    ```bash
    cd ~/devops/ud04/mitienda/infra
    source ~/.secretos-tofu
    export TF_VAR_clave_estado='<clave-de-revision>'
    export TF_VAR_registro=ghcr.io/mitienda-<tu-usuario>
    tofu init -reconfigure -backend-config=entornos/revision.tfbackend
    tofu plan  -var-file=entornos/revision.tfvars -var version_app=<etiqueta> -out=plan.bin
    tofu apply plan.bin
    ```

5. **Verifica el acceso a todos los recursos.**

    ```bash
    curl -s http://rev:8080/api/salud        # {"api":"ok","cache":"ok","db":"ok"}
    curl -s http://rev:8080/api/productos | jq length
    ssh rev docker ps --filter label=entorno=revision --format 'table {{.Names}}\t{{.Status}}'
    ssh rev docker network inspect revision-datos --format '{{.Internal}}'    # true
    ssh rev docker exec revision-db sh -c 'wget -qT2 -O- http://example.com || echo "sin Internet: correcto"'
    ```

6. **Entorno de producción.** Con **otra** clave de cifrado:

    ```bash
    export TF_VAR_clave_estado='<clave-de-produccion>'
    tofu init -reconfigure -backend-config=entornos/produccion.tfbackend
    tofu plan  -var-file=entornos/produccion.tfvars -var version_app=<etiqueta> -out=plan.bin
    tofu apply plan.bin
    for i in 1 2 3 4; do curl -s http://prod:8080/api/info; echo; done     # responden las dos réplicas
    ```

7. **Paridad.** Compara los contenedores de ambos entornos. Solo deben diferir el nombre, el número de réplicas, la memoria y la contraseña:

    ```bash
    for s in rev prod; do ssh $s docker ps --filter label=proyecto=mitienda --format '{{.Names}} {{.Image}}'; done
    ```

8. **Sin deriva.** Ejecuta de nuevo el plan de cada entorno: **No changes**.

9. **Proteger los datos de producción.** Prueba qué ocurre si alguien intenta destruir producción con la clave de revisión:

    ```bash
    export TF_VAR_clave_estado='<clave-de-revision>'
    tofu init -reconfigure -backend-config=entornos/produccion.tfbackend && tofu plan -var-file=entornos/produccion.tfvars -var version_app=x
    ```

    Anota el resultado: es la primera barrera. La segunda llega en la práctica 5.4.

10. Sube `infra/` por PR. Asegúrate de que `plan.bin` y `.terraform/` están en `.gitignore`.

{{% /steps %}}

#### Comprobación

- [ ] `/api/salud` responde `db: ok` y `cache: ok` en los dos entornos.
- [ ] La red de datos es interna y la base de datos no sale a Internet.
- [ ] Producción tiene dos réplicas de la API y `/api/info` muestra dos nombres de contenedor distintos.
- [ ] Hay dos esquemas en PostgreSQL, cada uno cifrado con su clave.
- [ ] Un segundo `plan` en cada entorno dice **No changes**.

#### Errores habituales

- **`pull access denied` para `mitienda-api`.** El paquete sigue siendo privado o la etiqueta no existe.
- **La API responde `db: error`.** La base de datos aún no había creado el usuario. Mira `ssh rev docker logs revision-db` y vuelve a aplicar.
- **Un solo nombre en `/api/info` en producción.** nginx resolvió `api` al arrancar con una sola réplica: reinicia `produccion-web`. Lo resolverás mejor en [Despliegue de contenedores](https://lorenalresusta.github.io/Despliegue-Contenedores/) con un orquestador.

#### Ampliación

Añade `prevent_destroy = true` al volumen de la base de datos y comprueba que `tofu destroy` se niega a borrarlo. ¿Por qué no conviene ponerlo en un módulo que también usan los entornos efímeros?

---

## Práctica 5.4 · Un flujo de trabajo que crea los entornos

{{< practica num="5.4" tipo="Guiada" duracion="2 h" nivel="3" ra="RA6: b, d, e" entorno="GitHub Actions · ejecutor autoalojado · entornos de GitHub · OpenTofu" entrega="no" >}}

#### Objetivo

Automatizar el despliegue de los entornos con un flujo de trabajo que usa las credenciales y la configuración de cada entorno, exige aprobación para producción y verifica el resultado.

#### Contexto

Hasta ahora desplegaba quien tenía las claves en su terminal. A partir de hoy, despliega el flujo y las personas **aprueban**.

#### Desarrollo

{{% steps %}}

1. **Usuario para el ejecutor.** En `ctl`, crea un usuario sin privilegios para el ejecutor, con acceso SSH a `rev` y `prod`:

    ```bash
    sudo adduser --disabled-password --gecos "" runner
    sudo -u runner ssh-keygen -t ed25519 -N "" -f /home/runner/.ssh/id_ed25519
    sudo cat /home/runner/.ssh/id_ed25519.pub | ssh rev 'cat >> ~/.ssh/authorized_keys'
    sudo cat /home/runner/.ssh/id_ed25519.pub | ssh prod 'cat >> ~/.ssh/authorized_keys'
    ```

    > [!NOTE]
    > El ejecutor entra como `devops` en los servidores, pero con **su propia clave**: si hay que revocarle el acceso, se borra solo su línea de `authorized_keys`.

2. **Instalar el ejecutor.** En el repositorio: **Settings → Actions → Runners → New self-hosted runner → Linux**. Sigue las órdenes que muestra GitHub **como el usuario `runner`** y, al configurarlo, añade la etiqueta `laboratorio`:

    ```bash
    sudo -iu runner
    mkdir actions-runner && cd actions-runner
    # curl … y tar … (copia las órdenes de la página, con la versión actual)
    ./config.sh --url https://github.com/mitienda-<tu-usuario>/mitienda --token <token> --labels laboratorio --unattended
    exit
    cd /home/runner/actions-runner && sudo ./svc.sh install runner && sudo ./svc.sh start
    ```

3. **Endurecer.** En la organización: **Settings → Actions → General → Fork pull request workflows from outside collaborators → Require approval for all external contributors**. El flujo `entornos` solo se dispara con `push` a `main` y a mano.

4. **Entornos de GitHub.** **Settings → Environments**:
    - `revision`: secretos `PG_CONN_STR` y `CLAVE_ESTADO` (la clave de revisión). Ramas permitidas: `main`.
    - `produccion`: los mismos secretos con **la clave de producción**. **Required reviewers**: el equipo `plataforma`. Marca **Prevent self-review**. Ramas permitidas: `main`.
    - En **Settings → Secrets and variables → Actions → Variables**, crea `VERSION_APP` con la etiqueta de las imágenes.

5. **El flujo.** Añade `.github/workflows/entornos.yml`:

    {{< descarga "recursos/mitienda/flujos/entornos.yml" >}}

    Fíjate en: `runs-on: [self-hosted, laboratorio]`, `environment:` en cada trabajo, `concurrency` para no desplegar dos veces a la vez, los secretos que llegan como variables de entorno y los pasos de **verificación**.

6. **Primer despliegue.** Fusiona el PR. En **Actions → entornos** verás `validar` y `revision` en verde y `produccion` en **Waiting**. Tu pareja (del equipo `plataforma`) pulsa **Review deployments → Approve**.

7. **Un cambio de parámetros.** En una rama, cambia `memoria_api_mb = 384` en `produccion.tfvars`, abre el PR, fusiónalo y sigue el flujo. Comprueba el resultado:

    ```bash
    ssh prod docker inspect produccion-api-1 --format '{{.HostConfig.Memory}}'    # 402653184
    ```

8. **Una nueva versión.** Lanza el flujo a mano con otra etiqueta de imagen:

    ```bash
    gh workflow run entornos -f version_app=<nueva-etiqueta>
    gh run watch
    ```

9. **Historial.** En la portada del repositorio, **Deployments** muestra qué versión está en cada entorno, quién la aprobó y cuándo.

{{% /steps %}}

#### Comprobación

- [ ] El ejecutor aparece como **Idle** con la etiqueta `laboratorio`.
- [ ] El trabajo de producción se detiene hasta que otra persona lo aprueba.
- [ ] Los secretos de producción no son visibles para el trabajo de revisión.
- [ ] El cambio de memoria llega a producción sin ejecutar nada a mano.
- [ ] Los pasos **Verificar** y **Sin deriva** están en verde.

#### Errores habituales

- **El trabajo se queda en *Queued*.** El ejecutor está apagado o no tiene la etiqueta `laboratorio`. `sudo ./svc.sh status`.
- **`tofu: command not found` en el ejecutor.** El servicio no carga tu `PATH`: instala OpenTofu y Trivy en `/usr/bin` o `/usr/local/bin`.
- **`Host key verification failed`.** El usuario `runner` nunca se ha conectado a `rev`: ejecuta una vez `sudo -u runner ssh devops@rev true`.
- **Puedes aprobar tu propio despliegue.** Falta **Prevent self-review**.

#### Ampliación

Haz que el flujo `publicar` lance `entornos` al terminar (con `workflow_run` o `gh workflow run`), pasando la nueva etiqueta. Acabas de construir una entrega continua.

---

## Práctica 5.5 · Reto: un entorno efímero por rama

{{< practica num="5.5" tipo="Reto" duracion="1 h" nivel="3" ra="RA6: b, d, e" entorno="OpenTofu · GitHub Actions" entrega="Flujo efimero.yml + defensa oral" >}}

#### Enunciado

El equipo quiere revisar cada cambio importante en un **entorno propio**, sin pisar el de revisión. Crea un flujo `efimero.yml` que:

1. Se lance **a mano** (`workflow_dispatch`) con dos entradas: el nombre de la rama y la etiqueta de las imágenes.
2. Cree en `rev` un entorno llamado `pr-<rama>` en un puerto libre (por ejemplo, 9000 más un número que elijas), con **su propio esquema de estado**.
3. Verifique que responde y publique la URL en el **resumen** de la ejecución (`$GITHUB_STEP_SUMMARY`).
4. Tenga un segundo modo, `destruir`, que elimine el entorno y su estado.

Necesitarás cambiar la validación de la variable `entorno` y pensar cómo pasar el esquema del *backend* sin un fichero `.tfbackend` fijo. En la defensa explica qué riesgos de seguridad has evitado y por qué no se usa `pull_request` como disparador.

---

## Tarea del proyecto · Los entornos de MiTienda

{{< practica etiqueta="Proyecto" num="UD05" tipo="Proyecto" duracion="0,5 h" nivel="2" ra="RA6: a, b, c, d, e" entorno="OpenTofu · GitHub Actions" entrega="Repositorio mitienda (infra/ y flujos)" >}}

Al terminar la unidad, el repositorio `mitienda` debe tener:

- `infra/` con el módulo, los ficheros de parámetros de cada entorno y el estado remoto cifrado.
- Los flujos `publicar.yml` y `entornos.yml`, con los entornos de GitHub `revision` y `produccion` configurados.
- Una sección **«Entornos»** en el `README` con: qué diferencia a cada entorno, cómo se despliega, quién aprueba, cómo se verifica y **cómo se vuelve a la versión anterior**.

Mueve la épica de la UD05 a **Done**.
