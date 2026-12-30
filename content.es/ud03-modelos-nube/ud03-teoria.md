---
title: "UD03 · Teoría"
weight: 1
bookToc: true
---

# UD03 · Modelos de nube y de servicio

## Resumen del tema

La nube se clasifica de dos formas que se combinan. Según **quién la usa y dónde está**, hay nube **pública**, **privada**, **híbrida** y **multinube** (modelos de implementación). Según **qué parte gestiona el proveedor**, hay **IaaS**, **PaaS**, **SaaS** y **Serverless** (modelos de servicio). Elegir bien es una decisión de funcionalidad, seguridad, escalabilidad y coste.

{{< ra "RA3:a,b,c,d,e,f" "RA4:a,b,c,d,e" >}}

> [!TIP]
> **Desde cero.** Piensa en la comida. Cocinar en casa con lo que compras es la infraestructura propia. **IaaS** es alquilar una cocina equipada: cocinas tú. **PaaS** es un servicio de *catering* donde tú eliges el menú y ellos cocinan. **SaaS** es ir a un restaurante: solo comes. **Serverless** es pedir un plato suelto a domicilio cuando tienes hambre y pagar solo ese plato.

### Objetivos de aprendizaje

- Describir la nube pública, privada e híbrida y diferenciar la nube híbrida de la multinube.
- Elegir un modelo de implementación según funcionalidad, seguridad, escalabilidad y coste.
- Analizar las necesidades de administración y gobernanza de los entornos híbridos y multinube.
- Describir los modelos IaaS, PaaS, SaaS y Serverless y comparar servicios de cada uno.

---

## 1. Modelos de implementación

### 1.1 Nube pública

Un proveedor ofrece sus recursos a **cualquier cliente** a través de Internet. El hardware es del proveedor y se comparte entre muchos clientes (multiinquilino), aislados por software.

- **Ejemplos**: Amazon Web Services, Microsoft Azure, Google Cloud, Oracle Cloud, OVHcloud, IBM Cloud.
- **A favor**: sin inversión inicial, elasticidad casi ilimitada, cientos de servicios gestionados, alcance global.
- **En contra**: menos control, dependencia del proveedor, costes que crecen si no se vigilan, dudas sobre soberanía de los datos.

### 1.2 Nube privada

La infraestructura se dedica a **una sola organización**. Puede estar en sus instalaciones o en un proveedor que se la reserva (nube privada alojada). Lo que la hace «nube» y no un centro de datos tradicional es que ofrece **autoservicio, API y elasticidad** a los equipos internos.

- **Software**: OpenStack, Proxmox VE, VMware Cloud Foundation, Apache CloudStack, OpenNebula (proyecto europeo), y Kubernetes como plataforma de contenedores.
- **A favor**: control total, datos en casa, cumplimiento normativo más sencillo, coste previsible con cargas estables.
- **En contra**: inversión inicial, capacidad limitada a lo comprado, personal especializado.

> [!NOTE]
> En [Despliegue de plataformas de contenedores](https://lorenalresusta.github.io/Despliegue-Contenedores/) se estudia cómo crear **nubes privadas virtuales (VPC)** con un hipervisor. No confundas: una VPC es una red aislada **dentro** de una nube (pública o privada), no una nube privada en sí.

### 1.3 Nube híbrida

Combina **nube privada (o infraestructura propia) y nube pública**, conectadas para funcionar como un conjunto: las aplicaciones y los datos pueden moverse entre ellas.

```mermaid
flowchart LR
    subgraph Privada [Centro de datos propio]
        DB[(Base de datos<br/>de clientes)]
        ERP[ERP interno]
    end
    subgraph Pública [Nube pública]
        WEB[Web y API<br/>escalables]
        CDN[CDN]
        BK[(Copias<br/>almacenamiento de objetos)]
    end
    WEB <-->|VPN o enlace dedicado| DB
    DB -->|copia cifrada| BK
    CDN --> WEB
```

Usos típicos:

- **Desbordamiento** (*cloud bursting*): la carga normal va en casa y los picos se derivan a la nube.
- **Datos sensibles en casa, aplicación en la nube**.
- **Copias y recuperación ante desastres** en la nube.
- **Migración progresiva**: se mueven los servicios poco a poco.

### 1.4 Multinube

Usa **servicios de varios proveedores de nube pública** a la vez (por ejemplo, cómputo en AWS, analítica en Google Cloud y ofimática en Microsoft 365).

| | Híbrida | Multinube |
|---|---|---|
| **Qué combina** | Privada o propia **+** pública | **Varias públicas** (puede incluir también privada) |
| **Objetivo habitual** | Mantener datos o sistemas en casa y aprovechar la nube | Elegir lo mejor de cada proveedor, evitar depender de uno, cumplir requisitos de región |
| **Integración** | Suele ser fuerte: las cargas se mueven entre ambas | A menudo cada nube ejecuta cargas distintas |
| **Ejemplo** | ERP en casa y tienda web en AWS | Web en Azure, copias en OVHcloud, IA en Google Cloud |

Una organización puede ser **a la vez** híbrida y multinube.

### 1.5 Nube comunitaria y soberana

- **Comunitaria**: compartida por organizaciones con necesidades comunes (por ejemplo, administraciones públicas o universidades).
- **Soberana**: nube cuyos datos y operación quedan bajo jurisdicción y control europeos. Es la respuesta a la preocupación por leyes de otros países que permiten acceder a datos de proveedores extranjeros. Iniciativas como **Gaia-X** o las ofertas soberanas de los grandes proveedores responden a esta necesidad. En España, el **Esquema Nacional de Seguridad (ENS)** exige que los proveedores de las administraciones públicas estén certificados.

### 1.6 Cómo elegir

| Criterio | Pública | Privada | Híbrida | Multinube |
|---|---|---|---|---|
| **Funcionalidad** (servicios disponibles) | Muy alta | La que instales | Alta | Máxima |
| **Seguridad y control** | Compartida | Máximo control | Alto para lo que queda en casa | Compleja: varias políticas |
| **Escalabilidad** | Casi ilimitada | Limitada al hardware | Alta (picos a la pública) | Muy alta |
| **Coste** | Bajo al empezar; variable | Alto al empezar; estable | Intermedio | Riesgo de duplicar costes |
| **Complejidad de gestión** | Baja | Alta | Alta | Muy alta |

## 2. Administración y gobernanza de entornos híbridos y multinube

Cuantas más nubes, más difícil saber **qué hay, quién lo creó, cuánto cuesta y si cumple las normas**. La **gobernanza** es el conjunto de políticas y herramientas para responder a esas preguntas.

| Área | Problema | Práctica recomendada |
|---|---|---|
| **Identidad** | Usuarios distintos en cada nube | Identidad centralizada con inicio de sesión único (SSO, SAML, OpenID Connect), roles y mínimo privilegio |
| **Inventario** | Nadie sabe qué recursos existen | **Etiquetas** obligatorias (proyecto, entorno, responsable, centro de coste) e infraestructura como código |
| **Costes** (FinOps) | Facturas sorpresa | Presupuestos y alertas, informes por etiqueta, apagar lo que no se usa |
| **Seguridad y cumplimiento** | Configuraciones distintas en cada nube | Políticas como código (Azure Policy, AWS Organizations SCP, Open Policy Agent), auditoría centralizada |
| **Red** | Conexiones entre nubes y con la oficina | VPN o enlaces dedicados, direccionamiento IP planificado sin solapamientos |
| **Operación** | Monitorización dispersa | Monitorización y registros centralizados (Prometheus, Grafana, OpenTelemetry) |
| **Portabilidad** | Dependencia de servicios propios | Contenedores, Kubernetes y herramientas multinube como **OpenTofu** o **Ansible** |

> [!NOTE]
> **FinOps** es la práctica de gestionar el coste de la nube entre técnicos, finanzas y negocio. Empieza por algo sencillo: **todo recurso lleva etiquetas** y **todo proyecto tiene un presupuesto con alerta**.

## 3. Modelos de servicio

Cada modelo indica **hasta dónde gestiona el proveedor**. Cuanto más arriba, menos trabajo y menos control:

| Capa | Propio | IaaS | CaaS | PaaS | Serverless (FaaS) | SaaS |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Datos y usuarios | Tú | Tú | Tú | Tú | Tú | Tú |
| Aplicación | Tú | Tú | Tú | Tú | Tú (solo funciones) | Proveedor |
| Entorno de ejecución | Tú | Tú | Tú (imagen) | Proveedor | Proveedor | Proveedor |
| Sistema operativo | Tú | Tú | Proveedor | Proveedor | Proveedor | Proveedor |
| Virtualización | Tú | Proveedor | Proveedor | Proveedor | Proveedor | Proveedor |
| Servidores, red, almacenamiento | Tú | Proveedor | Proveedor | Proveedor | Proveedor | Proveedor |

Fíjate en la primera fila: **los datos y los usuarios siempre son responsabilidad del cliente**, en cualquier modelo.

### 3.1 IaaS: infraestructura como servicio

El proveedor ofrece **máquinas virtuales, redes y discos**. Tú instalas y mantienes el sistema operativo y todo lo de encima.

- **Ejemplos**: Amazon EC2, Azure Virtual Machines, Google Compute Engine, OVHcloud Public Cloud.
- **Cuándo**: necesitas control del sistema operativo, migrar aplicaciones tal cual (*lift and shift*), software con requisitos especiales.
- **Pago**: por hora o segundo de máquina encendida y por GB de disco.

### 3.2 CaaS: contenedores como servicio

Un punto intermedio cada vez más usado: entregas una **imagen de contenedor** y el proveedor la ejecuta, con o sin orquestador gestionado.

- **Ejemplos**: Kubernetes gestionado (Amazon EKS, Azure AKS, Google GKE), Amazon ECS con Fargate, Azure Container Apps, Google Cloud Run.
- **Cuándo**: ya trabajas con contenedores y no quieres mantener servidores. Es el modelo natural del curso.

### 3.3 PaaS: plataforma como servicio

Entregas el **código** (o una imagen) y el proveedor se ocupa del sistema operativo, del entorno de ejecución, del escalado y de los parches.

- **Ejemplos**: Azure App Service, AWS Elastic Beanstalk, Google App Engine, Heroku. También las **bases de datos gestionadas** (Amazon RDS, Azure Database for PostgreSQL, Cloud SQL).
- **Cuándo**: equipos de desarrollo que quieren centrarse en la aplicación.
- **Cuidado**: menos control y más dependencia de la plataforma.

### 3.4 SaaS: software como servicio

Usas una **aplicación terminada** a través del navegador o de una API. No instalas ni mantienes nada.

- **Ejemplos**: Microsoft 365, Google Workspace, GitHub, Jira, Salesforce, Shopify.
- **Cuándo**: necesidades estándar (correo, ofimática, gestión de proyectos, una tienda online sencilla).
- **Pago**: por usuario y mes, normalmente.

### 3.5 Serverless: sin servidor

El nombre engaña: hay servidores, pero **no los ves ni los gestionas** y **no pagas cuando no se usan**. Escribes **funciones** pequeñas que se ejecutan como respuesta a un **evento** (una petición HTTP, un fichero subido, un mensaje en una cola, una hora programada).

- **Ejemplos de funciones** (FaaS, *functions as a service*): AWS Lambda, Azure Functions, Google Cloud Run functions, Cloudflare Workers. En nube privada: OpenFaaS, Knative.
- **Otros servicios sin servidor**: bases de datos (DynamoDB, Firestore), colas, almacenamiento de objetos.
- **A favor**: escala a cero (coste nulo sin uso) y escala automáticamente; nada que parchear.
- **En contra**: **arranque en frío** (la primera petición tarda más), límites de tiempo de ejecución, depuración más difícil, fuerte dependencia del proveedor.

```mermaid
sequenceDiagram
    participant U as Usuario
    participant G as Pasarela de API
    participant F as Función
    participant S as Almacenamiento
    U->>G: POST /pedido
    G->>F: evento (se crea la instancia si no existe)
    F->>S: guarda el pedido
    F-->>G: 201 Creado
    G-->>U: respuesta
    Note over F: sin peticiones durante un rato,<br/>la instancia desaparece y no se paga
```

### 3.6 Comparativa: un mismo servicio en cada modelo

Una base de datos PostgreSQL para MiTienda:

| Modelo | Cómo sería | Tú te ocupas de | Coste orientativo |
|---|---|---|---|
| **Propio** | PostgreSQL en el servidor de la oficina | Todo | Compra del servidor + tiempo del técnico |
| **IaaS** | Una VM en la nube con PostgreSQL instalado | Sistema, PostgreSQL, parches, copias, réplicas | Precio de la VM y el disco |
| **CaaS** | Contenedor `postgres:17` en un Kubernetes gestionado | Imagen, volumen persistente, copias | Nodos del clúster |
| **PaaS** | Base de datos gestionada (Amazon RDS) | Esquema, usuarios, consultas | Algo más que la VM, pero incluye copias y parches |
| **Serverless** | Aurora Serverless o Neon, que escalan a cero | Esquema y consultas | Por uso real |
| **SaaS** | Una tienda en Shopify: ni siquiera ves la base de datos | Catálogo y pedidos | Cuota mensual |

{{< ilustra id="ud03-servicios-nube" alt="Qué parte gestiona cada uno. En tu propio servidor lo gestionas todo. En IaaS el proveedor pone la red, los servidores y la virtualización. En PaaS, además, el sistema y el entorno. En SaaS lo pone todo y tú solo lo usas." pie="En azul, lo que gestionas tú; en naranja, lo que gestiona el proveedor." >}}

## 4. Criterios para elegir el modelo de servicio

1. **¿Es una necesidad estándar?** Correo, ofimática, gestión de proyectos → **SaaS**.
2. **¿Es tu aplicación, ya en contenedores?** → **CaaS** o **PaaS**.
3. **¿Son tareas cortas, esporádicas y disparadas por eventos?** → **Serverless**.
4. **¿Necesitas controlar el sistema operativo o migrar sin cambios?** → **IaaS**.
5. Revisa siempre: datos personales y dónde se guardan, coste a 3 años, facilidad para salir del proveedor y conocimientos del equipo.

## Resumen

- **Pública**: de cualquiera, compartida. **Privada**: de una organización, con autoservicio. **Híbrida**: privada + pública integradas. **Multinube**: varias públicas.
- Más nubes exigen más **gobernanza**: identidad, etiquetas, presupuestos, políticas y monitorización centralizadas.
- **IaaS** → máquinas; **CaaS** → contenedores; **PaaS** → plataforma para tu código; **Serverless** → funciones por evento, sin coste en reposo; **SaaS** → aplicación terminada.
- Los **datos y usuarios** son siempre responsabilidad del cliente.

## Autoevaluación

{{< quiz >}}
- q: "Una empresa guarda la base de datos de clientes en su centro de datos y ejecuta la web en Azure, conectadas por VPN. ¿Qué modelo es?"
  options: ["Pública", "Privada", "Híbrida", "Multinube"]
  answer: 2
  explain: "Combina infraestructura propia o privada con una nube pública, integradas: es híbrida."
- q: "Usar AWS para el cómputo y Google Cloud para la analítica es un ejemplo de..."
  options: ["Nube privada", "Multinube", "Nube comunitaria", "IaaS"]
  answer: 1
  explain: "Varias nubes públicas de proveedores distintos: multinube."
- q: "¿Qué práctica de gobernanza permite saber cuánto cuesta cada proyecto en la nube?"
  options: ["Usar contraseñas largas", "Etiquetar todos los recursos con proyecto y centro de coste", "Usar siempre la región más barata", "Desactivar la monitorización"]
  answer: 1
  explain: "Las etiquetas permiten agrupar recursos y costes por proyecto, entorno o responsable."
- q: "En PaaS, ¿quién aplica los parches del sistema operativo?"
  options: ["El cliente", "El proveedor", "Nadie, no tiene sistema operativo", "Depende del día"]
  answer: 1
  explain: "En PaaS el proveedor gestiona sistema operativo y entorno de ejecución; el cliente aporta el código y los datos."
- q: "Un proceso convierte cada imagen subida en una miniatura y se ejecuta unas pocas veces al día. ¿Qué modelo es más eficiente?"
  options: ["IaaS con una VM encendida siempre", "Serverless con una función disparada por el evento de subida", "SaaS", "Nube privada"]
  answer: 1
  explain: "Una función sin servidor se ejecuta solo cuando llega el evento y no cuesta nada el resto del tiempo."
- q: "¿Qué es el arranque en frío en Serverless?"
  options: ["Encender el centro de datos", "La latencia extra de la primera petición, cuando hay que crear la instancia de la función", "Un tipo de copia de seguridad", "Reiniciar la VM"]
  answer: 1
  explain: "Si no hay ninguna instancia activa, la plataforma la crea al llegar la petición y esa petición tarda más."
{{< /quiz >}}

## Vídeos y recursos para aprender desde cero

{{< recurso tipo="Vídeo" titulo="IaaS, PaaS y SaaS explicados" autor="YouTube (español)" url="https://www.youtube.com/results?search_query=iaas+paas+saas+explicado+espa%C3%B1ol" desc="Las diferencias entre modelos de servicio con ejemplos cotidianos." >}}
{{< recurso tipo="Docs" titulo="Tipos de computación en la nube" autor="Microsoft Learn" url="https://learn.microsoft.com/es-es/training/modules/describe-cloud-compute/" desc="Módulo gratuito sobre modelos de implementación y de servicio." >}}
{{< recurso tipo="Docs" titulo="Fundamentos de FinOps" autor="FinOps Foundation" url="https://www.finops.org/introduction/what-is-finops/" desc="Qué es la gestión financiera de la nube y por dónde empezar." >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado la unidad? Intenta ganar la medalla en el [juego](/ud03-modelos-nube/ud03-juego/): quiz, parejas y caza de errores.

## Referencias

- Mell, P. y Grance, T. *The NIST Definition of Cloud Computing*. NIST SP 800-145.
- Centro Criptológico Nacional. *CCN-STIC 823: Utilización de servicios en la nube*.
- AWS. *Overview of Amazon Web Services* (documento técnico).
- Cloud Native Computing Foundation. *Serverless Whitepaper*.
