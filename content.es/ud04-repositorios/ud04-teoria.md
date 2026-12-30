---
title: "UD04 · Teoría"
weight: 1
bookToc: true
---

# UD04 · Repositorios: acceso y validación

## Resumen del tema

En DevOps **todo es código**: la aplicación, los `Dockerfile`, la infraestructura y los propios flujos de despliegue viven en repositorios Git. Por eso el repositorio se protege como un servidor de producción: cada persona tiene **solo los permisos que necesita**, nadie escribe directamente en la rama principal y cada cambio pasa **validaciones automáticas** de calidad, seguridad y dependencias antes de fusionarse.

{{< ra "RA5:a,b,c,d,e,f,g" >}}

> [!TIP]
> **Desde cero.** Imagina la cocina de un restaurante. No todo el mundo puede entrar (**acceso y perfiles**). Ningún plato sale a la sala sin que el jefe de cocina lo vea (**revisión obligatoria**). Hay un termómetro que comprueba cada plato (**pruebas de calidad**), un inspector que revisa la higiene cada semana (**análisis de seguridad periódico**) y se comprueba que cada ingrediente de los proveedores está en buen estado (**validación de dependencias**).

### Objetivos de aprendizaje

- Enumerar las herramientas de despliegue en contenedores y clasificar las de validación.
- Gestionar usuarios, equipos y perfiles con el principio de mínimo privilegio.
- Proteger el código fuente con reglas de rama, revisión obligatoria y firma de *commits*.
- Validar cada cambio con comprobaciones automáticas documentadas.
- Programar análisis de seguridad del código y validar las dependencias externas.

---

## 1. Herramientas de despliegue en contenedores

Antes de proteger el repositorio conviene tener claro **qué herramientas** intervienen desde el código hasta el contenedor en marcha:

| Categoría | Objetivo | Herramientas | Cómo funcionan |
|---|---|---|---|
| **Control de versiones** | Guardar el historial y colaborar | Git con GitHub, GitLab, Gitea, Forgejo, Bitbucket | Repositorios, ramas y *pull/merge requests* |
| **Construcción de imágenes** | Convertir código en imagen | Docker Buildx/BuildKit, Podman y Buildah, Kaniko, Buildpacks | Leen un `Dockerfile` (o detectan el lenguaje) y generan una imagen OCI |
| **Registros** | Guardar y distribuir imágenes | GitHub Container Registry, Docker Hub, Harbor, GitLab Registry, Amazon ECR | API estándar de distribución de OCI, con etiquetas y *digests* |
| **Motores y orquestadores** | Ejecutar contenedores | Docker Engine, Podman, containerd, Kubernetes | Descargan la imagen y crean el contenedor |
| **Definición de despliegues** | Describir qué se ejecuta y cómo | Docker Compose, manifiestos de Kubernetes, Helm, Kustomize | Ficheros YAML declarativos |
| **CI/CD** | Automatizar construir, validar y desplegar | GitHub Actions, GitLab CI/CD, Jenkins, Forgejo Actions, Tekton | Flujos de trabajo que se disparan con eventos del repositorio |
| **GitOps** | Que el clúster refleje lo que hay en Git | Argo CD, Flux | Un agente compara Git con el clúster y corrige las diferencias |
| **Infraestructura y configuración** | Crear y preparar los servidores | OpenTofu, Terraform, Ansible | Código declarativo o *playbooks* |

## 2. Git y los flujos de ramas

### 2.1 Repaso rápido

Un repositorio Git guarda **instantáneas** (*commits*) enlazadas. Una **rama** es un puntero a un *commit* que avanza con cada nuevo *commit*. Fusionar (*merge*) une el trabajo de dos ramas.

### 2.2 Ramas de código estable y ramas de trabajo

| Flujo | Cómo funciona | Cuándo |
|---|---|---|
| **GitHub Flow** | Una rama estable (`main`) siempre desplegable. Cada cambio en una **rama corta** (`feature/stock`) que se fusiona mediante *pull request* | La mayoría de aplicaciones web con CI/CD. **Es el que usamos** |
| **Desarrollo basado en el tronco** (*trunk-based*) | Todos integran en `main` varias veces al día; ramas de horas, no de días. Lo inacabado se oculta con *feature flags* | Equipos maduros con muchas pruebas automáticas |
| **Git Flow** | Ramas `main`, `develop`, `feature/*`, `release/*`, `hotfix/*` | Software con versiones publicadas (aplicaciones de escritorio, bibliotecas) |

```mermaid
gitGraph
    commit id: "v1.0"
    branch feature/stock
    checkout feature/stock
    commit id: "stock en la API"
    commit id: "stock en la web"
    checkout main
    branch fix/precio
    commit id: "corrige redondeo"
    checkout main
    merge fix/precio id: "PR #7"
    merge feature/stock id: "PR #8"
    commit id: "v1.1"
```

### 2.3 El *pull request* como control de calidad

Un ***pull request*** (PR; en GitLab, *merge request*) propone fusionar una rama en otra. Es el punto donde se concentran los controles: **revisión** de otra persona, **comprobaciones automáticas** (*status checks*), **conversación** y **trazabilidad** (qué *issue* resuelve, quién lo aprobó).

## 3. Acceso: usuarios, perfiles y credenciales

### 3.1 Principio de mínimo privilegio

Cada persona y cada proceso tiene **solo los permisos que necesita, solo durante el tiempo que los necesita**. Si una cuenta se ve comprometida, el daño queda limitado.

{{< ilustra id="ud04-minimo-privilegio" alt="Cada persona o programa con lo justo. Quien desarrolla escribe en ramas, quien revisa aprueba, y el flujo de despliegue es el único que entra en producción." pie="A producción solo entra el flujo automático." >}}

### 3.2 Organizaciones, equipos y roles en GitHub

Una **organización** agrupa repositorios y personas. Los permisos se asignan mejor a **equipos** que a personas sueltas.

| Rol en un repositorio | Puede | Para quién |
|---|---|---|
| **Read** | Ver y clonar, abrir *issues* | Personas de otros departamentos, auditoría |
| **Triage** | Además, gestionar *issues* y PR sin escribir código | Product Owner, soporte |
| **Write** | Además, subir ramas y fusionar PR (si las reglas lo permiten) | Desarrolladores |
| **Maintain** | Además, gestionar el repositorio salvo acciones peligrosas | Responsable técnico |
| **Admin** | Todo, incluido borrar el repositorio y cambiar reglas | Muy pocas personas |

| Rol en la organización | Para quién |
|---|---|
| **Owner** | Dos personas como mínimo (para no quedarse sin acceso) y no más de las necesarias |
| **Member** | Resto del equipo |
| **Outside collaborator** | Personas externas con acceso a repositorios concretos |

### 3.3 Autenticación y credenciales

| Credencial | Uso | Buenas prácticas |
|---|---|---|
| **Contraseña + segundo factor** (2FA) | Entrar en la web | Obligatorio en la organización. Mejor llaves de seguridad o *passkeys* que SMS |
| **Clave SSH** | Clonar y subir desde la terminal | `ed25519`, protegida con frase de paso, una por equipo |
| **Token de acceso personal *fine-grained*** | Scripts y herramientas | Limitado a repositorios concretos, permisos mínimos y **fecha de caducidad** |
| **Clave de despliegue** (*deploy key*) | Un servidor que solo necesita leer un repositorio | Solo lectura salvo que sea imprescindible |
| **`GITHUB_TOKEN`** | Flujos de GitHub Actions | Se crea y caduca en cada ejecución; reduce sus permisos con `permissions:` |
| **OIDC** | Flujos que acceden a una nube | Sin secretos guardados: la nube confía en un token firmado por GitHub |

### 3.4 Acceso a los recursos de producción

El mismo principio se aplica a los **entornos**. En GitHub, un **entorno** (*environment*) como `produccion` puede exigir que **una persona apruebe** cada despliegue, restringir qué ramas pueden desplegar y guardar **secretos propios** que el entorno de revisión no ve. Así, un desarrollador puede desplegar en revisión pero solo el responsable aprueba producción. Lo pondrás en práctica en la UD05.

## 4. Proteger el código fuente

### 4.1 Reglas de rama

Las **reglas de rama** (*rulesets* o *branch protection*) se aplican a `main`:

| Regla | Qué evita |
|---|---|
| **Exigir *pull request*** con al menos una aprobación | Que alguien suba código sin revisión |
| **Descartar aprobaciones si hay nuevos *commits*** | Que se apruebe una versión y se fusione otra |
| **Exigir que las comprobaciones pasen** | Fusionar código que no compila o no pasa las pruebas |
| **Exigir que la rama esté actualizada** | Fusionar código probado contra una versión vieja de `main` |
| **Bloquear *force push*** y **borrado** | Reescribir o borrar el historial |
| **Exigir *commits* firmados** | Suplantar a otra persona en el autor del *commit* |
| **Historial lineal** | Historiales enredados difíciles de auditar |
| **Sin excepciones para administradores** | Que «solo por esta vez» alguien se salte las reglas |

### 4.2 Propietarios del código

El fichero `.github/CODEOWNERS` asigna **responsables** a partes del repositorio. Si una regla lo exige, un PR que toque esos ficheros necesita su aprobación:

```text
# Todo el repositorio: equipo de desarrollo
*                    @mitienda-org/desarrollo
# Infraestructura y flujos: solo el equipo de plataforma
/infra/              @mitienda-org/plataforma
/.github/workflows/  @mitienda-org/plataforma
```

### 4.3 *Commits* firmados

El autor de un *commit* es un texto que cualquiera puede escribir (`git config user.email`). Firmar los *commits* con una clave **demuestra** quién los hizo. GitHub muestra la etiqueta **Verified**. Git admite firmar con GPG o, más sencillo, con la **misma clave SSH**.

### 4.4 Secretos fuera del repositorio

Un secreto subido a Git queda en el historial **para siempre**, aunque se borre en el siguiente *commit*. Medidas:

- `.gitignore` para ficheros de secretos, claves y estado.
- **Detección en el equipo** (gitleaks en pre-commit) y **en el servidor** (*secret scanning* y *push protection* de GitHub, que rechaza el *push* si contiene un token conocido).
- Si se filtra: **revocar y rotar** el secreto inmediatamente; limpiar el historial no basta.

## 5. Validación: calidad, seguridad y dependencias

### 5.1 Dónde se valida

```mermaid
flowchart LR
    A[Editor<br/>extensiones] --> B[pre-commit<br/>en tu equipo]
    B --> C[CI en el PR<br/>comprobaciones obligatorias]
    C --> D[Análisis programados<br/>cada noche o semana]
    style C stroke-width:3px
```

Cuanto **antes** se detecta un problema, **más barato** es corregirlo (*shift left*). Pero las comprobaciones locales se pueden saltar (`git commit --no-verify`), así que **la autoridad es la CI**: solo lo que exige la regla de rama es obligatorio.

### 5.2 Clasificación de herramientas de validación

| Tipo | Qué comprueba | Herramientas |
|---|---|---|
| **Formato y estilo** (*linters*) | Sintaxis, estilo y errores evidentes | yamllint, ShellCheck, Ruff (Python), ESLint (JavaScript), hadolint (Dockerfile), `tofu fmt` y `tofu validate`, ansible-lint |
| **Pruebas** | Que el código hace lo que debe | pytest, JUnit, pruebas de humo con `curl` |
| **Análisis estático de seguridad** (SAST) | Patrones de código inseguro | CodeQL, Semgrep, Bandit |
| **Secretos** | Contraseñas y tokens en el código | gitleaks, TruffleHog, *secret scanning* de GitHub |
| **Análisis de composición** (SCA) y **dependencias** | Bibliotecas con vulnerabilidades conocidas (CVE) o licencias no permitidas | Dependabot, Renovate, Trivy, Grype, OWASP Dependency-Check, `pip-audit` |
| **Configuración e infraestructura** (IaC) | Malas configuraciones en Dockerfile, Compose, OpenTofu, Kubernetes | Trivy (`config`), Checkov, KICS |
| **Imágenes de contenedor** | Paquetes vulnerables dentro de la imagen | Trivy, Grype, Docker Scout |
| **Calidad global** | Deuda técnica, duplicación, cobertura | SonarQube |

### 5.3 Pruebas documentadas

Una validación sirve si **se entiende qué comprueba y por qué falla**. Por eso:

- Cada comprobación tiene un **nombre claro** (`calidad / dockerfile`, no `job1`).
- El resultado queda en el PR, con enlace a los **registros**.
- Las reglas de cada herramienta están **en el repositorio** (`.yamllint`, `.hadolint.yaml`, `ruff.toml`) y el `README` o `CONTRIBUTING.md` explica cómo ejecutarlas en local.
- Las excepciones se documentan en el código (`# noqa: BLE001` con el motivo, `.trivyignore` con la fecha de revisión).

### 5.4 Análisis periódicos de seguridad

Un código que hoy está limpio puede ser vulnerable mañana: cada día se publican vulnerabilidades nuevas en bibliotecas que ya usas. Por eso, además de analizar cada PR, se programan **análisis periódicos** (por ejemplo, cada noche con `schedule` en GitHub Actions) y se activan las **alertas de Dependabot**, que avisan cuando aparece una vulnerabilidad en una dependencia del repositorio.

### 5.5 Dependencias externas y cadena de suministro

Una aplicación moderna tiene **decenas o cientos de dependencias**: bibliotecas, imágenes base, acciones de GitHub. Cada una es un posible punto de entrada (**ataque a la cadena de suministro**). Antes de desplegar:

| Medida | Ejemplo |
|---|---|
| **Fijar versiones** | `flask==3.1.*` como mínimo; mejor un fichero de bloqueo con *hashes* |
| **Fijar las imágenes base** | `python:3.13-slim`, nunca `latest`; en producción, por *digest* (`@sha256:…`) |
| **Fijar las acciones de CI por *commit*** | `uses: actions/checkout@<sha-completo>` en vez de `@v5`, porque una etiqueta puede moverse |
| **Analizar vulnerabilidades** | Trivy o Grype sobre el código y la imagen; Dependabot sobre el repositorio |
| **Actualizar de forma controlada** | Dependabot o Renovate abren PR que pasan por las mismas validaciones |
| **Inventario de componentes** (SBOM) | Lista de todo lo que lleva la imagen, en formato SPDX o CycloneDX |

> [!WARNING]
> Las propias herramientas de seguridad también son dependencias. Fija su versión, descárgalas de fuentes oficiales y revisa sus avisos de seguridad como los de cualquier otro componente.

## Resumen

- Las herramientas de despliegue en contenedores cubren control de versiones, construcción, registros, ejecución, definición, CI/CD, GitOps e infraestructura.
- **GitHub Flow**: `main` siempre estable y cambios en ramas cortas que se fusionan con PR.
- **Mínimo privilegio**: equipos con roles, 2FA, tokens con caducidad y entornos con aprobación.
- **Reglas de rama**: PR obligatorio, revisión, comprobaciones, sin *force push*, *commits* firmados.
- **Validación** en capas: pre-commit, CI obligatoria y análisis programados, con herramientas de estilo, pruebas, SAST, secretos, dependencias, IaC e imágenes.

## Autoevaluación

{{< quiz >}}
- q: "¿Qué rol de repositorio darías al Product Owner, que gestiona issues y PR pero no escribe código?"
  options: ["Read", "Triage", "Write", "Admin"]
  answer: 1
  explain: "Triage permite gestionar issues y pull requests sin permisos de escritura en el código."
- q: "Un compañero hace `git commit --no-verify` y se salta los hooks de pre-commit. ¿Qué impide que ese código llegue a main?"
  options: ["Nada", "Las comprobaciones obligatorias de la CI exigidas por la regla de rama", "El fichero .gitignore", "El CODEOWNERS"]
  answer: 1
  explain: "Las comprobaciones locales se pueden saltar; la autoridad es la CI exigida por la regla de la rama."
- q: "Has subido por error un token a GitHub y lo borras en el siguiente commit. ¿Es suficiente?"
  options: ["Sí", "No: hay que revocar y rotar el token, porque sigue en el historial", "Sí, si el repositorio es privado", "Solo si nadie ha clonado el repositorio"]
  answer: 1
  explain: "El token queda en el historial y puede haber sido copiado. Hay que revocarlo y generar otro."
- q: "¿Qué tipo de herramienta es Trivy cuando analiza `requirements.txt`?"
  options: ["Linter de estilo", "Análisis de composición y dependencias (SCA)", "Gestor de proyectos", "Orquestador"]
  answer: 1
  explain: "Comprueba si las bibliotecas declaradas tienen vulnerabilidades conocidas: es análisis de composición."
- q: "¿Por qué se recomienda fijar las acciones de GitHub por el hash completo del commit?"
  options: ["Porque es más rápido", "Porque una etiqueta como v5 puede moverse a otro código, y el hash no", "Porque GitHub lo exige", "Para ahorrar minutos de CI"]
  answer: 1
  explain: "Las etiquetas son punteros que se pueden mover; un hash identifica exactamente el código que se ejecuta."
- q: "¿Para qué sirve programar un análisis de seguridad cada noche si ya se analiza cada PR?"
  options: ["Para nada", "Para detectar vulnerabilidades publicadas después de fusionar el código", "Para que los PR sean más rápidos", "Para hacer copias de seguridad"]
  answer: 1
  explain: "Cada día se descubren CVE nuevos en dependencias que ya estaban en el código."
{{< /quiz >}}

## Vídeos y recursos para aprender desde cero

{{< recurso tipo="Libro" titulo="Pro Git (en español)" autor="Scott Chacon y Ben Straub" url="https://git-scm.com/book/es/v2" desc="El libro de referencia de Git, gratuito y traducido." >}}
{{< recurso tipo="Interactivo" titulo="Learn Git Branching" autor="learngitbranching.js.org" url="https://learngitbranching.js.org/?locale=es_ES" desc="Aprende ramas, fusiones y rebases jugando, en español." >}}
{{< recurso tipo="Docs" titulo="Acerca de los conjuntos de reglas" autor="GitHub Docs" url="https://docs.github.com/es/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets" desc="Cómo proteger ramas con rulesets." >}}
{{< recurso tipo="Docs" titulo="OWASP Top 10 CI/CD Security Risks" autor="OWASP" url="https://owasp.org/www-project-top-10-ci-cd-security-risks/" desc="Los riesgos más importantes de los flujos de CI/CD y cómo evitarlos." >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado la unidad? Intenta ganar la medalla en el [juego](/ud04-repositorios/ud04-juego/): quiz, parejas y caza de errores.

## Referencias

- GitHub Docs. *Roles de repositorio para una organización*.
- GitHub Docs. *Fortalecimiento de seguridad para GitHub Actions*.
- OpenSSF. *Scorecard* y *SLSA*: <https://slsa.dev/>
- Documentación de pre-commit: <https://pre-commit.com/>
- Documentación de Trivy: <https://trivy.dev/>
