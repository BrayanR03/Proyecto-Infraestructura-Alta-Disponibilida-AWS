## ☁️🧱 Arquitectura Web Altamente Disponible y Auto Escalable en AWS

Este repositorio documenta la evolución de una arquitectura web desplegada en AWS, comenzando con una implementación de **Alta Disponibilidad (High Availability)** mediante **Application Load Balancer (ALB)** y evolucionando posteriormente hacia una solución con **Escalabilidad Automática (Auto Scaling)** utilizando **Amazon EC2 Auto Scaling**.

A lo largo del proyecto se aplican principios fundamentales de arquitectura cloud como:

- Alta disponibilidad (High Availability)
- Escalabilidad automática (Elasticity)
- Segmentación de red
- Balanceo de carga
- Tolerancia a fallos
- Automatización del aprovisionamiento de infraestructura

El objetivo es mostrar cómo una arquitectura tradicional puede evolucionar progresivamente hacia una solución más resiliente y preparada para soportar variaciones de carga sin intervención manual.

---

### 🚀 Evolución del Proyecto

Este repositorio se divide en dos versiones que representan distintas etapas de madurez de la arquitectura.

#### ✅ Versión 1 — Arquitectura Multi-AZ con Application Load Balancer

La primera versión implementa una arquitectura enfocada en **Alta Disponibilidad**, donde múltiples instancias EC2 distribuidas en diferentes Availability Zones reciben tráfico mediante un Application Load Balancer ([Acceder](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/01-High-Availability-Architecture.md)).

#### Objetivos

- Implementar una VPC segmentada
- Desplegar servidores públicos y privados
- Configurar acceso administrativo mediante Bastion Host
- Implementar Application Load Balancer
- Distribuir tráfico entre múltiples instancias EC2
- Garantizar tolerancia a fallos a nivel de instancia

**Servicios utilizados**

- Amazon VPC
- Amazon EC2
- Internet Gateway
- NAT Gateway
- Route Tables
- Security Groups
- Application Load Balancer
- Target Groups

![alt text](assets/architecture-v1.png)

---

#### 🚀 Versión 2 — Alta Disponibilidad + Escalabilidad Automática

La segunda versión toma como base la infraestructura anterior e incorpora **Amazon EC2 Auto Scaling**, permitiendo que la cantidad de servidores web aumente o disminuya automáticamente según la demanda de la aplicación.

En esta actualización, las instancias EC2 dejan de administrarse manualmente y pasan a ser gestionadas mediante un **Launch Template** y un **Auto Scaling Group**, manteniendo la integración con el Application Load Balancer implementado previamente ([Acceder](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/02-Architecture-Update-EC2-Auto-Scaling.md)).


#### Nuevas capacidades incorporadas

- Launch Templates
- Auto Scaling Groups
- Target Tracking Scaling Policies
- Escalado automático (Scale-Out)
- Reducción automática de capacidad (Scale-In)
- Reemplazo automático de instancias no saludables
- Integración entre ASG y Target Group

**Servicios adicionales**

- Amazon EC2 Auto Scaling
- Amazon CloudWatch


![alt text](assets/architecture-v2.png)

---

### 📅 Historial de Versiones

| Versión | Fecha | Descripción |
|----------|--------|-------------|
| **Versión 1.0** | 20 de Marzo 2026 | Implementación de una arquitectura Multi-AZ con Application Load Balancer para alta disponibilidad. |
| **Versión 2.0** | 22 de Julio 2026 | Evolución de la arquitectura mediante Amazon EC2 Auto Scaling, incorporando Launch Templates, Auto Scaling Groups y políticas de escalamiento automático. |

---

### 🧩 Arquitectura General

La arquitectura final del proyecto se compone de los siguientes elementos:

1. **Amazon VPC**
   - Red virtual aislada.
   - Segmentación lógica de la infraestructura.

2. **Subredes Públicas**
   - Application Load Balancer.
   - Bastion Host.
   - Internet Gateway.

3. **Subredes Privadas (Multi-AZ)**
   - Instancias EC2 administradas mediante Auto Scaling.
   - Servidores web Apache.

4. **Application Load Balancer**
   - Recibe tráfico HTTP.
   - Distribuye solicitudes entre las instancias EC2.
   - Ejecuta Health Checks.

5. **Launch Template**
   - Define la configuración base de cada instancia EC2.
   - Automatiza la instalación del servidor web mediante User Data.

6. **Auto Scaling Group**
   - Mantiene la capacidad deseada.
   - Distribuye instancias entre múltiples Availability Zones.
   - Reemplaza instancias no saludables.
   - Integra automáticamente nuevas instancias al Target Group.

7. **Scaling Policies**
   - Incrementan o reducen la capacidad del grupo según métricas de CloudWatch.

8. **CloudWatch**
   - Monitorea métricas como utilización de CPU.
   - Activa las políticas de escalamiento.

---

### 🛠️ Tecnologías Utilizadas

#### Networking

- Amazon VPC
- Internet Gateway
- NAT Gateway
- Route Tables
- Security Groups

#### Compute

- Amazon EC2
- Launch Templates
- Auto Scaling Groups

#### Load Balancing

- Application Load Balancer
- Target Groups

#### Monitoring

- Amazon CloudWatch

---

### 📂 Estructura del Repositorio

```text
.
├── documentation/
│   ├── 01-High-Availability-Architecture.md
│   └── 02-Architecture-Update-EC2-Auto-Scaling.md
│
├── assets/
│   ├── architecture-v1.png
│   └── architecture-v2.png
|   ......
│
|   LICENSE
└── README.md
```

---

### 📚 Documentación

El repositorio mantiene la documentación de ambas etapas del proyecto.

| Versión | Descripción |
|----------|-------------|
| Version 1 | Arquitectura Multi-AZ con Application Load Balancer |
| Version 2 | Evolución de la arquitectura mediante Amazon EC2 Auto Scaling |

---

### 📺 Recursos del Proyecto

- [🎥 Playlist del proyecto (Version 1)](https://youtube.com/playlist?list=PLx9ZJhSt41bMNlEkmo5N7Dgh0hBCkBQgj&si=uOFTAJRO85g2HQNj)
- [💼 Publicación en LinkedIn - Version 1](https://www.linkedin.com/feed/update/urn:li:share:7440865111621271552/)
- [💼 Publicación en LinkedIn - Version 2](https://www.linkedin.com/posts/brayan-rafael-neciosup-bola%C3%B1os-407a59246_evoluci%C3%B3n-de-una-arquitectura-web-altamente-share-7485822348827201536-RWpk/?utm_source=share&utm_medium=member_desktop&rcm=ACoAAD0GLAcBWgj1gDgGQecSyD8Ue9xrnAoNcp8)
- [📄 Documentación paso a paso disponible dentro de `/documentation`](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation)

---

### 👨‍💻 Autor

**Brayan Neciosup**

Data & Cloud Engineering Jr.

- 🌐 [Portafolio](https://bryanneciosup626.wixsite.com/brayandataanalitics)
- 💼 [LinkedIn](https://www.linkedin.com/in/brayan-rafael-neciosup-bola%C3%B1os-407a59246/)
- 📧 Email: brayanneciosup626@gmail.com
- 🎥 [YouTube](https://www.youtube.com/@brayanneciosup9873)
