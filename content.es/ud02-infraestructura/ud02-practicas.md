---
title: "UD02 · Prácticas"
weight: 2
bookToc: true
---

# UD02 · Prácticas

{{< ra "RA2:a,b,c,d,e,f" >}}

En esta unidad no instalas nada: **mides, calculas y decides**. Haces el inventario de la instalación actual de MiTienda, la «reconstruyes» en una nube pública con la calculadora de precios y escribes un informe con una recomendación argumentada.

| Práctica | Tipo | Nivel | Horas | CE principales |
|---|---|---|--:|---|
| [2.1 Inventario y coste total de una instalación propia](#práctica-21--inventario-y-coste-total-de-una-instalación-propia) | Guiada | ●○○ | 1,5 | RA2: a, c, e |
| [2.2 Recorrido por una nube pública y su calculadora de precios](#práctica-22--recorrido-por-una-nube-pública-y-su-calculadora-de-precios) | Guiada | ●●○ | 1 | RA2: b, d, f |
| [2.3 Informe: ¿migrar a la nube?](#práctica-23--informe-migrar-a-la-nube) | Autónoma | ●●○ | 1 | RA2: a, b, c |
| [Tarea del proyecto · Dónde vive MiTienda](#tarea-del-proyecto--dónde-vive-mitienda) | Proyecto | ●○○ | 0,5 | RA2: c, d |
| **Total** | | | **4 h** | |

## Preparación

Una hoja de cálculo (LibreOffice Calc) y un navegador. Para la práctica 2.2, la [calculadora de precios de AWS](https://calculator.aws/) o la de [Azure](https://azure.microsoft.com/es-es/pricing/calculator/); no hace falta cuenta.

---

## Práctica 2.1 · Inventario y coste total de una instalación propia

{{< practica num="2.1" tipo="Guiada" duracion="1,5 h" nivel="1" ra="RA2: a, c, e" entorno="LibreOffice Calc · Linux" entrega="no" >}}

#### Objetivo

Identificar los componentes hardware y software de una infraestructura propia y calcular su coste total de propiedad a cinco años.

#### Contexto

El servidor actual de MiTienda es una torre en un armario de la oficina. Antes de proponer nada, necesitas saber **qué hay** y **cuánto cuesta de verdad**.

#### Desarrollo

{{% steps %}}

1. **Inventario de hardware.** Usa la máquina `prod` como si fuera el servidor real y recoge sus datos:

    ```bash
    ssh prod 'hostnamectl; lscpu | grep -E "Model name|^CPU\(s\)"; free -h; lsblk -d -o NAME,SIZE,ROTA,MODEL; ip -br addr'
    ```

2. **Inventario de software.**

    ```bash
    ssh prod 'cat /etc/os-release | head -2; docker version --format "{{.Server.Version}}"; dpkg -l | wc -l; systemctl list-units --type=service --state=running --no-pager | head -20'
    ```

3. **Completa la ficha** con los datos reales de MiTienda que te da la profesora:

    | Componente | Detalle | Precio de compra | Vida útil |
    |---|---|--:|--:|
    | Servidor torre | 8 núcleos, 32 GB, 2 × 1 TB SSD en RAID 1 | 2 800 € | 5 años |
    | SAI | 1 500 VA | 350 € | 5 años |
    | Conmutador y cortafuegos | Gestionables | 600 € | 5 años |
    | Disco externo de copias | 4 TB USB | 120 € | 3 años |
    | Licencias | Debian y Docker Engine: 0 € | 0 € | |

4. **Costes de funcionamiento anuales.** Añade una hoja con:
    - **Electricidad**: el servidor consume unos 150 W de media las 24 horas. Calcula los kWh al año (150 W × 24 h × 365 / 1000) y multiplícalos por 0,15 €/kWh.
    - **Conexión a Internet** con IP fija: 60 €/mes.
    - **Mantenimiento**: 4 horas al mes de un técnico a 30 €/hora.
    - **Imprevistos**: un disco al año (150 €).

5. **TCO a cinco años.** Suma la compra (repuestos incluidos) y cinco años de funcionamiento. Calcula también el coste **mensual equivalente** (TCO / 60).

6. **Riesgos no económicos.** Anota en una lista qué pasaría con este servidor si hubiera un corte eléctrico de 4 horas, un robo, un incendio en la oficina o un pico de visitas diez veces mayor.

{{% /steps %}}

#### Comprobación

- [ ] La hoja separa la **inversión inicial** (CAPEX) de los **costes anuales** (OPEX).
- [ ] El consumo eléctrico anual sale en torno a 1 300 kWh.
- [ ] Tienes el TCO a cinco años y el coste mensual equivalente.
- [ ] La lista de riesgos tiene al menos cuatro escenarios con su consecuencia.

#### Errores habituales

- **Olvidar el coste del personal.** Suele ser el mayor coste de una infraestructura propia.
- **Comparar solo el precio del servidor.** Sin electricidad, conexión, copias y mantenimiento, el cálculo no vale.

#### Ampliación

Añade el coste de un **segundo emplazamiento** para recuperación ante desastres (otro servidor en casa de la dueña con copia diaria). ¿Cuánto sube el TCO?

---

## Práctica 2.2 · Recorrido por una nube pública y su calculadora de precios

{{< practica num="2.2" tipo="Guiada" duracion="1 h" nivel="2" ra="RA2: b, d, f" entorno="Calculadora de precios de AWS o Azure" entrega="no" >}}

#### Objetivo

Caracterizar los servicios de cómputo, red, almacenamiento y software de una nube pública y estimar el coste mensual de una arquitectura.

#### Contexto

Quieres saber cuánto costaría ejecutar lo mismo en la nube. La calculadora oficial del proveedor te obliga a decidir **cada componente**, así que es un buen ejercicio de arquitectura.

#### Desarrollo

{{% steps %}}

1. **Región.** Abre la calculadora y elige una región en España (en AWS, *Europe (Spain)* `eu-south-2`; en Azure, *Spain Central*). Anota por qué la región importa: latencia, leyes y precio.

2. **Arquitectura A: «levantar y mover».** Una sola máquina virtual equivalente al servidor actual:
    - **Cómputo**: instancia de uso general con 8 vCPU y 32 GB (en AWS, la familia `m7i` o `m7g`), Linux, bajo demanda, 730 horas/mes.
    - **Almacenamiento de bloque**: 200 GB SSD de uso general (EBS `gp3`).
    - **Copias**: 500 GB en almacenamiento de objetos.
    - **Red**: 100 GB al mes de transferencia de salida a Internet.

3. **Arquitectura B: «ajustada».** La carga real de MiTienda cabe en mucho menos:
    - Cómputo: instancia de 2 vCPU y 4 GB.
    - Base de datos **gestionada** (Amazon RDS for PostgreSQL o Azure Database for PostgreSQL), la instancia más pequeña, 20 GB.
    - Mismo almacenamiento de copias y transferencia.

4. **Modelos de precio.** Para la arquitectura B, compara el coste del cómputo **bajo demanda** con un **plan de ahorro o reserva a 1 año** y a **3 años**.

5. **Clasifica** cada servicio que has añadido en una tabla con cuatro columnas: cómputo, red, almacenamiento (indica si es de bloque, archivo u objeto) y software o servicio gestionado.

6. **Infraestructura o arquitectura.** Escribe dos frases: una que describa la **infraestructura** que pone el proveedor y otra que describa la **arquitectura** que has diseñado.

{{% /steps %}}

#### Comprobación

- [ ] Tienes el coste mensual estimado de A y de B, con el enlace o la exportación de la calculadora.
- [ ] La tabla clasifica todos los servicios en los cuatro bloques.
- [ ] Sabes explicar cuánto ahorra una reserva a 3 años frente al precio bajo demanda.

#### Errores habituales

- **Elegir una región de EE. UU. por defecto.** Los precios y las leyes cambian. Revisa la región antes de añadir servicios.
- **Olvidar la transferencia de salida.** La entrada suele ser gratuita; la salida, no.

#### Ampliación

Repite la arquitectura B en un proveedor europeo (OVHcloud, Hetzner, Scaleway) con sus páginas de precios. ¿Qué ventajas e inconvenientes ves?

---

## Práctica 2.3 · Informe: ¿migrar a la nube?

{{< practica num="2.3" tipo="Autónoma" duracion="1 h" nivel="2" ra="RA2: a, b, c" entorno="Markdown · hoja de cálculo" entrega="ud02/p2.3-informe.md + hoja de cálculo" >}}

#### Enunciado

Con los datos de las prácticas 2.1 y 2.2, escribe un informe de **una o dos páginas** para la dueña de MiTienda, que no es técnica:

1. **Situación actual**: qué hay y cuánto cuesta al mes de verdad (TCO mensual).
2. **Alternativas**: arquitecturas A y B en la nube, con su coste mensual.
3. **Beneficios y riesgos** de cada opción, en una tabla. Incluye al menos: disponibilidad, picos de demanda, dependencia del proveedor, protección de datos (RGPD) y personal necesario.
4. **Recomendación** razonada. No tiene por qué ser «ir a la nube».

> [!TIP]
> Escribe para la dueña, no para la profesora: evita siglas sin explicar y termina con una frase que pueda decidir.

---

## Tarea del proyecto · Dónde vive MiTienda

{{< practica etiqueta="Proyecto" num="UD02" tipo="Proyecto" duracion="0,5 h" nivel="1" ra="RA2: c, d" entorno="Markdown · Mermaid" entrega="docs/ubicacion.md" >}}

Crea en el repositorio de entregas `docs/ubicacion.md` con:

- La **decisión de ubicación** de MiTienda (propia, nube o una combinación) y tres argumentos.
- Un **diagrama de arquitectura** en Mermaid con los cuatro servicios de la aplicación, dónde se ejecuta cada uno y cómo se conectan.
- Una línea que distinga qué parte del diagrama es **infraestructura** (la pone otro) y qué parte es **arquitectura** (la decides tú).

Mueve la tarea a **Done** en el tablero del proyecto.
