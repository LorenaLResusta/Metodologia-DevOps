---
title: "UD04 · Prácticas"
weight: 2
bookToc: true
---

# UD04 · Prácticas

{{< ra "RA5:a,b,c,d,e,f,g" >}}

En esta unidad montas el repositorio de MiTienda tal y como lo tendría un equipo profesional: una organización con equipos y perfiles, la rama principal protegida, validaciones en tu equipo y en la CI, y análisis de seguridad y dependencias que se ejecutan solos.

| Práctica | Tipo | Nivel | Horas | CE principales |
|---|---|---|--:|---|
| [4.1 Organización, equipos y perfiles](#práctica-41--organización-equipos-y-perfiles) | Guiada | ●○○ | 1,5 | RA5: c, d |
| [4.2 Proteger la rama principal](#práctica-42--proteger-la-rama-principal) | Guiada | ●●○ | 1,5 | RA5: d |
| [4.3 Validar antes del commit con pre-commit](#práctica-43--validar-antes-del-commit-con-pre-commit) | Guiada | ●●○ | 1,5 | RA5: b, e |
| [4.4 Comprobaciones obligatorias en la CI](#práctica-44--comprobaciones-obligatorias-en-la-ci) | Guiada | ●●○ | 1,5 | RA5: e |
| [4.5 Seguridad del código y de las dependencias](#práctica-45--seguridad-del-código-y-de-las-dependencias) | Guiada | ●●● | 1,5 | RA5: f, g |
| [4.6 Catálogo de herramientas](#práctica-46--catálogo-de-herramientas) | Autónoma | ●○○ | 0,5 | RA5: a, b |
| [Tarea del proyecto · El repositorio del equipo](#tarea-del-proyecto--el-repositorio-del-equipo) | Proyecto | ●●○ | 0,5 | RA5: c-g |
| **Total** | | | **8,5 h** | |

## Preparación

Trabaja en `ctl` ([entorno](/guia/entorno/)) con GitHub CLI autenticado. Las prácticas 4.1 y 4.2 se hacen **por parejas**: cada persona necesita la cuenta de la otra para comprobar los permisos.

```bash
mkdir -p ~/devops/ud04 && cd ~/devops/ud04
gh auth status
```

---

## Práctica 4.1 · Organización, equipos y perfiles

{{< practica num="4.1" tipo="Guiada" duracion="1,5 h" nivel="1" ra="RA5: c, d" entorno="GitHub · GitHub CLI · OpenSSH" entrega="no" >}}

#### Objetivo

Crear una organización con equipos y roles según el principio de mínimo privilegio, y configurar un acceso seguro al código con 2FA, SSH y *commits* firmados.

#### Contexto

El equipo de MiTienda son tres personas: Ana (desarrollo), Luis (plataforma) y la dueña, que solo quiere ver el progreso. Cada una necesita un acceso distinto.

#### Desarrollo

{{% steps %}}

1. **Crear la organización.** En GitHub, **+ → New organization → Free**. Nombre: `mitienda-<tu-usuario>`. Invita a tu pareja como **Member**.

2. **Exigir 2FA.** **Settings → Authentication security → Require two-factor authentication**. Comprueba que tu pareja ya lo tiene activado (si no, perdería el acceso).

3. **Permisos base.** **Settings → Member privileges**: *Base permissions* → **No permission** (cada equipo recibirá lo suyo) y desactiva **Repository creation** para los miembros.

4. **Equipos.**

    ```bash
    ORG=mitienda-<tu-usuario>
    gh api orgs/$ORG/teams -f name=desarrollo -f privacy=closed
    gh api orgs/$ORG/teams -f name=plataforma -f privacy=closed
    gh api orgs/$ORG/teams -f name=direccion  -f privacy=closed
    gh api -X PUT orgs/$ORG/teams/plataforma/memberships/<tu-usuario>
    gh api -X PUT orgs/$ORG/teams/desarrollo/memberships/<usuario-pareja>
    ```

5. **El repositorio.** Créalo dentro de la organización y sube el código de MiTienda ([ficheros](/guia/proyecto-mitienda/)):

    ```bash
    gh repo create $ORG/mitienda --public --clone && cd mitienda
    # copia aquí api/, web/, db/ y compose.yaml
    cat > .gitignore <<'EOF'
    secrets/
    *.key
    *.pem
    .env
    *.tfstate*
    .terraform/
    EOF
    git add . && git commit -m "Código inicial de MiTienda" && git push
    ```

6. **Roles por equipo.**

    ```bash
    gh api -X PUT orgs/$ORG/teams/desarrollo/repos/$ORG/mitienda -f permission=push      # Write
    gh api -X PUT orgs/$ORG/teams/plataforma/repos/$ORG/mitienda -f permission=maintain
    gh api -X PUT orgs/$ORG/teams/direccion/repos/$ORG/mitienda  -f permission=triage
    gh api repos/$ORG/mitienda/teams --jq '.[] | "\(.name): \(.permission)"'
    ```

7. **Clave SSH y firma de commits.** Usa la misma clave para autenticarte y para firmar:

    ```bash
    gh ssh-key add ~/.ssh/id_ed25519.pub --title "ctl" --type authentication
    gh ssh-key add ~/.ssh/id_ed25519.pub --title "ctl firma" --type signing
    git config --global gpg.format ssh
    git config --global user.signingkey ~/.ssh/id_ed25519.pub
    git config --global commit.gpgsign true
    git remote set-url origin git@github.com:$ORG/mitienda.git
    ```

8. **Token con caducidad.** En **Settings (de tu cuenta) → Developer settings → Fine-grained tokens**, crea un token `lectura-mitienda`: propietario la organización, solo el repositorio `mitienda`, permiso **Contents: Read-only**, caducidad **7 días**. Pruébalo y comprueba que no puede escribir:

    ```bash
    TOKEN=<pega-el-token>
    curl -s -H "Authorization: Bearer $TOKEN" https://api.github.com/repos/$ORG/mitienda | jq .full_name
    curl -s -X PUT -H "Authorization: Bearer $TOKEN" \
      https://api.github.com/repos/$ORG/mitienda/contents/prueba.txt \
      -d '{"message":"prueba","content":"aG9sYQ=="}' | jq .message     # "Resource not accessible…"
    ```

    Después **revócalo**.

9. **Matriz de accesos.** Documenta en `docs/accesos.md` quién tiene qué rol y por qué.

{{% /steps %}}

#### Comprobación

- [ ] La organización exige 2FA y los miembros no tienen permisos base.
- [ ] `gh api repos/$ORG/mitienda/teams` muestra los tres equipos con `push`, `maintain` y `triage`.
- [ ] Tu último *commit* aparece como **Verified** en GitHub.
- [ ] El token de solo lectura no puede escribir y ya está revocado.

#### Errores habituales

- **El *commit* aparece como *Unverified*.** El correo de `user.email` no coincide con un correo verificado de tu cuenta, o la clave no se subió como **signing key**.
- **`HTTP 404` al asignar un equipo.** El nombre del equipo en la URL es su *slug* (minúsculas y guiones).

#### Ampliación

Añade a la profesora como **outside collaborator** con rol **Read** solo en `mitienda`. ¿Qué diferencia hay con hacerla miembro de la organización?

---

## Práctica 4.2 · Proteger la rama principal

{{< practica num="4.2" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA5: d" entorno="GitHub rulesets · CODEOWNERS · secret scanning" entrega="no" >}}

#### Objetivo

Configurar las políticas de seguridad del código fuente: reglas de la rama principal, propietarios del código y protección frente a secretos.

#### Contexto

Luis subió el viernes un cambio directo a `main` «sin importancia» y la tienda estuvo caída todo el fin de semana. No volverá a pasar.

#### Desarrollo

{{< ilustra id="ud04-p-rama" alt="Dos caminos hacia main. El push directo está prohibido. El otro pasa por una rama, un pull request con las comprobaciones en verde y una aprobación, y entonces se fusiona." pie="El objetivo de la práctica: que solo exista el camino de abajo." >}}

{{% steps %}}

1. **Propietarios del código.** Crea `.github/CODEOWNERS`:

    ```text
    *                    @mitienda-<tu-usuario>/desarrollo
    /.github/            @mitienda-<tu-usuario>/plataforma
    /infra/              @mitienda-<tu-usuario>/plataforma
    /ansible/            @mitienda-<tu-usuario>/plataforma
    ```

    Súbelo con un *commit* a `main` (todavía puedes).

2. **Ruleset de la rama principal.** **Settings → Rules → Rulesets → New branch ruleset**:
    - Nombre `proteger-main`, **Enforcement status: Active**.
    - **Bypass list**: vacía (nadie se salta las reglas, tampoco tú).
    - **Target branches**: *Include default branch*.
    - Marca: **Restrict deletions**, **Block force pushes**, **Require signed commits**, **Require linear history**.
    - **Require a pull request before merging**: 1 aprobación, **Dismiss stale approvals**, **Require review from Code Owners**, **Require conversation resolution**.
    - Guarda. En la práctica 4.4 añadirás las comprobaciones obligatorias.

3. **Intenta saltártelo.**

    ```bash
    echo "cambio directo" >> README.md
    git commit -am "Cambio directo a main" && git push
    # remote: error: GH013: Repository rule violations found for refs/heads/main
    git reset --hard origin/main
    ```

4. **El camino correcto.** Rama, PR y revisión de tu pareja:

    ```bash
    git switch -c docs/accesos
    git add docs/accesos.md && git commit -m "Matriz de accesos" && git push -u origin docs/accesos
    gh pr create --fill
    ```

    Tu pareja revisa con **Files changed → Review changes → Approve**. Fusiona con **Squash and merge**.

5. **Protección frente a secretos.** **Settings → Code security**: activa **Secret Protection** (en repositorios públicos: *Secret scanning* y *Push protection*). Comprueba que funciona con un token de ejemplo con formato válido que te da la profesora:

    ```bash
    git switch -c prueba-secreto
    echo "token=<token-de-ejemplo>" > config.txt
    git add config.txt && git commit -m "Prueba" && git push -u origin prueba-secreto
    # remote: — Push cannot contain secrets —
    git reset --hard HEAD~1 && git switch main && git branch -D prueba-secreto
    ```

6. **Registro de auditoría.** En la organización, **Settings → Audit log**: localiza la creación del ruleset y el intento de *push* rechazado (filtra por `action:repository_ruleset`).

{{% /steps %}}

#### Comprobación

- [ ] Un *push* directo a `main` se rechaza con `GH013`.
- [ ] Un PR sin aprobación de un propietario del código no se puede fusionar.
- [ ] El *push* con un secreto se bloquea.
- [ ] El historial de `main` es lineal (`git log --graph --oneline` sin bifurcaciones).

#### Errores habituales

- **Te deja hacer *push* a `main`.** El ruleset está en modo *Evaluate* o tienes un *bypass*. Revisa **Enforcement status** y la **Bypass list**.
- **No puedes fusionar tu propio PR.** Es lo esperado: necesitas la aprobación de **otra** persona del equipo propietario.

#### Ampliación

Crea un segundo ruleset de tipo **Tag** que solo permita crear etiquetas `v*` al equipo de plataforma.

---

## Práctica 4.3 · Validar antes del commit con pre-commit

{{< practica num="4.3" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA5: b, e" entorno="pre-commit · yamllint · hadolint · Ruff · ShellCheck · gitleaks" entrega="no" >}}

#### Objetivo

Validar automáticamente cada cambio en tu propio equipo, antes de que llegue al repositorio, con herramientas de calidad y de detección de secretos.

#### Contexto

En las revisiones de código se pierde mucho tiempo con espacios, YAML mal indentado y `Dockerfile` mejorables. Que lo revisen las máquinas y las personas se centren en lo importante.

#### Desarrollo

{{% steps %}}

1. **Configuración.** En la raíz del repositorio, crea `.pre-commit-config.yaml`:

    ```yaml
    # Validaciones locales de MiTienda. Instalar: pre-commit install
    repos:
      - repo: https://github.com/pre-commit/pre-commit-hooks
        rev: v6.0.0
        hooks:
          - id: trailing-whitespace
          - id: end-of-file-fixer
          - id: check-yaml
          - id: check-added-large-files
          - id: detect-private-key
      - repo: https://github.com/adrienverge/yamllint
        rev: v1.37.1
        hooks:
          - id: yamllint
      - repo: https://github.com/hadolint/hadolint
        rev: v2.14.0
        hooks:
          - id: hadolint-docker
      - repo: https://github.com/astral-sh/ruff-pre-commit
        rev: v0.14.0
        hooks:
          - id: ruff-check
          - id: ruff-format
      - repo: https://github.com/gitleaks/gitleaks
        rev: v8.28.0
        hooks:
          - id: gitleaks
    ```

    Actualiza las versiones a las últimas publicadas (el fichero queda con versiones fijas, que es lo que queremos):

    ```bash
    pre-commit autoupdate
    ```

2. **Reglas de cada herramienta.** Documenta las decisiones en ficheros del repositorio:

    ```yaml
    # .yamllint
    extends: default
    rules:
      line-length: {max: 120}
      document-start: disable
      truthy: {check-keys: false}     # permite «on:» en los flujos de GitHub
    ```

    ```toml
    # ruff.toml
    line-length = 100
    [lint]
    select = ["E", "F", "B", "S", "BLE"]   # errores, bugs, seguridad (bandit), excepciones genéricas
    ```

3. **Instalar y ejecutar.**

    ```bash
    pre-commit install
    pre-commit run --all-files
    ```

    Lee cada error: ¿qué herramienta lo da, en qué fichero y por qué? Corrígelos. Si una regla no tiene sentido en tu proyecto, desactívala **en su fichero de configuración, con un comentario que lo justifique**.

4. **Provoca fallos.** Comprueba que cada herramienta detiene el *commit*:

    ```bash
    echo 'FROM python' > api/Dockerfile.prueba            # hadolint: DL3006, versión sin fijar
    printf 'clave:  valor\n' > prueba.yaml                  # yamllint: demasiados espacios
    ssh-keygen -t ed25519 -N "" -f ./clave-prueba -q        # detect-private-key y gitleaks
    git add . && git commit -m "Esto no debería entrar"
    rm -f api/Dockerfile.prueba prueba.yaml clave-prueba*
    ```

5. **Documentar.** Añade al `README.md` un apartado **«Cómo contribuir»** que explique cómo instalar pre-commit, qué comprueba cada herramienta y cómo ejecutarlas a mano.

6. Sube los cambios por **PR** (la rama `main` ya está protegida).

{{% /steps %}}

#### Comprobación

- [ ] `pre-commit run --all-files` termina sin errores sobre el código de MiTienda.
- [ ] El *commit* del paso 4 se rechaza y sabes qué herramienta detecta cada problema.
- [ ] Las versiones de `.pre-commit-config.yaml` son fijas (`rev:` con número, no rama).
- [ ] El `README.md` explica las validaciones.

#### Errores habituales

- **`hadolint-docker` falla con un error de Docker.** Necesita Docker en la máquina. En `ctl` sin Docker, usa el *hook* `hadolint` con el binario instalado, o instala Docker también en `ctl`.
- **Ruff reformatea `app.py` en cada *commit*.** Ejecuta `ruff format` una vez y sube el resultado.

#### Ampliación

Añade `shellcheck-py` para los scripts y `ansible-lint` (lo necesitarás en la UD06).

---

## Práctica 4.4 · Comprobaciones obligatorias en la CI

{{< practica num="4.4" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA5: e" entorno="GitHub Actions · Docker Compose" entrega="no" >}}

#### Objetivo

Repetir las validaciones en la CI, añadir una prueba de humo con los contenedores en marcha y hacer que todo ello sea **obligatorio** para fusionar en `main`.

#### Contexto

pre-commit se puede saltar. La regla de la rama no.

#### Desarrollo

{{% steps %}}

1. **El flujo de calidad.** Crea `.github/workflows/calidad.yml`:

    ```yaml
    name: calidad
    on:
      pull_request:
      push:
        branches: [main]
    permissions:
      contents: read
    jobs:
      estatico:
        name: análisis estático
        runs-on: ubuntu-latest
        steps:
          - uses: actions/checkout@v5
          - uses: actions/setup-python@v6
            with:
              python-version: "3.13"
          - run: pip install pre-commit
          - name: Validaciones de pre-commit
            run: pre-commit run --all-files --show-diff-on-failure

      humo:
        name: prueba de humo
        needs: estatico
        runs-on: ubuntu-latest
        steps:
          - uses: actions/checkout@v5
          - name: Secreto de prueba
            run: mkdir -p secrets && openssl rand -hex 16 > secrets/db_password.txt
          - name: Construir y arrancar
            run: docker compose up -d --build --wait --wait-timeout 120
          - name: Comprobar la API
            run: |
              curl -fsS http://localhost:8080/api/salud | tee salud.json
              grep -q '"db":"ok"' salud.json
              curl -fsS http://localhost:8080/api/productos | jq 'length > 0' | grep -q true
          - name: Registros si falla
            if: failure()
            run: docker compose logs --no-color
          - name: Parar
            if: always()
            run: docker compose down -v
    ```

    > [!NOTE]
    > La prueba de humo **no** comprueba todo: comprueba que la aplicación **arranca y responde**. Es la primera red de seguridad. Las pruebas unitarias y de integración se trabajan en [Integración continua](https://lorenalresusta.github.io/Integracion-Continua/).

2. **Súbelo por PR** y mira cómo aparecen las dos comprobaciones: `calidad / análisis estático` y `calidad / prueba de humo`.

3. **Hacerlas obligatorias.** Edita el ruleset `proteger-main` → **Require status checks to pass** → **Add checks** → añade las dos. Marca **Require branches to be up to date before merging**.

4. **Romper a propósito.** En una rama nueva, cambia `DB_HOST: db` por `DB_HOST: basedatos` en `compose.yaml` y abre un PR. La prueba de humo debe fallar y el botón **Merge** quedar bloqueado. Lee los registros del paso «Registros si falla» para encontrar la causa. Cierra el PR sin fusionar.

5. **Distintivo de estado.** Añade al `README.md` el distintivo del flujo:

    ```markdown
    ![calidad](https://github.com/mitienda-<tu-usuario>/mitienda/actions/workflows/calidad.yml/badge.svg)
    ```

{{% /steps %}}

#### Comprobación

- [ ] Las dos comprobaciones aparecen como **Required** en los PR.
- [ ] El PR del paso 4 no se puede fusionar y los registros muestran el error de conexión a la base de datos.
- [ ] El distintivo del `README` está en verde.

#### Errores habituales

- **No aparecen las comprobaciones al editar el ruleset.** Solo se pueden elegir las que se han ejecutado al menos una vez en los últimos días: ejecuta antes el flujo.
- **`docker compose up --wait` termina por tiempo.** Un servicio no llega a *healthy*. Mira `docker compose ps` y los registros en el paso de fallo.

#### Ampliación

Añade un trabajo que ejecute `docker build` de las dos imágenes **en paralelo** con una **matriz** (`strategy.matrix`).

---

## Práctica 4.5 · Seguridad del código y de las dependencias

{{< practica num="4.5" tipo="Guiada" duracion="1,5 h" nivel="3" ra="RA5: f, g" entorno="Trivy · Dependabot · CodeQL · GitHub Actions" entrega="no" >}}

#### Objetivo

Analizar las dependencias externas antes de desplegar y programar comprobaciones periódicas de seguridad del código.

#### Contexto

MiTienda usa Flask, gunicorn, psycopg, redis y tres imágenes base. Cualquiera de ellas puede tener mañana una vulnerabilidad grave. Quieres enterarte antes que los atacantes.

#### Desarrollo

{{% steps %}}

1. **Trivy en local.** Instálalo en `ctl` con el script oficial y fija la versión que instales:

    ```bash
    curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sudo sh -s -- -b /usr/local/bin
    trivy --version
    ```

2. **Dependencias del código** (análisis de composición):

    ```bash
    cd ~/devops/ud04/mitienda
    trivy fs --scanners vuln --severity HIGH,CRITICAL .
    ```

3. **Configuración** (Dockerfile y Compose) y **secretos**:

    ```bash
    trivy config .
    trivy fs --scanners secret .
    ```

4. **Imagen construida.** En `rev` (que tiene Docker) o con Docker en `ctl`:

    ```bash
    docker build -t mitienda-api:prueba api/
    trivy image --severity HIGH,CRITICAL mitienda-api:prueba
    trivy image --format cyclonedx --output sbom-api.json mitienda-api:prueba    # inventario (SBOM)
    ```

    Anota cuántas vulnerabilidades vienen de la **imagen base** y cuántas de tus **dependencias de Python**.

5. **Dependabot.** Crea `.github/dependabot.yml` para que abra PR de actualización cada semana:

    ```yaml
    version: 2
    updates:
      - package-ecosystem: pip
        directory: /api
        schedule: {interval: weekly}
      - package-ecosystem: docker
        directories: ["/api", "/web"]
        schedule: {interval: weekly}
      - package-ecosystem: github-actions
        directory: /
        schedule: {interval: weekly}
    ```

    Y en **Settings → Code security** activa **Dependabot alerts** y **Dependabot security updates**.

6. **CodeQL.** En la misma página, **Code scanning → CodeQL analysis → Set up → Default**. Analizará el Python de la API en cada PR y una vez a la semana.

7. **Análisis programado.** Crea `.github/workflows/seguridad.yml`, que se ejecuta **cada noche** y en cada PR, y bloquea si hay vulnerabilidades críticas:

    ```yaml
    name: seguridad
    on:
      pull_request:
      schedule:
        - cron: "30 2 * * *"         # todas las noches a las 02:30 UTC
      workflow_dispatch:
    permissions:
      contents: read
    env:
      TRIVY_VERSION: "0.67.2"        # fija la última versión estable publicada
    jobs:
      dependencias:
        name: dependencias y configuración
        runs-on: ubuntu-latest
        steps:
          - uses: actions/checkout@v5
          - name: Instalar Trivy
            run: |
              curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh \
                | sh -s -- -b "$HOME/.local/bin" "v${TRIVY_VERSION}"
          - name: Dependencias (falla con CRITICAL)
            run: trivy fs --scanners vuln --severity CRITICAL --exit-code 1 .
          - name: Configuración y secretos
            run: trivy fs --scanners misconfig,secret --severity HIGH,CRITICAL --exit-code 1 .
    ```

8. **Una dependencia vulnerable.** En una rama, cambia `requirements.txt` a una versión antigua con vulnerabilidades conocidas, por ejemplo `flask==2.2.0`, y abre un PR. Comprueba que `seguridad` falla y lee el CVE que lo provoca. Cierra el PR.

9. **Excepciones documentadas.** Si una vulnerabilidad no te afecta y no tiene arreglo, se documenta en `.trivyignore` con el motivo y la fecha de revisión:

    ```text
    # CVE-AAAA-NNNNN: afecta a una función que MiTienda no usa. Revisar el 2027-03-01.
    CVE-AAAA-NNNNN
    ```

10. Haz obligatoria la comprobación `seguridad / dependencias y configuración` en el ruleset.

{{% /steps %}}

#### Comprobación

- [ ] Tienes el informe de Trivy de la imagen y el fichero `sbom-api.json`.
- [ ] Dependabot ha abierto al menos un PR o muestra que todo está al día en **Insights → Dependency graph → Dependabot**.
- [ ] El flujo `seguridad` aparece con su programación nocturna en **Actions**.
- [ ] El PR con `flask==2.2.0` queda bloqueado.

#### Errores habituales

- **Trivy tarda mucho la primera vez.** Descarga su base de datos de vulnerabilidades; las siguientes ejecuciones son rápidas.
- **El flujo programado no se ejecuta.** `schedule` solo funciona en la rama por defecto y GitHub lo desactiva si el repositorio pasa 60 días sin actividad.

#### Ampliación

Sustituye las etiquetas `@v5` y `@v6` de las acciones por el *hash* completo de su *commit* y deja que Dependabot las mantenga al día. ¿Qué riesgo de la cadena de suministro evitas?

---

## Práctica 4.6 · Catálogo de herramientas

{{< practica num="4.6" tipo="Autónoma" duracion="0,5 h" nivel="1" ra="RA5: a, b" entorno="Markdown" entrega="ud04/p4.6-catalogo.md" >}}

#### Enunciado

Elabora el catálogo de herramientas del equipo de MiTienda en dos tablas:

1. **Herramientas de despliegue en contenedores** que usará el curso (al menos seis): categoría, objetivo, cómo funciona en una frase y una alternativa.
2. **Herramientas de validación** configuradas en esta unidad: tipo (estilo, pruebas, SAST, secretos, dependencias, configuración, imágenes), qué detecta, dónde se ejecuta (pre-commit, PR, programado) y si **bloquea** la fusión.

Termina con un párrafo: ¿qué tipo de problema **no** detecta ninguna de las herramientas configuradas?

---

## Tarea del proyecto · El repositorio del equipo

{{< practica etiqueta="Proyecto" num="UD04" tipo="Proyecto" duracion="0,5 h" nivel="2" ra="RA5: c, d, e, f, g" entorno="GitHub" entrega="Enlace al repositorio mitienda" >}}

El repositorio `mitienda` de tu organización debe tener, al terminar la unidad:

- Equipos con roles mínimos y `docs/accesos.md`.
- Ruleset de `main` con PR, revisión de propietarios, *commits* firmados y las tres comprobaciones obligatorias.
- `.pre-commit-config.yaml`, `.yamllint`, `ruff.toml`, `.github/dependabot.yml`, `calidad.yml` y `seguridad.yml`.
- *Secret protection*, alertas de Dependabot y CodeQL activos.
- `README.md` con el distintivo de estado y el apartado «Cómo contribuir».

Mueve la épica de la UD04 a **Done** en el tablero.
