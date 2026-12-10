---
title: "UD03 · Prácticas"
weight: 2
bookToc: true
---

# UD03 · Prácticas

{{< ra "RA3:a,b,c,d,e,f" "RA4:a,b,c,d,e" >}}

Ahora sí tocas una nube pública. Montas la misma base de datos en dos modelos de servicio, escribes tu primera función sin servidor y terminas con dos herramientas de decisión que usarás en la vida profesional: una matriz de decisión y una política de gobernanza.

| Práctica | Tipo | Nivel | Horas | CE principales |
|---|---|---|--:|---|
| [3.1 La misma base de datos en IaaS y en PaaS](#práctica-31--la-misma-base-de-datos-en-iaas-y-en-paas) | Guiada | ●●○ | 1,5 | RA4: a, b, c, e |
| [3.2 Una función sin servidor](#práctica-32--una-función-sin-servidor) | Guiada | ●●○ | 1,5 | RA4: d |
| [3.3 Matriz de decisión del modelo de nube](#práctica-33--matriz-de-decisión-del-modelo-de-nube) | Guiada | ●○○ | 1 | RA3: a, b, c, d, e |
| [3.4 Gobernanza de un entorno híbrido](#práctica-34--gobernanza-de-un-entorno-híbrido) | Autónoma | ●●○ | 1 | RA3: f |
| [Tarea del proyecto · Modelo de nube de MiTienda](#tarea-del-proyecto--modelo-de-nube-de-mitienda) | Proyecto | ●●○ | 0,5 | RA3: d; RA4: e |
| **Total** | | | **5,5 h** | |

## Preparación

Las prácticas 3.1, 3.2 y 3.4 usan el **AWS Academy Learner Lab**: la profesora te invita al curso y, desde **Modules → Learner Lab**, pulsas **Start Lab** y luego **AWS** cuando el indicador se pone verde. El laboratorio tiene un crédito limitado y se apaga solo al cabo de unas horas.

> [!WARNING]
> El crédito es **para todo el curso**. Al terminar cada práctica, **borra lo que hayas creado** (está indicado en el último paso) y pulsa **End Lab**. Trabaja siempre en la región **us-east-1** salvo que la profesora diga otra cosa: el Learner Lab limita las regiones disponibles.

---

## Práctica 3.1 · La misma base de datos en IaaS y en PaaS

{{< practica num="3.1" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA4: a, b, c, e" entorno="AWS Learner Lab · Amazon EC2 · Amazon RDS for PostgreSQL" entrega="no" >}}

#### Objetivo

Comparar, con las manos, qué trabajo hace el cliente y qué hace el proveedor en un servicio IaaS y en uno PaaS.

#### Contexto

MiTienda necesita una base de datos PostgreSQL en la nube. Pruebas las dos opciones habituales y cronometras el esfuerzo de cada una.

#### Desarrollo

{{% steps %}}

1. **IaaS: una máquina virtual.** En la consola, **EC2 → Launch instance**:
    - Nombre `db-iaas`, imagen **Debian 13** (o Amazon Linux 2023), tipo `t3.micro`.
    - **Key pair**: `vockey` (la del laboratorio; descarga `labsuser.pem` desde **AWS Details**).
    - **Network settings**: permite SSH solo desde **My IP**.
    - **Etiquetas**: `proyecto=mitienda`, `entorno=pruebas`, `responsable=<tu-usuario>`.

2. **Instala PostgreSQL tú mismo** y anota el tiempo que tardas desde el paso 1:

    ```bash
    chmod 400 labsuser.pem
    ssh -i labsuser.pem admin@<IP-pública>          # ec2-user en Amazon Linux
    sudo apt update && sudo apt install -y postgresql
    sudo -u postgres psql -c "select version();"
    ```

    Escribe en una lista **todo lo que tendrías que hacer para dejarlo en producción**: parches, copias, réplica, supervisión, ampliar el disco…

3. **PaaS: una base de datos gestionada.** **RDS → Create database**:
    - **Standard create**, motor **PostgreSQL**, plantilla **Free tier** (o **Dev/Test**).
    - Identificador `db-paas`, usuario `tienda`, contraseña generada por ti.
    - Clase `db.t3.micro`, 20 GB, sin acceso público.
    - Copias automáticas: 1 día. Añade las mismas etiquetas.

    Mientras se crea (unos 10 minutos), recorre las opciones que **no has tenido que hacer tú**: copias automáticas, ventana de mantenimiento, actualizaciones menores automáticas, métricas, réplica en otra zona (*Multi-AZ*).

4. **Conéctate desde la VM** a la base de datos gestionada. En el grupo de seguridad de `db-paas`, permite el puerto 5432 **solo desde el grupo de seguridad de la VM**. Después:

    ```bash
    psql "host=<endpoint-de-rds> user=tienda dbname=postgres sslmode=require" -c "select version();"
    ```

5. **SaaS.** No hace falta crear nada: ya usas uno. Abre GitHub y localiza en tu cuenta qué parte del servicio controlas (repositorios, usuarios, permisos) y cuál no (servidores, base de datos, copias).

6. **Tabla comparativa.** Rellena:

    | | IaaS (EC2) | PaaS (RDS) | SaaS (GitHub) |
    |---|---|---|---|
    | Tiempo hasta tener el servicio | | | |
    | ¿Quién instala y parchea? | | | |
    | ¿Quién hace las copias? | | | |
    | ¿Puedo entrar al sistema operativo? | | | |
    | Coste por hora (consulta la página de precios) | | | |
    | Trabajo pendiente para producción | | | |

7. **Limpieza.** Borra `db-paas` (sin instantánea final) y termina `db-iaas`. Comprueba en **EC2 → Instances** y **RDS → Databases** que no queda nada.

{{% /steps %}}

#### Comprobación

- [ ] Has ejecutado `select version();` en las dos bases de datos.
- [ ] La conexión a RDS se hace sin acceso público, solo desde el grupo de seguridad de la VM.
- [ ] La tabla está completa y no quedan recursos encendidos.

#### Errores habituales

- **`Connection timed out` contra RDS.** El grupo de seguridad de la base de datos no admite el de la VM, o están en VPC distintas.
- **`Permission denied (publickey)`.** Usuario incorrecto (`admin` en Debian, `ec2-user` en Amazon Linux) o permisos de la clave distintos de 400.
- **No te deja crear la instancia.** El Learner Lab limita tipos y tamaños: usa `t3.micro`.

#### Ampliación

Activa **Multi-AZ** en una base de datos de prueba y fuerza un *failover* con **Reboot with failover**. ¿Cuánto tarda en volver a responder?

---

## Práctica 3.2 · Una función sin servidor

{{< practica num="3.2" tipo="Guiada" duracion="1,5 h" nivel="2" ra="RA4: d" entorno="AWS Learner Lab · AWS Lambda · Python 3.13" entrega="no" >}}

#### Objetivo

Crear, invocar y medir una función sin servidor, y observar el arranque en frío y el pago por uso.

#### Contexto

MiTienda quiere enviar un aviso cuando el stock de un producto baje de cinco unidades. Es una tarea pequeña que se ejecuta pocas veces: candidata perfecta para Serverless.

#### Desarrollo

{{% steps %}}

1. **Crear la función.** **Lambda → Create function → Author from scratch**:
    - Nombre `aviso-stock`, entorno **Python 3.13**.
    - **Permissions → Use an existing role → LabRole** (el Learner Lab no deja crear roles).

2. **El código.** Sustituye el contenido de `lambda_function.py`:

    ```python
    import json
    import os
    import time

    UMBRAL = int(os.environ.get("UMBRAL", "5"))
    ARRANQUE = time.time()          # se ejecuta solo al crear la instancia

    def lambda_handler(event, context):
        cuerpo = event.get("body") or "{}"
        datos = json.loads(cuerpo) if isinstance(cuerpo, str) else cuerpo
        producto = datos.get("producto", "desconocido")
        stock = int(datos.get("stock", 0))
        aviso = stock < UMBRAL
        if aviso:
            print(f"AVISO: quedan {stock} unidades de {producto}")
        return {
            "statusCode": 200,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "producto": producto,
                "aviso": aviso,
                "instancia_creada_hace_s": round(time.time() - ARRANQUE, 1),
            }),
        }
    ```

    Pulsa **Deploy**. En **Configuration → Environment variables** añade `UMBRAL=5`.

3. **Probar.** En **Test**, crea el evento `stock-bajo`:

    ```json
    { "body": "{\"producto\": \"Camiseta\", \"stock\": 3}" }
    ```

    Ejecútalo y mira el resultado, la **duración**, la **duración facturada** y la **memoria usada**.

4. **Exponerla por HTTP.** **Configuration → Function URL → Create function URL**, autenticación **NONE** (solo para la práctica). Desde `ctl`:

    ```bash
    URL=https://<id>.lambda-url.us-east-1.on.aws/
    curl -s -X POST "$URL" -d '{"producto":"Taza","stock":2}'
    ```

    > [!NOTE]
    > Si tu Learner Lab no permite URL de función, sigue con el botón **Test**: el resto de la práctica funciona igual.

5. **Arranque en frío.** Lanza diez peticiones seguidas y fíjate en `instancia_creada_hace_s`: la primera la crea una instancia nueva y las siguientes la **reutilizan**. Espera 15 minutos sin llamarla y repite: verás otra instancia nueva.

    ```bash
    for i in $(seq 10); do curl -s -o /dev/null -w "%{time_total}\n" -X POST "$URL" -d '{"stock":9}'; done
    ```

6. **Registros.** En **Monitor → View CloudWatch logs** busca las líneas `AVISO`. Fíjate en la línea `REPORT` con `Init Duration`: solo aparece en los arranques en frío.

7. **Coste.** Con la [página de precios de Lambda](https://aws.amazon.com/es/lambda/pricing/), calcula el coste mensual de 100 000 invocaciones de 200 ms con 128 MB. Compáralo con tener una VM `t3.micro` encendida todo el mes.

8. **Limpieza.** Borra la URL de la función y la función.

{{% /steps %}}

#### Comprobación

- [ ] La función devuelve `"aviso": true` con stock 2 y `false` con stock 9.
- [ ] Has medido la diferencia de tiempo entre la primera petición y las siguientes.
- [ ] Has localizado `Init Duration` en los registros.
- [ ] Tienes el cálculo de coste mensual de ambas opciones.

#### Errores habituales

- **`KeyError` o `JSONDecodeError`.** El evento de prueba no tiene `body` como texto JSON. Revisa las comillas escapadas.
- **`AccessDenied` al crear la función.** No has elegido `LabRole`.

#### Ampliación

Haz que la función se ejecute **cada hora** con una regla de **Amazon EventBridge Scheduler**. ¿Qué tipo de evento recibe ahora?

---

## Práctica 3.3 · Matriz de decisión del modelo de nube

{{< practica num="3.3" tipo="Guiada" duracion="1 h" nivel="1" ra="RA3: a, b, c, d, e" entorno="LibreOffice Calc" entrega="no" >}}

#### Objetivo

Elegir el modelo de implementación de nube con un método objetivo y defendible: una **matriz de decisión ponderada**.

#### Contexto

Una consultora te pasa cuatro clientes y quiere una recomendación razonada para cada uno.

| Cliente | Situación |
|---|---|
| **Clínica dental** con historias clínicas | Datos de salud (categoría especial del RGPD), 15 usuarios, poco crecimiento |
| **Tienda de moda** online | Picos enormes en rebajas, equipo técnico pequeño |
| **Ayuntamiento** mediano | Debe cumplir el ENS, tiene un centro de datos con equipos de hace dos años |
| **Empresa de videojuegos** | Jugadores en Europa y América, analítica avanzada, IA para moderar chats |

#### Desarrollo

{{% steps %}}

1. **Criterios y pesos.** En la hoja de cálculo, define cinco criterios con un peso que sume 100 %: funcionalidad, seguridad y cumplimiento, escalabilidad, coste y complejidad de gestión.

2. **Puntuación.** Para el primer cliente, puntúa de 1 a 5 cada modelo (pública, privada, híbrida, multinube) en cada criterio. Calcula la puntuación ponderada con `=SUMAPRODUCTO(pesos; puntuaciones)`.

3. **Pesos por cliente.** Los pesos **no son iguales** para todos: la clínica da más peso a la seguridad y la tienda a la escalabilidad. Copia la hoja para cada cliente y ajusta los pesos.

4. **Decisión.** Para cada cliente, anota el modelo ganador y si te parece razonable. Si el resultado no te convence, revisa los pesos: la matriz ayuda a pensar, no decide por ti.

5. **Híbrida o multinube.** Para el cliente donde haya ganado una de las dos, explica por qué es una y no la otra.

{{% /steps %}}

#### Comprobación

- [ ] Hay cuatro hojas, una por cliente, con pesos distintos que suman 100 %.
- [ ] Cada recomendación tiene una frase de justificación que no repite la puntuación.
- [ ] Sabes explicar la diferencia entre híbrida y multinube con uno de los clientes.

#### Ampliación

Añade un sexto criterio, **soberanía de los datos**, y recalcula. ¿Cambia alguna decisión?

---

## Práctica 3.4 · Gobernanza de un entorno híbrido

{{< practica num="3.4" tipo="Autónoma" duracion="1 h" nivel="2" ra="RA3: f" entorno="AWS Learner Lab · Markdown" entrega="ud03/p3.4-gobernanza.md + capturas" >}}

#### Enunciado

El ayuntamiento de la práctica 3.3 ha decidido una nube **híbrida**: su centro de datos más una nube pública. Redacta su **política de gobernanza mínima** (una página) y demuestra dos de sus medidas en el Learner Lab.

1. **Política** con estos apartados: identidad y roles (quién puede crear recursos), etiquetas obligatorias (al menos cuatro, con valores permitidos), presupuestos y alertas, regiones permitidas, red entre el centro de datos y la nube, registros y auditoría.
2. **Demostración 1 · Etiquetas.** Crea dos recursos baratos (un cubo S3 y un grupo de seguridad), uno con las etiquetas de tu política y otro sin ellas. Usa **Resource Groups & Tag Editor** para encontrar el recurso **sin etiquetas**. Captura la búsqueda.
3. **Demostración 2 · Presupuesto.** Intenta crear un presupuesto mensual de 5 $ con alerta al 80 % en **Billing → Budgets**. Si el Learner Lab no lo permite, documenta los pasos y explica qué alternativa usarías (por ejemplo, una alarma de CloudWatch sobre la facturación estimada).
4. Borra los recursos creados.

---

## Tarea del proyecto · Modelo de nube de MiTienda

{{< practica etiqueta="Proyecto" num="UD03" tipo="Proyecto" duracion="0,5 h" nivel="2" ra="RA3: d; RA4: e" entorno="Markdown" entrega="docs/modelo-nube.md" >}}

Completa `docs/modelo-nube.md` con una tabla que indique, para **cada componente** de MiTienda (web, API, base de datos, caché, copias, repositorio de código, tablero del equipo), el **modelo de implementación**, el **modelo de servicio**, un servicio concreto y su coste mensual aproximado.

Termina con una conclusión: ¿qué parte prepararás en este módulo **con tus propios servidores** (`rev` y `prod`) y qué parte dejarías en la nube cuando MiTienda crezca?
