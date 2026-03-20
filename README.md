# Implementación de Arquitectura Multi-AZ con Load Balancing en AWS ☁️🧱

Este proyecto demuestra el diseño e implementación de una **arquitectura de alta disponibilidad (High Availability)** en AWS para aplicaciones web, aplicando principios fundamentales de segmentación de red, balanceo de carga y tolerancia a fallos.

El objetivo principal es construir una infraestructura capaz de:

- Distribuir tráfico de manera inteligente
- Evitar puntos únicos de fallo (Single Point of Failure)
- Aislar recursos críticos en subredes privadas
- Permitir acceso administrativo seguro
- Sentar las bases para una arquitectura escalable y automatizada

Esta implementación representa la **Fase 1** de una arquitectura cloud moderna, donde se establece una base sólida de alta disponibilidad antes de evolucionar hacia escalabilidad automática y despliegues automatizados.

---

## 🧩 Arquitectura General

La arquitectura sigue un enfoque de **alta disponibilidad multi-AZ**, donde los componentes críticos se distribuyen en múltiples zonas de disponibilidad para garantizar continuidad operativa ante fallos.

Se implementa separación entre subredes públicas y privadas, asegurando que los servidores de aplicación no estén expuestos directamente a internet.

**Flujo general de la arquitectura:**

1. **Amazon VPC**
   - Red virtual aislada
   - Segmentación lógica de la infraestructura

2. **Subredes Públicas**
   - Contienen:
     - Public Host (servidor público)
     - Application Load Balancer
   - Asimismo, se asocian a un Internet Gateway

3. **Subredes Privadas (Multi-AZ)**
   - Contienen:
     - Instancias EC2 que alojan el servidor web (Apache)
   - No tienen acceso directo desde internet

4. **Application Load Balancer (ALB)**
   - Recibe tráfico HTTP/HTTPS desde internet
   - Distribuye solicitudes entre múltiples instancias privadas
   - Realiza health checks automáticos

5. **Public Host**
   - Punto de acceso administrativo vía SSH
   - Permite salto ssh seguro hacia instancias privadas
   - Evita exposición directa de servidores internos

6. **NAT Gateway**
   - Permite que las instancias privadas descarguen paquetes o actualizaciones
   - Mantiene el aislamiento de la capa interna

---

## 🛠️ Tecnologías Utilizadas

- Amazon VPC
    
    * Subredes
    * Internet Gateway
    * NAT Gateway
    * Route tables

- Amazon EC2:

    * Elastic Load Balancer (Application Load Balancer)
    * Security Groups

---

## 📂 Estructura del Repositorio

``` css
├── documentation/        # Documentación detallada del proyecto
├── assets/               # Pruebas de conexión entre los servidores
├── architecture/         # Diagrama de arquitectura
└── README.md             # Descripción general del proyecto
```
---

## 📺 Recursos del Proyecto

* 🎥 YouTube (paso a paso del proyecto):
[Link Playlist](https://youtube.com/playlist?list=PLx9ZJhSt41bMNlEkmo5N7Dgh0hBCkBQgj&si=uOFTAJRO85g2HQNj)
[Link Post Linkedin](https://www.linkedin.com/feed/update/urn:li:share:7440865111621271552/)

* 📄 Documentación completa del proceso:
Disponible en este repositorio dentro de la carpeta `/documentation`

Este proyecto está pensado como material educativo y de portafolio, enfocado en aprendizaje práctico y resolución de problemas reales en Data Engineering.

---

## 👤 Autor

Brayan Neciosup |
Data & Cloud Engineering Jr. 📊

- 🌐 [Portafolio Web](https://bryanneciosup626.wixsite.com/brayandataanalitics)
- 💼 [LinkedIn](https://www.linkedin.com/in/brayan-rafael-neciosup-bola%C3%B1os-407a59246/)
- 📬 Contacto: brayanneciosup626@gmail.com
- 🎦 [Youtube](https://www.youtube.com/@brayanneciosup9873)