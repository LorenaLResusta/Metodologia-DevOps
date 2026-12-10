---
title: "UD01 · Prácticas"
weight: 2
bookToc: true
---

# UD01 · Prácticas

{{< ra "RA1:a,b,c,d,e" >}}

En estas prácticas vives las dos formas de trabajar, montas el tablero del equipo de MiTienda y ves, por primera vez, un cambio de código que se convierte solo en un contenedor en marcha.

| Práctica | Tipo | Nivel | Horas | CE principales |
|---|---|---|--:|---|
| [1.1 Cascada frente a Scrum: el mismo encargo dos veces](#práctica-11--cascada-frente-a-scrum-el-mismo-encargo-dos-veces) | Guiada | ●○○ | 1 | RA1: a, b |
| [1.2 Un tablero ágil en GitHub Projects](#práctica-12--un-tablero-ágil-en-github-projects) | Guiada | ●○○ | 1,5 | RA1: c |
| [1.3 Del commit al contenedor](#práctica-13--del-commit-al-contenedor) | Guiada | ●●○ | 1,5 | RA1: d, e |
| [1.4 Informe: ¿qué metodología para cada empresa?](#práctica-14--informe-qué-metodología-para-cada-empresa) | Autónoma | ●○○ | 0,5 | RA1: a, b, c |
| [Tarea del proyecto · Plan de trabajo de MiTienda](#tarea-del-proyecto--plan-de-trabajo-de-mitienda) | Proyecto | ●○○ | 0,5 | RA1: b, c |
| **Total** | | | **5 h** | |

## Preparación

Necesitas una cuenta de **GitHub** con la verificación en dos pasos activada y la máquina `ctl` con Git y GitHub CLI ([entorno](/guia/entorno/)). Para la práctica 1.3, también `rev` con Docker.

```bash
git config --global user.name "Nombre Apellidos"
git config --global user.email "tu-correo@ejemplo.com"
gh auth login        # GitHub.com · HTTPS · navegador
mkdir -p ~/devops/ud01 && cd ~/devops/ud01
```

---

## Práctica 1.1 · Cascada frente a Scrum: el mismo encargo dos veces

{{< practica num="1.1" tipo="Guiada" duracion="1 h" nivel="1" ra="RA1: a, b" entorno="Papel, pósits y cronómetro" entrega="no" >}}

#### Objetivo

Experimentar en primera persona las diferencias entre trabajar en cascada y en iteraciones cortas.

#### Contexto

Una clienta quiere un **folleto publicitario** de MiTienda (una hoja A4). La profesora hace de clienta y **cambia de opinión** a mitad del ejercicio, como en la vida real.

#### Desarrollo

{{% steps %}}

1. **Equipos.** Formad grupos de cuatro. Cada grupo hará el encargo dos veces.

2. **Ronda en cascada (20 min).** Repartid las fases: una persona escribe los requisitos (5 min), otra hace el diseño en sucio (5 min), otra lo «programa» a limpio (5 min) y la última lo revisa (5 min). **Nadie habla con la clienta salvo quien escribe los requisitos.** A los 12 minutos la clienta anuncia: «Ah, el folleto tiene que destacar los envíos gratis».

3. **Ronda Scrum (20 min).** Cuatro *sprints* de 5 minutos. Al final de cada uno enseñáis el folleto a la clienta (*sprint review*, 1 min) y decidís qué mejorar. El cambio de la clienta llega en el segundo sprint.

4. **Retrospectiva (15 min).** Completad la tabla:

    | Pregunta | Cascada | Scrum |
    |---|---|---|
    | ¿Cuándo vio la clienta algo por primera vez? | | |
    | ¿Cuánto costó incorporar el cambio? | | |
    | ¿Cuánto esperó cada persona sin trabajar? | | |
    | ¿Qué documento se generó y quién lo leyó? | | |
    | ¿Qué resultado gustó más a la clienta? | | |

{{% /steps %}}

#### Comprobación

- [ ] La tabla está completa y cada fila tiene una observación concreta (minutos, número de cambios).
- [ ] Sabéis señalar en qué momento de la ronda en cascada se produjo un «traspaso» que perdió información.

#### Errores habituales

- **Hablar con la clienta en la ronda en cascada.** Rompe el experimento: la gracia es notar cómo se pierde información entre fases.

#### Ampliación

Repetid la ronda Scrum con un límite de trabajo en curso de **un solo elemento** a la vez (Kanban). ¿Cambia el resultado?

---

## Práctica 1.2 · Un tablero ágil en GitHub Projects

{{< practica num="1.2" tipo="Guiada" duracion="1,5 h" nivel="1" ra="RA1: c" entorno="GitHub Projects · GitHub CLI" entrega="no" >}}

#### Objetivo

Organizar el trabajo de un equipo con un tablero ágil conectado a un repositorio: *backlog*, historias de usuario, estimaciones, iteraciones y límites de trabajo en curso.

#### Contexto

El equipo de MiTienda va a empezar a trabajar. Antes de escribir una línea de código necesita saber **qué** hay que hacer y **en qué orden**.

#### Desarrollo

{{% steps %}}

1. **Repositorio de pruebas.** Crea un repositorio público para practicar:

    ```bash
    gh repo create tablero-ud01 --public --add-readme --clone
    cd tablero-ud01
    ```

2. **Etiquetas.** Crea etiquetas para clasificar el trabajo:

    ```bash
    gh label create historia --color 0E8A16 --description "Historia de usuario"
    gh label create error    --color D73A4A --description "Algo no funciona"
    gh label create tarea    --color 1D76DB --description "Trabajo técnico"
    gh label create infra    --color 5319E7 --description "Infraestructura y despliegue"
    ```

3. **Plantilla de historia de usuario.** Crea `.github/ISSUE_TEMPLATE/historia.md`:

    ```markdown
    ---
    name: Historia de usuario
    about: Una necesidad contada desde el punto de vista de quien la tiene
    labels: historia
    ---
    **Como** <tipo de usuario>
    **quiero** <acción>
    **para** <beneficio>

    ### Criterios de aceptación
    - [ ] ...
    ```

    ```bash
    git add .github && git commit -m "Plantilla de historia de usuario" && git push
    ```

4. **Historias.** Crea al menos seis *issues* para MiTienda (desde la web con la plantilla o con `gh issue create`). Por ejemplo:

    ```bash
    gh issue create --label historia --title "Ver el stock de cada producto" \
      --body "Como cliente quiero ver el stock para no comprar algo agotado."
    gh issue create --label infra --title "Entorno de revisión antes de producción" \
      --body "Como dueña quiero probar los cambios antes de que los vean los clientes."
    ```

5. **El proyecto.** En GitHub, entra en tu perfil → **Projects** → **New project** → plantilla **Kanban**. Llámalo *MiTienda*. Añade las *issues* del repositorio (botón **+ Add item** y escribe `#`).

6. **Campos personalizados.** Añade los campos:
    - **Estimación** (número): puntos de historia, 1, 2, 3, 5 u 8.
    - **Iteración** (*Iteration*): iteraciones de 2 semanas.
    - **Prioridad** (selección): Alta, Media, Baja.

7. **Límite de trabajo en curso.** En la columna **In progress**, abre el menú de la columna → **Set limit** → 3.

8. **Vista de sprint.** Crea una nueva vista de tipo **Table**, agrupada por **Iteración**, y otra de tipo **Roadmap**. Planifica la primera iteración arrastrando tres historias.

9. **Cerrar desde el código.** Crea una rama, haz un cambio y abre un *pull request* cuya descripción diga `Closes #1`. Al fusionarlo, comprueba que la *issue* 1 se cierra sola y se mueve a **Done**.

    ```bash
    git switch -c stock
    echo "- Mostrar stock" >> README.md
    git commit -am "Mostrar stock en el catálogo" && git push -u origin stock
    gh pr create --fill --body "Closes #1"
    gh pr merge --squash --delete-branch
    ```

{{% /steps %}}

#### Comprobación

- [ ] El tablero tiene al menos seis elementos con estimación y prioridad.
- [ ] La columna *In progress* tiene límite 3 y se marca en rojo si lo superas.
- [ ] La *issue* 1 está cerrada y enlazada con el *pull request* que la resolvió.

#### Errores habituales

- **El *pull request* no cierra la *issue*.** La palabra clave (`Closes`, `Fixes`, `Resolves`) debe estar en la **descripción** del PR o en el mensaje del *commit*, y el PR debe fusionarse en la **rama por defecto**.
- **No ves el proyecto desde el repositorio.** En el repositorio, pestaña **Projects** → **Link a project**.

#### Ampliación

Activa en el proyecto el **flujo de trabajo integrado** *Item added to project → Status: Todo* y *Pull request merged → Status: Done* (menú **⋯ → Workflows**).

---

## Práctica 1.3 · Del commit al contenedor

{{< practica num="1.3" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA1: d, e" entorno="GitHub Actions · GitHub Container Registry · Docker Engine" entrega="no" >}}

#### Objetivo

Ver de principio a fin un flujo CI/CD sencillo: cada *commit* construye una imagen de contenedor, la publica en un registro y esa misma imagen se ejecuta en un servidor.

#### Contexto

Antes de construir los entornos de verdad, la dueña de MiTienda quiere entender «eso de que el código se despliega solo». Le preparas una demostración de diez minutos.

#### Desarrollo

{{% steps %}}

1. **Una aplicación mínima.** En `ctl`:

    ```bash
    cd ~/devops/ud01
    gh repo create hola-cicd --public --clone && cd hola-cicd
    mkdir -p web
    echo '<h1>MiTienda · versión 1</h1>' > web/index.html
    cat > Dockerfile <<'EOF'
    FROM nginxinc/nginx-unprivileged:1.29-alpine
    COPY web/ /usr/share/nginx/html/
    EXPOSE 8080
    EOF
    ```

2. **El flujo de trabajo.** Crea `.github/workflows/imagen.yml`:

    ```yaml
    name: Construir y publicar la imagen
    on:
      push:
        branches: [main]
    permissions:
      contents: read
      packages: write        # permiso para publicar en ghcr.io
    jobs:
      imagen:
        runs-on: ubuntu-latest
        steps:
          - uses: actions/checkout@v5
          - name: Iniciar sesión en el registro
            run: echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u "${{ github.actor }}" --password-stdin
          - name: Construir
            run: |
              IMAGEN=ghcr.io/${GITHUB_REPOSITORY,,}
              docker build -t "$IMAGEN:${GITHUB_SHA::7}" -t "$IMAGEN:latest" .
          - name: Publicar
            run: docker push --all-tags ghcr.io/${GITHUB_REPOSITORY,,}
    ```

    > [!NOTE]
    > `${GITHUB_REPOSITORY,,}` pasa el nombre a minúsculas (los registros no las admiten) y `${GITHUB_SHA::7}` toma los siete primeros caracteres del *commit*: así cada imagen queda **identificada con el cambio que la produjo**.

3. **Primer despliegue.** Sube los cambios y mira el flujo en marcha:

    ```bash
    git add . && git commit -m "Primera versión" && git push
    gh run watch
    ```

4. **Paquete público.** En GitHub, perfil → **Packages** → `hola-cicd` → **Package settings** → **Change visibility** → *Public*. Así `rev` puede descargarla sin credenciales.

5. **Ejecutar la imagen en el servidor.**

    ```bash
    ssh rev docker run -d --name hola -p 8080:8080 ghcr.io/<tu-usuario>/hola-cicd:latest
    curl -s http://rev:8080
    ```

6. **Un cambio.** Cambia el texto a «versión 2», haz *commit* y *push*. Cuando termine el flujo, actualiza el servidor:

    ```bash
    ssh rev 'docker pull ghcr.io/<tu-usuario>/hola-cicd:latest && docker rm -f hola && \
      docker run -d --name hola -p 8080:8080 ghcr.io/<tu-usuario>/hola-cicd:latest'
    curl -s http://rev:8080
    ```

7. **Volver atrás.** Lista las versiones y arranca la anterior por su etiqueta:

    ```bash
    gh api /user/packages/container/hola-cicd/versions --jq '.[].metadata.container.tags'
    ssh rev 'docker rm -f hola && docker run -d --name hola -p 8080:8080 ghcr.io/<tu-usuario>/hola-cicd:<sha-anterior>'
    ```

8. **Reflexiona.** Dibuja el flujo que acabas de montar y marca qué partes son **CI**, cuáles **entrega** y cuál sería **despliegue continuo** si el paso 6 fuera automático.

{{% /steps %}}

#### Comprobación

- [ ] La pestaña **Actions** muestra dos ejecuciones correctas.
- [ ] El registro tiene tres etiquetas: dos *hashes* de *commit* y `latest`.
- [ ] `curl http://rev:8080` muestra la versión que elijas, incluida la anterior.

#### Errores habituales

- **`denied: permission_denied` al publicar.** Falta `permissions: packages: write` o el repositorio no tiene permiso de escritura de paquetes (**Settings → Actions → General → Workflow permissions**).
- **`manifest unknown` en `rev`.** El paquete sigue siendo privado o el nombre tiene mayúsculas.
- **El puerto 8080 está ocupado.** Borra el contenedor anterior con `docker rm -f hola`.

#### Ampliación

Usa la etiqueta `latest` solo en demostraciones: ¿por qué es peligrosa en producción? Escribe tu respuesta y vuelve a ella en la UD05.

---

## Práctica 1.4 · Informe: ¿qué metodología para cada empresa?

{{< practica num="1.4" tipo="Autónoma" duracion="0,5 h" nivel="1" ra="RA1: a, b, c" entorno="Markdown" entrega="ud01/p1.4-informe.md" >}}

#### Enunciado

Recomienda una metodología (cascada, Scrum, Kanban o combinación) y una herramienta de gestión para cada caso, justificándolo con lo visto en la teoría:

1. Una ingeniería que desarrolla el software de control de un **marcapasos**, con certificación sanitaria obligatoria.
2. Una ***startup*** de reparto que lanza funciones nuevas cada semana según lo que piden los usuarios.
3. El **departamento de sistemas** de un ayuntamiento, que atiende incidencias y pequeños proyectos.
4. **MiTienda**.

Para cada caso: metodología, herramienta, dos argumentos a favor y un riesgo.

---

## Tarea del proyecto · Plan de trabajo de MiTienda

{{< practica etiqueta="Proyecto" num="UD01" tipo="Proyecto" duracion="0,5 h" nivel="1" ra="RA1: b, c" entorno="GitHub Projects" entrega="Enlace al tablero" >}}

Prepara el tablero con el que trabajará el equipo de MiTienda durante el módulo:

- Una **épica** (*issue* con etiqueta `epica`) por unidad de la UD02 a la UD06, con sus historias o tareas como **subissues**.
- Una **definición de terminado** escrita en el `README` del repositorio (por ejemplo: «revisado por otra persona, validaciones en verde, desplegado en revisión, documentado»).
- La primera iteración planificada.

Guarda el tablero: lo usarás en las siguientes unidades para mover cada tarea del proyecto.
