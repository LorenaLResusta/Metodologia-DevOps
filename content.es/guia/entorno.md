---
title: "Entorno de trabajo"
weight: 4
bookToc: true
---

# Entorno de trabajo

Todo el módulo se hace con **software libre** y **cuentas gratuitas**. Necesitas un equipo con 16 GB de RAM (8 GB bastan si apagas una máquina cuando no la usas) y unos 60 GB libres.

## 1. Las máquinas del laboratorio

```mermaid
flowchart LR
    subgraph Anfitrión [Tu equipo · VirtualBox 7]
        C[ctl<br/>192.168.56.10<br/>Git · OpenTofu · Ansible<br/>runner · PostgreSQL · Prometheus]
        R[rev<br/>192.168.56.11<br/>Docker Engine<br/>entorno de revisión]
        P[prod<br/>192.168.56.12<br/>Docker Engine<br/>entorno de producción]
    end
    C -- SSH --> R
    C -- SSH --> P
    C -- HTTPS --> G[(GitHub)]
```

| Máquina | Función | CPU / RAM / disco | Software |
|---|---|---|---|
| `ctl` | **Máquina de control**: desde aquí se escribe el código, se crean los entornos y se automatiza | 2 / 3 GB / 25 GB | Docker Engine, Git, GitHub CLI, OpenTofu, Ansible, pre-commit, Trivy, runner de GitHub Actions, PostgreSQL (estado de OpenTofu), Prometheus y Grafana |
| `rev` | Servidor del **entorno de revisión** (pruebas antes de producción) | 2 / 2 GB / 15 GB | Docker Engine |
| `prod` | Servidor del **entorno de producción** | 2 / 2 GB / 15 GB | Docker Engine |

Las tres llevan **Debian 13 (trixie)** sin entorno gráfico, con dos adaptadores de red: **NAT** (salida a Internet) y **solo anfitrión** `vboxnet0` (192.168.56.0/24) para hablar entre ellas y con tu equipo.

> [!TIP]
> Instala `ctl` completa, haz una instantánea y **clónala** para crear `rev` y `prod` (reinicia la MAC y cambia nombre e IP). Haz una instantánea **«limpia»** de cada máquina antes de cada unidad.

## 2. Preparación común (las tres máquinas)

```bash
# Como root
apt update && apt full-upgrade -y
apt install -y sudo curl ca-certificates gnupg git vim htop
adduser devops && usermod -aG sudo devops
hostnamectl set-hostname ctl     # rev / prod en las otras
```

Configura la IP fija de la red interna en `/etc/network/interfaces.d/interna` (cambia `.10` por `.11` o `.12`):

```text
auto enp0s8
iface enp0s8 inet static
    address 192.168.56.10/24
```

Y añade los nombres a `/etc/hosts` en las tres:

```text
192.168.56.10  ctl
192.168.56.11  rev
192.168.56.12  prod
```

## 3. Docker Engine (las tres máquinas)

Desde los repositorios oficiales de Docker:

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker devops
```

> [!NOTE]
> En `ctl`, Docker sirve para las validaciones de la UD04 y para la monitorización de la UD06. En la UD06 escribirás un rol de Ansible que deja Docker instalado y configurado igual en todas las máquinas: instalarlo ahora a mano te sirve para entender qué automatizas.

## 4. Herramientas de la máquina de control (ctl)

```bash
# Acceso sin contraseña a rev y prod
ssh-keygen -t ed25519 -C "devops@ctl"
ssh-copy-id devops@rev && ssh-copy-id devops@prod

# GitHub CLI
sudo apt install -y gh

# OpenTofu (paquete .deb oficial)
curl --proto '=https' --tlsv1.2 -fsSL https://get.opentofu.org/install-opentofu.sh -o install-opentofu.sh
chmod +x install-opentofu.sh && ./install-opentofu.sh --install-method deb && rm install-opentofu.sh

# Ansible y herramientas de validación
sudo apt install -y ansible pipx yamllint shellcheck
pipx install pre-commit && pipx ensurepath
```

Cada unidad indica qué más necesita (Trivy, PostgreSQL, Prometheus…) en su apartado de **Preparación**.

## 5. Cuentas

| Cuenta | Para qué | Coste |
|---|---|---|
| **GitHub** (con el [paquete educativo](https://education.github.com/) si te lo conceden) | Repositorios, organización, tableros, GitHub Actions | Gratis |
| **AWS Academy Learner Lab** (la profesora te invita) | Prácticas de nube pública de la UD03 | Gratis con crédito educativo |

> [!WARNING]
> **Activa la verificación en dos pasos** en GitHub el primer día. Nunca uses una cuenta de nube con tu tarjeta para las prácticas: un recurso olvidado puede costar dinero.

## 6. Comprobación del entorno

Desde `ctl`:

```bash
ssh rev docker run --rm hello-world | head -3
ssh prod docker version --format '{{.Server.Version}}'
tofu version && ansible --version | head -1 && gh --version | head -1
```

Si las cuatro órdenes responden, tu laboratorio está listo.
