---
title: "UD05 · Teoría"
weight: 1
bookToc: true
---

# UD05 · Entornos como código

## Resumen del tema

Si el entorno de revisión no es **idéntico** al de producción, probar en él no sirve de mucho. La única forma de garantizarlo es que ambos salgan **del mismo código**, cambiando solo unos pocos parámetros. La **infraestructura como código** (IaC) describe redes, volúmenes, contenedores o máquinas en ficheros de texto que se versionan, se revisan y se aplican con una herramienta. Con un **flujo de trabajo** que ejecuta ese código, crear o actualizar un entorno es un *commit*.

{{< ra "RA6:a,b,c,d,e" >}}

> [!TIP]
> **Desde cero.** Montar un mueble siguiendo las instrucciones de memoria sale distinto cada vez. Si tienes **el manual** (el código), cualquiera monta el mismo mueble. Los **ficheros de parámetros** son las opciones del pedido (color, tamaño), y el **flujo de trabajo** es el montador que sigue el manual sin saltarse pasos.

### Objetivos de aprendizaje

- Explicar qué es un entorno y por qué se separan revisión y producción.
- Escribir infraestructura como código declarativa con OpenTofu.
- Parametrizar los entornos con variables, ficheros de parámetros y módulos.
- Proteger el estado y los secretos de cada entorno.
- Crear flujos de trabajo que despliegan los entornos con sus credenciales y aprobaciones, y verificar el resultado.

---

## 1. Entornos

Un **entorno** es un conjunto completo de recursos donde se ejecuta la aplicación con un propósito concreto:

| Entorno | Para qué | Quién lo usa | Datos |
|---|---|---|---|
| **Desarrollo** | Programar y probar en local | Cada desarrollador | Ficticios |
| **Revisión** (*staging*, preproducción) | Probar el cambio en condiciones lo más parecidas posible a producción | Equipo, cliente, pruebas automáticas | Ficticios o anonimizados |
| **Producción** | Dar servicio a los usuarios reales | Clientes | Reales |
| **Efímeros** | Un entorno temporal por cada *pull request* | Revisores del cambio | Ficticios |

La regla de oro es la **paridad**: revisión y producción deben ser iguales en todo salvo en **tamaño, nombre, credenciales y datos**. Esas diferencias, y solo esas, se expresan como **parámetros**.

{{< ilustra id="ud05-entornos" alt="El mismo paquete pasa por tres entornos: desarrollo, donde se prueba; preproducción, una copia parecida a la real; y producción, donde están los usuarios. Solo cambia la configuración." pie="Lo que se sube es siempre lo mismo; cambia la configuración de cada entorno." >}}

## 2. Infraestructura como código

### 2.1 Declarativa frente a imperativa

| Imperativa | Declarativa |
|---|---|
| Dice **cómo**: una lista de órdenes | Dice **qué**: el estado final deseado |
| `docker network create datos` y luego `docker run …` | «Debe existir una red `datos` y un contenedor `api` conectado a ella» |
| Ejecutarla dos veces puede fallar o duplicar | Ejecutarla dos veces no cambia nada si ya está bien (**idempotencia**) |
| Scripts de shell | OpenTofu, Terraform, manifiestos de Kubernetes, Docker Compose |

{{< ilustra id="ud05-declarativa" alt="Imperativa: una lista de órdenes, crea un servidor, crea otro, instala. Si se repite, crea de más. Declarativa: se describe el resultado, quiero 3 servidores, y la herramienta calcula lo que falta." pie="La receta frente a la foto del plato terminado." >}}

### 2.2 Herramientas

| Herramienta | Tipo | Ámbito |
|---|---|---|
| **OpenTofu** | Declarativa, multiplataforma, licencia libre (MPL 2.0, Linux Foundation) | Nubes públicas, nubes privadas, Docker, Kubernetes, DNS, GitHub… mediante **proveedores** |
| **Terraform** | Igual que OpenTofu (OpenTofu nació en 2023 como bifurcación libre de Terraform cuando este cambió de licencia) | Igual |
| **AWS CloudFormation**, **Azure Bicep** | Declarativas, de un solo proveedor | Solo su nube |
| **Pulumi** | Declarativa con lenguajes de programación (Python, TypeScript…) | Multiplataforma |
| **Ansible** | Sobre todo para **configurar** servidores ya existentes (UD06) | Sistemas operativos y aplicaciones |

Usamos **OpenTofu**: es libre, su lenguaje (HCL) es el estándar de facto y lo que aprendes sirve igual para Terraform.

### 2.3 Hardware definido por software

La IaC es posible porque la infraestructura moderna está **definida por software**: un hipervisor crea máquinas, una red definida por software crea subredes y cortafuegos, y un motor de contenedores crea redes y volúmenes, todos mediante una **API**. Los ficheros de IaC son, en el fondo, la descripción del hardware virtual que esa API debe crear.

## 3. OpenTofu

### 3.1 Piezas

```mermaid
flowchart LR
    C[Ficheros .tf<br/>estado deseado] --> T[tofu plan / apply]
    E[(Estado<br/>lo que existe)] <--> T
    T --> P[Proveedor<br/>kreuzwerker/docker]
    P -->|API de Docker por SSH| D[Servidor rev o prod]
```

| Pieza | Qué es |
|---|---|
| **Proveedor** (*provider*) | *Plugin* que sabe hablar con una API (Docker, AWS, Proxmox, GitHub). Se descarga del registro de OpenTofu |
| **Recurso** (*resource*) | Algo que OpenTofu crea y gestiona: una red, un volumen, un contenedor |
| **Fuente de datos** (*data*) | Algo que existe y solo se consulta |
| **Variable** | Parámetro de entrada |
| **Salida** (*output*) | Valor que se muestra al terminar (una URL, una IP) |
| **Módulo** | Carpeta de ficheros `.tf` reutilizable con sus variables y salidas |
| **Estado** (*state*) | Fichero donde OpenTofu recuerda qué recursos creó y sus atributos |

### 3.2 El ciclo de trabajo

| Orden | Qué hace |
|---|---|
| `tofu init` | Descarga proveedores y módulos y prepara el estado |
| `tofu fmt` | Da formato estándar a los ficheros |
| `tofu validate` | Comprueba la sintaxis y las referencias |
| `tofu plan` | Compara código, estado y realidad, y **muestra** qué va a crear (`+`), cambiar (`~`) o destruir (`-`) |
| `tofu apply` | Aplica el plan tras confirmar |
| `tofu destroy` | Elimina todo lo que gestiona |

> [!WARNING]
> **Lee siempre el plan.** Un cambio aparentemente pequeño (por ejemplo, el nombre de un volumen) puede implicar **destruir y volver a crear** el recurso, con pérdida de datos. El plan lo indica con `-/+` y el texto *forces replacement*.

{{< ilustra id="ud05-tofu" alt="El ciclo de OpenTofu: se escribe el código, plan enseña qué va a cambiar sin tocar nada, una persona lo revisa y apply lo hace. El estado guarda lo que se ha creado." pie="plan enseña, apply hace. Entre los dos, se lee." >}}

### 3.3 Un ejemplo completo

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

resource "docker_network" "frontal" {
  name = "revision-frontal"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.29-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name    = "revision-web"
  image   = docker_image.web.image_id
  restart = "unless-stopped"
  ports {
    internal = 8080
    external = 8080
  }
  networks_advanced {
    name = docker_network.frontal.name
  }
}

output "url" {
  value = "http://rev:8080"
}
```

El bloque se llama `terraform` por compatibilidad: OpenTofu lo acepta igual. Fíjate en que el contenedor **hace referencia** a la red y a la imagen (`docker_network.frontal.name`): OpenTofu deduce el **orden** de creación a partir de esas referencias.

## 4. Parámetros por entorno

### 4.1 Variables y ficheros de parámetros

```hcl
# variables.tf
variable "entorno" {
  description = "Nombre del entorno: revision o produccion"
  type        = string
  validation {
    condition     = contains(["revision", "produccion"], var.entorno)
    error_message = "El entorno debe ser revision o produccion."
  }
}

variable "servidor" {
  type = string
}

variable "replicas_api" {
  type    = number
  default = 1
}

variable "memoria_api_mb" {
  type    = number
  default = 256
}
```

Los valores de cada entorno van en un **fichero de parámetros** (`.tfvars`) que se versiona junto al código:

```hcl
# entornos/revision.tfvars
entorno        = "revision"
servidor       = "rev"
replicas_api   = 1
memoria_api_mb = 256
```

```hcl
# entornos/produccion.tfvars
entorno        = "produccion"
servidor       = "prod"
replicas_api   = 2
memoria_api_mb = 512
```

```bash
tofu plan -var-file=entornos/revision.tfvars
```

### 4.2 Módulos

Un **módulo** agrupa los recursos de MiTienda (redes, volúmenes, cuatro contenedores) y se **llama** una vez por entorno con parámetros distintos. Así el código común se escribe una sola vez:

```hcl
module "mitienda" {
  source         = "./modulos/mitienda"
  entorno        = var.entorno
  replicas_api   = var.replicas_api
  memoria_api_mb = var.memoria_api_mb
}
```

### 4.3 Bucles y etiquetas

`count` y `for_each` crean varios recursos iguales; las **etiquetas** (*labels* en Docker, *tags* en la nube) identifican a qué entorno pertenece cada recurso, lo que es básico para la gobernanza (UD03):

```hcl
resource "docker_container" "api" {
  count = var.replicas_api
  name  = "${var.entorno}-api-${count.index + 1}"
  # ...
  labels {
    label = "entorno"
    value = var.entorno
  }
}
```

## 5. El estado y los secretos

### 5.1 Por qué importa el estado

El **estado** es la memoria de OpenTofu. Si se pierde, OpenTofu cree que no existe nada e intentará crearlo todo otra vez. Si dos personas aplican a la vez con estados distintos, se pisan. Por eso, en equipo, el estado:

- Se guarda en un **servidor compartido** (*backend* remoto): un cubo S3, PostgreSQL, el servicio de una plataforma de CI.
- Se **bloquea** mientras alguien aplica (*locking*).
- Hay **un estado por entorno**: un error en revisión no puede tocar producción.
- **Nunca** se sube a Git (`*.tfstate*` en `.gitignore`).

### 5.2 Secretos

El estado guarda **todos los atributos** de los recursos, incluidas contraseñas generadas o variables de entorno con secretos. Medidas:

| Medida | Cómo |
|---|---|
| **No escribir secretos en el código** | Se reciben como variables marcadas `sensitive = true` o se generan con el proveedor `random` |
| **Pasarlos desde fuera** | Variables de entorno `TF_VAR_nombre`, que en la CI salen de los **secretos del entorno** de GitHub |
| **Cifrar el estado** | OpenTofu cifra el estado y los planes con una clave (bloque `encryption`), algo que Terraform no hace |
| **Mínimo privilegio** | Cada entorno con sus propias credenciales: la CI de revisión no puede leer las de producción |

```hcl
terraform {
  encryption {
    key_provider "pbkdf2" "clave" {
      passphrase = var.clave_estado      # llega por TF_VAR_clave_estado
    }
    method "aes_gcm" "cifrado" {
      keys = key_provider.pbkdf2.clave
    }
    state {
      method   = method.aes_gcm.cifrado
      enforced = true
    }
    plan {
      method   = method.aes_gcm.cifrado
      enforced = true
    }
  }
}
```

### 5.3 Definiciones de control y seguridad de cada entorno

Además de los recursos, cada entorno define **quién y qué puede hacer**:

| Definición | Revisión | Producción |
|---|---|---|
| **Roles**: quién puede desplegar | Cualquier miembro de desarrollo, automáticamente | Solo tras aprobación del equipo de plataforma |
| **Almacenamiento**: volúmenes y su protección | Se puede destruir y recrear | `prevent_destroy` en el volumen de la base de datos y copias previas |
| **API**: qué puertos y redes se exponen | Puerto 8080 accesible desde el aula | Solo el puerto web; la red de datos, interna |
| **Credenciales** | Secretos del entorno `revision` | Secretos distintos del entorno `produccion` |

```hcl
resource "docker_volume" "datos_db" {
  name = "${var.entorno}-datos-db"
  lifecycle {
    prevent_destroy = true      # tofu se niega a borrarlo
  }
}
```

## 6. Flujos de trabajo que crean los entornos

### 6.1 Entornos de GitHub

Un **entorno de GitHub** (*environment*) es la pieza que une el flujo de trabajo con el entorno real:

- **Secretos y variables propios**: `TF_VAR_clave_estado` de revisión y de producción son distintos.
- **Revisores obligatorios**: el trabajo que usa `produccion` se detiene hasta que una persona autorizada lo aprueba.
- **Ramas permitidas**: solo `main` puede desplegar en producción.
- **Historial de despliegues** visible en el repositorio.

### 6.2 El flujo

```mermaid
flowchart LR
    A[push a main<br/>cambios en infra/] --> B[validar<br/>fmt · validate · trivy]
    B --> C[revisión<br/>plan + apply]
    C --> D[verificar<br/>curl /api/salud]
    D --> E{aprobación<br/>plataforma}
    E --> F[producción<br/>plan + apply]
    F --> G[verificar]
```

```yaml
jobs:
  revision:
    runs-on: [self-hosted, laboratorio]
    environment: revision
    env:
      TF_VAR_clave_estado: ${{ secrets.CLAVE_ESTADO }}
      PG_CONN_STR: ${{ secrets.PG_CONN_STR }}
    steps:
      - uses: actions/checkout@v5
      - run: tofu -chdir=infra init -backend-config=entornos/revision.tfbackend
      - run: tofu -chdir=infra apply -auto-approve -var-file=entornos/revision.tfvars
      - run: curl -fsS http://rev:8080/api/salud
  produccion:
    needs: revision
    runs-on: [self-hosted, laboratorio]
    environment: produccion          # espera la aprobación
    # ... mismos pasos con los ficheros de producción
```

### 6.3 ¿Dónde se ejecuta el flujo?

Los servidores del laboratorio no son accesibles desde Internet, así que los ejecutores de GitHub no llegan a ellos. Se usa un **ejecutor autoalojado** (*self-hosted runner*): un programa en `ctl` que recoge los trabajos de GitHub y los ejecuta en la red del laboratorio.

> [!WARNING]
> Un ejecutor autoalojado ejecuta **cualquier código** que llegue en un flujo. En un repositorio **público**, alguien podría abrir un *pull request* desde una bifurcación con un flujo malicioso. Por eso: el flujo que usa el ejecutor **solo se dispara con `push` a `main` o a mano**, nunca con `pull_request`; el ejecutor se limita a ese repositorio; la organización exige aprobación para los flujos de colaboradores externos; y el ejecutor corre con un usuario sin privilegios. En la nube se usan identidades federadas (OIDC) para no guardar credenciales permanentes.

### 6.4 Verificar tras el despliegue

Un `apply` correcto solo significa que la API de Docker aceptó las órdenes. Hay que **verificar** que se accede a todos los recursos:

- La web responde en el puerto publicado.
- `/api/salud` devuelve `db: ok` y `cache: ok`, lo que prueba la red interna, el volumen y el secreto.
- `tofu plan` vuelve a ejecutarse y dice **No changes**: el código y la realidad coinciden (sin **deriva**).

## Resumen

- Revisión y producción salen **del mismo código** y solo cambian los **parámetros** (`.tfvars`).
- **OpenTofu**: proveedores, recursos, variables, salidas, módulos y estado; ciclo `init → plan → apply`.
- El **estado** se guarda en remoto, con bloqueo, uno por entorno, **cifrado** y fuera de Git.
- Cada entorno define sus **roles, almacenamiento, API y credenciales**.
- Un **flujo de trabajo** con **entornos de GitHub** despliega con los secretos de cada entorno y pide aprobación para producción. Después, **se verifica**.

## Autoevaluación

{{< quiz >}}
- q: "¿Qué garantiza que el entorno de revisión sea igual que el de producción?"
  options: ["Que los cree la misma persona", "Que salgan del mismo código y solo cambien los parámetros", "Que estén en el mismo servidor", "Que usen la misma contraseña"]
  answer: 1
  explain: "La paridad se consigue con un único código parametrizado por entorno."
- q: "`tofu plan` muestra `-/+ resource \"docker_volume\" \"datos_db\"` con *forces replacement*. ¿Qué significa?"
  options: ["Se actualizará sin cambios", "Se destruirá y se volverá a crear el volumen, con pérdida de sus datos", "Se hará una copia", "Nada, es informativo"]
  answer: 1
  explain: "-/+ indica sustitución: destruir y crear. En un volumen de base de datos supone perder los datos."
- q: "¿Por qué no se sube el fichero de estado a Git?"
  options: ["Porque ocupa mucho", "Porque contiene atributos sensibles y no permite bloqueo entre personas", "Porque Git no admite JSON", "Porque se regenera solo"]
  answer: 1
  explain: "El estado puede contener secretos en claro y Git no ofrece bloqueo; se guarda en un backend remoto, cifrado."
- q: "¿Qué hace `prevent_destroy = true` en un recurso?"
  options: ["Lo cifra", "Hace que tofu se niegue a destruirlo", "Lo copia a otro servidor", "Lo oculta del plan"]
  answer: 1
  explain: "Cualquier plan que implique destruir ese recurso falla, lo que protege datos críticos."
- q: "En un repositorio público con ejecutor autoalojado, ¿qué disparador NO debes usar en el flujo que despliega?"
  options: ["push a main", "workflow_dispatch", "pull_request", "schedule"]
  answer: 2
  explain: "Un pull_request desde una bifurcación podría ejecutar código malicioso en tu ejecutor."
- q: "Tras un apply correcto, ¿cómo compruebas que no hay deriva entre el código y la realidad?"
  options: ["Repitiendo `tofu plan` y viendo *No changes*", "Reiniciando los servidores", "Borrando el estado", "Con `git status`"]
  answer: 0
  explain: "Si el plan no propone cambios, la infraestructura real coincide con la descrita en el código."
{{< /quiz >}}

## Vídeos y recursos para aprender desde cero

{{< recurso tipo="Vídeo" titulo="Terraform/OpenTofu desde cero" autor="YouTube (español)" url="https://www.youtube.com/results?search_query=opentofu+terraform+desde+cero+espa%C3%B1ol" desc="Proveedores, recursos, plan y apply con ejemplos." >}}
{{< recurso tipo="Docs" titulo="Documentación de OpenTofu" autor="OpenTofu" url="https://opentofu.org/docs/" desc="Lenguaje, órdenes, backends y cifrado del estado." >}}
{{< recurso tipo="Docs" titulo="Proveedor de Docker" autor="Registro de OpenTofu" url="https://search.opentofu.org/provider/kreuzwerker/docker/latest" desc="Referencia de docker_container, docker_network, docker_volume y docker_image." >}}
{{< recurso tipo="Docs" titulo="Usar entornos para el despliegue" autor="GitHub Docs" url="https://docs.github.com/es/actions/deployment/targeting-different-environments/using-environments-for-deployment" desc="Secretos por entorno, revisores obligatorios y ramas permitidas." >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado la unidad? Intenta ganar la medalla en el [juego](/ud05-entornos-codigo/ud05-juego/): quiz, parejas y caza de errores.

## Referencias

- Morris, K. *Infrastructure as Code*, 2.ª ed. O'Reilly, 2020.
- OpenTofu. *State and Plan Encryption*: <https://opentofu.org/docs/language/state/encryption/>
- OpenTofu. *Backend pg*: <https://opentofu.org/docs/language/settings/backends/pg/>
- GitHub Docs. *Fortalecimiento de seguridad para ejecutores autoalojados*.
