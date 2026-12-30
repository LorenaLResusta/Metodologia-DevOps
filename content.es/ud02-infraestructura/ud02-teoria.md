---
title: "UD02 · Teoría"
weight: 1
bookToc: true
---

# UD02 · Infraestructura propia o en la nube

## Resumen del tema

Hasta hace poco, montar un servicio exigía comprar servidores, buscarles un sitio con refrigeración y electricidad y esperar semanas a que llegaran. La **nube** convierte todo eso en un servicio que se pide en minutos y se paga por uso. No siempre es más barata ni siempre es la mejor opción: hay que saber **qué se gana y qué se pierde** en cada caso.

{{< ra "RA2:a,b,c,d,e,f" >}}

> [!TIP]
> **Desde cero.** Tener servidores propios es como **comprar un coche**: pagas mucho al principio, es tuyo, lo mantienes tú y está parado la mayor parte del día. La nube es como **alquilar o usar un VTC**: pagas solo cuando lo usas y no te preocupas del taller, pero si lo usas a todas horas puede salir más caro que comprarlo.

### Objetivos de aprendizaje

- Definir la infraestructura propia y la infraestructura en la nube.
- Explicar cómo funciona la nube y por qué cambia el modelo de negocio.
- Analizar los beneficios y los inconvenientes de cada opción.
- Distinguir infraestructura de nube y arquitectura de nube.
- Identificar los componentes hardware y software de una nube y caracterizar sus servidores, redes, almacenamiento y software.

---

## 1. Infraestructura TI

La **infraestructura de tecnologías de la información (TI)** es el conjunto de recursos que necesita una organización para ejecutar sus aplicaciones: hardware (servidores, almacenamiento, red), software (sistemas operativos, virtualización, bases de datos) e instalaciones (centro de datos, energía, refrigeración, seguridad física).

### 1.1 Infraestructura propia (*on premise*)

La organización **compra y gestiona** todos los recursos, en sus instalaciones o en un centro de datos de terceros donde alquila espacio (*colocation* o *housing*).

- Control total del hardware, de los datos y de la configuración.
- Inversión inicial alta y planificación a años vista.
- El equipo de sistemas se ocupa de todo: compras, garantías, parches, sustitución de discos, copias de seguridad, climatización…

### 1.2 Infraestructura en la nube

El **NIST** (Instituto Nacional de Estándares y Tecnología de EE. UU.) definió en 2011 la computación en la nube como un modelo que permite el acceso ubicuo, cómodo y bajo demanda, a través de la red, a un conjunto compartido de recursos configurables que se aprovisionan y liberan rápidamente con un esfuerzo mínimo de gestión. Esa definición incluye **cinco características esenciales**:

| Característica | Qué significa | Ejemplo |
|---|---|---|
| **Autoservicio bajo demanda** | Pides recursos tú mismo, sin hablar con nadie | Crear una máquina virtual desde la consola en un minuto |
| **Acceso amplio por red** | Se usa desde cualquier sitio con protocolos estándar | Consola web, línea de órdenes, API |
| **Recursos compartidos** (*pooling*) | El proveedor reparte su hardware entre muchos clientes (multiinquilino) | Tu VM comparte servidor físico con otras de otros clientes |
| **Elasticidad rápida** | Los recursos crecen y decrecen según la demanda | Pasar de 2 a 20 servidores en Black Friday y volver a 2 |
| **Servicio medido** | Se mide y se factura el uso real | Pagar por hora de CPU, GB almacenado o GB transferido |

## 2. Cómo funciona la nube

Un proveedor de nube (Amazon Web Services, Microsoft Azure, Google Cloud, OVHcloud, Oracle Cloud…) construye **centros de datos enormes** y los agrupa geográficamente:

```mermaid
flowchart TB
    subgraph Región [Región · p. ej. eu-south-2 Aragón]
        subgraph Z1 [Zona de disponibilidad a]
            D1[Centro de datos]
        end
        subgraph Z2 [Zona de disponibilidad b]
            D2[Centro de datos]
        end
        subgraph Z3 [Zona de disponibilidad c]
            D3[Centro de datos]
        end
    end
    Z1 <-->|enlaces privados<br/>de baja latencia| Z2
    Z2 <--> Z3
    E[Ubicaciones de borde<br/>CDN] --- Región
```

- **Región**: zona geográfica con varios centros de datos (hay regiones en Madrid, Aragón, Fráncfort, París…). Elegir región decide la **latencia** para tus usuarios y **qué leyes** se aplican a los datos.
- **Zona de disponibilidad**: uno o varios centros de datos con energía, red y refrigeración independientes, separados kilómetros de las demás zonas de la región. Repartir un servicio entre zonas lo protege de la caída de un centro entero.
- **Ubicaciones de borde**: puntos de presencia cerca de los usuarios para la red de distribución de contenidos (CDN) y el DNS.

Sobre ese hardware, el proveedor ejecuta una capa de **virtualización y automatización** (hipervisores, redes definidas por software, almacenamiento distribuido) controlada por una **API**. Todo lo que haces en la consola web acaba siendo una llamada a esa API; por eso la nube se puede automatizar con código, como harás en la UD05.

### 2.1 El modelo de negocio: de CAPEX a OPEX

| Concepto | Infraestructura propia | Nube |
|---|---|---|
| Tipo de gasto | **CAPEX** (*capital expenditure*): inversión en activos que se amortizan en años | **OPEX** (*operational expenditure*): gasto corriente mensual |
| Cuándo se paga | Por adelantado | Por uso, a final de mes |
| Capacidad | Hay que comprar para el **pico** previsto | Se ajusta a la demanda real |
| Riesgo | Si el proyecto fracasa, el hardware ya está comprado | Se apagan los recursos y se deja de pagar |
| Economía de escala | Limitada | El proveedor compra millones de servidores y reparte costes |

Para un negocio que empieza o que tiene picos muy marcados, convertir CAPEX en OPEX es la principal ventaja de la nube. Para cargas **estables y previsibles** durante años, la infraestructura propia puede salir más barata: algunas empresas han hecho el camino contrario (*cloud repatriation*) por eso.

Los proveedores ofrecen además **modelos de precio** distintos: bajo demanda (el más caro, sin compromiso), **reservas o planes de ahorro** de uno o tres años (descuentos importantes a cambio de compromiso) e **instancias de subasta** (*spot*), muy baratas pero que el proveedor puede retirar con poco aviso.

{{< ilustra id="ud02-capex-opex" alt="Gasto acumulado. Con servidores propios hay un gasto grande al principio y otro al renovar. En la nube el gasto empieza en cero y crece con el uso. Las líneas se pueden cruzar." pie="La nube no siempre es más barata: depende de cuánto se use y durante cuánto tiempo." >}}

### 2.2 El coste total de propiedad (TCO)

Comparar el precio de un servidor con el precio de una VM en la nube es un error clásico. Hay que comparar el **coste total de propiedad** (*total cost of ownership*) durante la vida útil del equipo, normalmente tres a cinco años:

| Coste | Propio | Nube |
|---|---|---|
| Servidores, almacenamiento, red | Compra y amortización | Incluido en el precio por hora |
| Licencias de virtualización y sistema | Sí | Depende del servicio |
| Electricidad y refrigeración | Sí | Incluido |
| Espacio, seguridad física, seguros | Sí | Incluido |
| Personal de sistemas | Todo el mantenimiento | Menos mantenimiento físico, más gestión de costes y seguridad |
| Transferencia de datos de salida | Contrato con el operador | **Se paga por GB** y es fácil olvidarlo |
| Copias de seguridad y recuperación ante desastres | Segundo centro de datos | Servicios y zonas adicionales |

## 3. Beneficios e inconvenientes

| Beneficios de la nube | Inconvenientes y riesgos |
|---|---|
| **Agilidad**: recursos en minutos, ideal para probar ideas | **Dependencia del proveedor** (*vendor lock-in*): servicios propios difíciles de migrar |
| **Elasticidad**: pagar solo por lo que se usa | **Coste impredecible** si no se controla: recursos olvidados, transferencia de salida |
| **Alcance global**: regiones en todo el mundo | **Soberanía y cumplimiento**: dónde están los datos y qué leyes se aplican (RGPD, ENS) |
| **Alta disponibilidad** con varias zonas | **Dependencia de la conexión a Internet** |
| **Servicios gestionados**: bases de datos, colas, IA sin instalarlos | **Modelo de responsabilidad compartida** mal entendido |
| **Seguridad física** y certificaciones del proveedor | Menor control sobre el hardware y el rendimiento |

### 3.1 El modelo de responsabilidad compartida

En la nube la seguridad se **reparte**: el proveedor protege la nube (centros de datos, hardware, hipervisor) y el cliente protege lo que pone **en** la nube (sus datos, sus usuarios, la configuración de su red, sus sistemas operativos). La frontera se mueve según el modelo de servicio, como verás en la UD03. La mayoría de las filtraciones en la nube no se deben a fallos del proveedor sino a **configuraciones del cliente**: almacenamiento público por error, claves subidas a un repositorio, puertos abiertos a Internet.

{{< ilustra id="ud02-responsabilidad" alt="Responsabilidad compartida. El proveedor protege la nube: edificios, servidores, red. El cliente protege lo que pone en ella: datos, usuarios y permisos, configuración." pie="El proveedor cierra el edificio; la puerta de tu piso la cierras tú." >}}

## 4. Infraestructura de nube frente a arquitectura de nube

Son dos conceptos que se confunden a menudo:

| | Infraestructura de nube | Arquitectura de nube |
|---|---|---|
| **Qué es** | Los **componentes** que hacen funcionar la nube: hardware, virtualización, almacenamiento, red | El **diseño** que dice cómo se combinan esos componentes para una solución concreta |
| **Analogía** | Los ladrillos, las vigas y las tuberías | Los planos del edificio |
| **Ejemplo** | Servidores físicos, hipervisor, discos, conmutadores, balanceadores | «Web en dos zonas detrás de un balanceador, base de datos gestionada con réplica y copias diarias en otra región» |
| **Quién la decide** | El proveedor (en nube pública) | El cliente, con ayuda de guías como los *Well-Architected Frameworks* |

Los marcos de **buena arquitectura** de los proveedores (AWS Well-Architected, Azure Well-Architected, Google Cloud Architecture Framework) coinciden en cinco o seis pilares: **excelencia operativa, seguridad, fiabilidad, eficiencia del rendimiento, optimización de costes y sostenibilidad**.

## 5. Componentes de la nube

### 5.1 Hardware

- **Servidores** de alta densidad en bastidores (*racks*), con muchos núcleos y mucha memoria, pensados para ejecutar cientos de máquinas virtuales o contenedores.
- **Almacenamiento** en cabinas o, cada vez más, en discos locales de muchos servidores unidos por software (almacenamiento definido por software).
- **Red** con conmutadores de alta velocidad (25, 100, 400 Gb/s), enrutadores y enlaces entre zonas y regiones.
- **Instalaciones**: alimentación redundante (SAI, generadores), refrigeración y seguridad física.
- **Aceleradores**: GPU y chips específicos para inteligencia artificial.

### 5.2 Software

- **Hipervisores** (KVM, Xen, Hyper-V, Nitro en AWS) que crean las máquinas virtuales.
- **Plataforma de gestión** (en nube privada: OpenStack, Proxmox VE, VMware, Apache CloudStack) que orquesta cómputo, red y almacenamiento.
- **Red definida por software** (SDN): redes virtuales, subredes, enrutadores y cortafuegos que se crean por API.
- **Almacenamiento definido por software**: Ceph, por ejemplo.
- **Plataformas de contenedores**: Docker, Kubernetes.
- **Servicios de identidad y API** que autentican cada petición.

### 5.3 Los cuatro bloques que usarás

| Bloque | Qué ofrece | Ejemplos en la nube pública | Equivalente propio |
|---|---|---|---|
| **Cómputo** | Máquinas virtuales, contenedores, funciones | Amazon EC2, Azure Virtual Machines, Google Compute Engine, Amazon ECS, Cloud Run | VMs en Proxmox, servidores Docker |
| **Redes** | Redes privadas virtuales (VPC), subredes, IP públicas, balanceadores, DNS, CDN | Amazon VPC, Azure Virtual Network, Route 53, CloudFront | VLAN, cortafuegos, HAProxy, BIND |
| **Almacenamiento** | **Bloque** (discos de VM), **archivo** (carpetas compartidas) y **objeto** (ficheros por HTTP) | Amazon EBS, EFS y S3; Azure Disk, Files y Blob | Discos, NFS, Garage o SeaweedFS |
| **Software y servicios** | Bases de datos, colas, monitorización, identidad, IA | Amazon RDS, Azure SQL, CloudWatch, IAM | PostgreSQL, RabbitMQ, Prometheus, LDAP |

> [!NOTE]
> El **almacenamiento de objetos** (el famoso S3) merece atención: no tiene carpetas ni discos, sino **cubos** (*buckets*) donde se guardan objetos a los que se accede por HTTP. Es barato, casi infinito y lo usan las copias de seguridad, las webs estáticas y los ficheros de estado de herramientas como OpenTofu. Existen servidores compatibles con S3 que puedes instalar en tu propia infraestructura, como Garage o SeaweedFS.

## Resumen

- **On premise**: compras y gestionas todo. **Nube**: autoservicio, red, recursos compartidos, elasticidad y pago por uso (NIST).
- La nube se organiza en **regiones** y **zonas de disponibilidad** y se controla por **API**.
- Cambia el modelo de negocio de **CAPEX** a **OPEX**. Hay que comparar el **TCO**, no solo el precio por hora.
- Seguridad: **responsabilidad compartida** entre proveedor y cliente.
- **Infraestructura** son los componentes; **arquitectura**, el diseño que los combina.
- Componentes: **cómputo, redes, almacenamiento** (bloque, archivo, objeto) y **software**.

## Autoevaluación

{{< quiz >}}
- q: "¿Cuál de estas NO es una de las cinco características esenciales de la nube según el NIST?"
  options: ["Autoservicio bajo demanda", "Elasticidad rápida", "Servicio medido", "Hardware dedicado a cada cliente"]
  answer: 3
  explain: "La nube se basa justo en lo contrario: recursos compartidos entre muchos clientes (multiinquilino)."
- q: "Una empresa compra 10 servidores que amortizará en 5 años. ¿Qué tipo de gasto es?"
  options: ["OPEX", "CAPEX", "TCO", "Spot"]
  answer: 1
  explain: "La compra de activos que se amortizan es una inversión de capital (CAPEX)."
- q: "Para protegerte de que se caiga un centro de datos completo, repartes los servidores entre..."
  options: ["Varias regiones de borde", "Varias zonas de disponibilidad de la misma región", "Varias subredes de la misma zona", "Varios cubos S3"]
  answer: 1
  explain: "Las zonas de disponibilidad tienen energía, red y refrigeración independientes dentro de una misma región."
- q: "Un cubo de almacenamiento queda público por error y se filtran datos. Según la responsabilidad compartida, ¿de quién es el fallo?"
  options: ["Del proveedor de nube", "Del cliente, que configuró el cubo", "De nadie, es un riesgo aceptado", "Del fabricante de los discos"]
  answer: 1
  explain: "El proveedor protege la nube; la configuración de los recursos que crea el cliente es responsabilidad del cliente."
- q: "«Web en dos zonas detrás de un balanceador y base de datos gestionada con réplica» describe..."
  options: ["La infraestructura de nube", "La arquitectura de nube", "El modelo de negocio", "El TCO"]
  answer: 1
  explain: "Es un diseño que combina componentes para una solución concreta: arquitectura."
- q: "Quieres guardar copias de seguridad a bajo coste y acceder a ellas por HTTP. ¿Qué tipo de almacenamiento eliges?"
  options: ["Bloque", "Archivo", "Objeto", "Memoria"]
  answer: 2
  explain: "El almacenamiento de objetos (tipo S3) es barato, escalable y accesible por HTTP: ideal para copias y archivos estáticos."
{{< /quiz >}}

## Vídeos y recursos para aprender desde cero

{{< recurso tipo="Vídeo" titulo="¿Qué es la nube? Explicado fácil" autor="YouTube (español)" url="https://www.youtube.com/results?search_query=que+es+la+computacion+en+la+nube+explicado" desc="Una explicación visual de regiones, servicios y pago por uso." >}}
{{< recurso tipo="Curso" titulo="AWS Cloud Practitioner Essentials" autor="AWS Skill Builder (gratis, con subtítulos)" url="https://skillbuilder.aws/" desc="Curso oficial introductorio: infraestructura global, servicios básicos y precios." >}}
{{< recurso tipo="Docs" titulo="Definición de computación en la nube (SP 800-145)" autor="NIST" url="https://csrc.nist.gov/pubs/sp/800/145/final" desc="El documento de tres páginas que todo el mundo cita." >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado la unidad? Intenta ganar la medalla en el [juego](/ud02-infraestructura/ud02-juego/): quiz, parejas y caza de errores.

## Referencias

- Mell, P. y Grance, T. *The NIST Definition of Cloud Computing*. NIST SP 800-145, 2011.
- AWS. *Infraestructura global*: <https://aws.amazon.com/es/about-aws/global-infrastructure/>
- Microsoft. *Azure Well-Architected Framework*: <https://learn.microsoft.com/es-es/azure/well-architected/>
- Centro Criptológico Nacional. *Guías CCN-STIC de servicios en la nube*.
