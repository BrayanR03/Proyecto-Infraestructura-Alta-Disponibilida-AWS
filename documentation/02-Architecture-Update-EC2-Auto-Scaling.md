# 🚀 Versión 2.0 — Evolución hacia una Arquitectura Auto Escalable

## 📝 Introducción

En la **Versión 1** de este proyecto se implementó una arquitectura web altamente disponible utilizando **Amazon VPC**, **Application Load Balancer (ALB)** y múltiples instancias **Amazon EC2** distribuidas en diferentes *Availability Zones*. Esta primera etapa permitió construir una infraestructura capaz de tolerar fallos y mantener la disponibilidad de la aplicación mediante el balanceo de carga.

Sin embargo, aunque la arquitectura era altamente disponible, la capacidad de procesamiento seguía siendo **estática**, debido que la cantidad de instancias EC2 debía administrarse manualmente. Esto implicaba que, ante un incremento significativo del tráfico, era necesario crear nuevas instancias e integrarlas al balanceador de carga de forma manual.

Con el objetivo de evolucionar esta solución hacia una arquitectura más flexible y preparada para escenarios reales, esta segunda versión incorpora **Amazon EC2 Auto Scaling**, permitiendo que la infraestructura ajuste automáticamente su capacidad en función de la demanda de la aplicación.

Durante esta actualización se reutiliza la infraestructura implementada en la **Versión 1** (VPC, subredes, Application Load Balancer y Target Group), incorporando nuevos componentes como **Launch Templates**, **Auto Scaling Groups** y **Scaling Policies**, los cuales automatizan tanto el aprovisionamiento como la administración del ciclo de vida de las instancias EC2.

> **Nota:** Los componentes de red y balanceo de carga utilizados en esta versión fueron implementados previamente en la **Versión 1** de este proyecto. Por ello, esta documentación se centra únicamente en la incorporación y configuración de **Amazon EC2 Auto Scaling** como evolución de la arquitectura existente. [Version-1.md](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/01-High-Availability-Architecture.md)

---

## 🔄 Cambios respecto a la Versión 1

La **Versión 2.0** no parte desde cero. Por el contrario, aprovecha la infraestructura construida durante la **Versión 1** y la evoluciona hacia una arquitectura capaz de **escalar automáticamente** según la demanda de la aplicación.

El objetivo principal de esta actualización no es rediseñar toda la solución, sino reemplazar la administración manual de las instancias EC2 por un modelo completamente automatizado utilizando **Amazon EC2 Auto Scaling**.

A continuación, se muestran los principales cambios incorporados durante esta evolución.

---

### ♻️ Componentes reutilizados

La siguiente infraestructura se mantiene sin modificaciones y continúa formando parte de la arquitectura:

* 🌐 Amazon VPC
* 🛣️ Subredes públicas y privadas
* 🌍 Internet Gateway
* ⚖️ Application Load Balancer (ALB)
* 🎯 Target Group
* 🛡️ Security Groups asociados a la infraestructura de red

> 💡 Estos componentes continúan proporcionando la base de conectividad, enrutamiento y balanceo de carga sobre la cual se implementará el escalamiento automático.

---

### 🔄 Componentes actualizados

Algunos servicios fueron mejorados para aumentar la disponibilidad y preparar la infraestructura para escenarios más cercanos a un entorno productivo.

#### 🌐 Alta disponibilidad del tráfico saliente

Se incorpora:

* 🌍 Un **segundo NAT Gateway**.
* 🛣️ Una **segunda Route Table Privada**.

Gracias a esta modificación, cada **Availability Zone** dispone de su propio NAT Gateway, eliminando un posible punto único de falla y permitiendo que las instancias privadas mantengan conectividad hacia Internet incluso si una zona presenta inconvenientes.

---

### 🚀 Componentes sustituidos

Uno de los cambios más importantes de esta versión corresponde a la forma en que se administran las instancias EC2.

#### 🖥️ Instancias EC2

En la **Versión 1**, las instancias eran creadas manualmente.

En esta nueva versión, dichas instancias son eliminadas y reemplazadas por instancias administradas automáticamente mediante **Amazon EC2 Auto Scaling**.

Gracias a este cambio, AWS podrá:

* 🚀 Aprovisionar nuevas instancias cuando aumente la demanda.
* ❤️ Reemplazar automáticamente instancias con fallos.
* 📉 Reducir la capacidad cuando la carga disminuya.
* ⚙️ Mantener siempre la capacidad deseada definida para el grupo.

---

#### 🎯 Administración del Target Group

El **Target Group** también cambia su forma de funcionamiento.

En la **Versión 1**, las instancias EC2 debían registrarse manualmente dentro del Target Group.

Ahora, esta tarea será realizada automáticamente por el **Auto Scaling Group**, quien se encargará de:

* ➕ Registrar nuevas instancias.
* ➖ Eliminar instancias que ya no formen parte del grupo.
* 🔄 Mantener actualizado el Target Group sin intervención manual.

Como resultado, cualquier nueva instancia creada por el Auto Scaling Group comenzará a recibir tráfico automáticamente desde el **Application Load Balancer**.

---

### 🗑️ Componentes eliminados

#### 🖥️ Bastion Host

El **Bastion Host** deja de formar parte de la arquitectura. Debido que, no nos centraremos en la administración individual de cada instancia privada. Sino, en la alta disponibilidad y escalabilidad del proyecto.


---

### 📌 Resumen de la Evolución

En términos generales, la infraestructura base implementada durante la **Versión 1** permanece prácticamente intacta.

La principal diferencia es que la administración manual de las instancias EC2 ha sido reemplazada por un modelo completamente automatizado basado en los siguientes servicios:

* 🚀 Launch Templates.
* 📈 Auto Scaling Groups.
* ⚙️ Scaling Policies.

Gracias a esta evolución, la arquitectura ya no depende de la intervención manual para responder a cambios en la demanda, acercándose mucho más a los patrones de diseño utilizados en entornos productivos sobre AWS.

---

# 🔄 Implementación End-to-End de la versión 2 Proyecto

## 🚀 Paso 1. Preparación de la infraestructura para la actualización

Antes de incorporar **Amazon EC2 Auto Scaling**, es necesario realizar algunos ajustes sobre la infraestructura implementada en la **Versión 1**. El objetivo de esta etapa es reutilizar los componentes de red y balanceo de carga existentes, sustituyendo únicamente la administración manual de las instancias EC2 por un modelo completamente automatizado.

---

### ⏸️ Preservar las instancias de la Versión 1

En lugar de eliminar las instancias utilizadas en la implementación anterior, se recomienda **detenerlas (Stop)** para conservar la arquitectura original como respaldo y facilitar futuras pruebas o restauraciones.

Accedemos al servicio:

```yml
Amazon EC2
    → Instances
```

y detenemos las siguientes instancias:

* 🖥️ `server-public-brayan` *(Bastion Host)*
* 🖥️ `server-private-1-brayan`
* 🖥️ `server-private-2-brayan`

> 💡 **Nota:** En este proyecto las instancias únicamente se detienen y no se eliminan, permitiendo conservar la implementación de la **Versión 1** en caso de ser necesario reutilizarla posteriormente.

---

### 🎯 Desasociar las instancias del Target Group

Durante la **Versión 1**, las instancias privadas fueron registradas manualmente dentro del **Target Group** del **Application Load Balancer**.

En esta actualización, dicho registro dejará de realizarse manualmente, ya que será responsabilidad del **Auto Scaling Group** registrar y eliminar automáticamente las instancias conforme sean creadas o terminadas.

Para ello, accedemos a:

```yml
Amazon EC2
    → Load Balancing
        → Target Groups
```

Seleccionamos el **Target Group** creado durante la **Versión 1** y, dentro de la pestaña **Targets**, encontraremos registradas las siguientes instancias:

* 🖥️ `server-private-1-brayan`
* 🖥️ `server-private-2-brayan`

Seleccionamos ambas instancias y elegimos la opción **`Deregister`**.

Como resultado, el **Target Group** permanecerá disponible, pero sin instancias registradas manualmente. Posteriormente, una vez creado el **Auto Scaling Group**, las nuevas instancias EC2 serán registradas y eliminadas automáticamente, manteniendo siempre actualizado el balanceador de carga sin intervención manual.

---
## 🌐 Paso 2. Actualización de la infraestructura de red para Alta Disponibilidad

La infraestructura de red utilizada en esta versión fue implementada durante la **Versión 1** del proyecto, donde se construyó la base de la arquitectura mediante la creación de una **Amazon VPC**, sus subredes públicas y privadas, tablas de enrutamiento, Internet Gateway y un NAT Gateway.

📖 **Consulta la documentación de la Versión 1 para la implementación completa de estos componentes:**

> 🔗 **Versión 1 – Implementación de la infraestructura de red** *[Acceder](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/01-High-Availability-Architecture.md)*

### Componentes reutilizados de la Versión 1

* Amazon VPC
* 2 Availability Zones
* 2 Public Subnets
* 2 Private Subnets
* Internet Gateway
* NAT Gateway (`nat-sn-privates`)
* Public Route Table
* Private Route Table (`rt-privates`)

### Actualización realizada en la Versión 2

Aunque la arquitectura anterior ya permitía que las instancias privadas accedieran a Internet mediante un **NAT Gateway**, dicho componente representaba un **Single Point of Failure (SPOF)** para el tráfico saliente de la segunda Availability Zone.

Con el objetivo de mantener la alta disponibilidad también en la salida hacia Internet, en esta actualización se incorporan los siguientes componentes:

* **NAT Gateway 2** (`nat-sn-private-2`)
* **Private Route Table 2** (`rt-private-2`)

Posteriormente, la **Private Subnet 2**, creada en la Versión 1, se asocia a esta nueva tabla de enrutamiento, configurando una ruta por defecto (`0.0.0.0/0`) hacia el segundo NAT Gateway.

De esta forma, cada Availability Zone dispone de su propio NAT Gateway, evitando dependencias entre zonas y permitiendo que las instancias privadas mantengan conectividad saliente incluso ante la indisponibilidad de uno de estos componentes.

> **Resultado:** La infraestructura de red evoluciona hacia una arquitectura con alta disponibilidad tanto para el tráfico de entrada (Application Load Balancer) como para el tráfico de salida desde las subredes privadas mediante NAT Gateways distribuidos por Availability Zone.

---

## 🚀 Paso 3. Creación del Launch Template

Con la infraestructura base ya disponible gracias a la **Versión 1**, el siguiente paso consiste en crear un **Launch Template**, componente fundamental que permitirá a **Amazon EC2 Auto Scaling** aprovisionar automáticamente nuevas instancias EC2 cuando la demanda de la aplicación lo requiera.

A diferencia de la implementación anterior, donde cada instancia debía crearse manualmente, en esta versión todas las instancias nacerán a partir de una única plantilla de configuración. Esto garantiza que cada nueva instancia sea desplegada con la misma configuración, software y políticas de seguridad, evitando diferencias entre ellas y reduciendo errores de configuración.

---

### 📖 ¿Qué es un Launch Template?

Un **Launch Template** es una plantilla reutilizable que almacena toda la configuración necesaria para lanzar una instancia **Amazon EC2**.

En lugar de configurar manualmente cada nueva instancia, **Amazon EC2 Auto Scaling** utilizará esta plantilla como referencia siempre que necesite crear, reemplazar o aumentar la capacidad de la infraestructura.

Entre los principales parámetros que puede definir un Launch Template se encuentran:

* 🖥️ Amazon Machine Image (AMI)
* ⚙️ Tipo de instancia
* 🔑 Par de claves (*Key Pair*)
* 🛡️ Security Groups
* 💾 Almacenamiento (EBS)
* 📜 User Data
* ⚙️ Configuraciones avanzadas de lanzamiento

> 💡 En este proyecto, el **Launch Template** será utilizado por el **Auto Scaling Group**, quien lo empleará como plantilla base cada vez que necesite aprovisionar automáticamente una nueva instancia EC2.

---

### ⚙️ Configuración del Launch Template

Accedemos al servicio:

```yml
Amazon EC2
    → Launch Templates
        → Create Launch Template
```

Configuraremos la plantilla con los siguientes valores:

| Parámetro                 | Valor                           |
| ------------------------- | ------------------------------- |
| **Nombre**                | `LT-ASG-HA-v2`                  |
| **Descripción**           | Launch Template para ASG        |
| **Auto Scaling Guidance** | Habilitado                      |
| **AMI**                   | Amazon Linux                    |
| **Instance Type**         | `t2.micro`                      |
| **Key Pair**              | `lt-key-pair-instances-asg.pem` |

> 💡 **¿Por qué no configuramos una Availability Zone o una Subnet?**
>
> A diferencia de una instancia EC2 creada manualmente, un **Launch Template** únicamente define la configuración de la instancia.
>
> La decisión sobre **en qué Availability Zone** o **en qué Subnet** será desplegada quedará bajo la responsabilidad del **Auto Scaling Group**, permitiendo distribuir automáticamente las instancias entre múltiples zonas de disponibilidad y aumentando la tolerancia a fallos de la arquitectura.

---

### 🛡️ Configuración del Security Group

Para facilitar las pruebas de la arquitectura crearemos un nuevo **Security Group**, el cual deberá pertenecer a la **VPC implementada en la Versión 1**.

> 📖 **Consultar la creación de la VPC en la Versión 1:** *[Acceder](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/01-High-Availability-Architecture.md)*

* Nombre: `LT-SecurityGroup-ASG-HA-v2`
* Description: `Security Group Launch Template`

* Reglas de Entrada:

| Protocolo | Puerto | Origen    | Descripción                            |
| --------- | ------ | --------- | -------------------------------------- |
| HTTP      | 80     | 0.0.0.0/0 | Acceso al servidor web desde Internet. |

> 💡 Estas reglas permitirán administrar las instancias mediante SSH y comprobar posteriormente cómo el **Application Load Balancer** distribuye las solicitudes HTTP entre las instancias creadas automáticamente por el **Auto Scaling Group**.

---

### 💾 Configuración del Almacenamiento

Para esta actualización mantendremos la configuración de almacenamiento predeterminada proporcionada por AWS.

| Tipo | Capacidad |
| ---- | --------- |
| GP3  | 8 GB      |

Al tratarse de una demostración enfocada en **Amazon EC2 Auto Scaling**, esta capacidad resulta suficiente para desplegar el sistema operativo y el servidor web que utilizaremos durante las pruebas.

---

### 🤖 Automatización mediante User Data

Uno de los componentes más importantes del **Launch Template** es el **User Data**, un script que se ejecuta automáticamente durante el primer arranque de cada instancia EC2.

Gracias a este mecanismo, cada nueva instancia podrá configurarse completamente sin necesidad de intervención manual. Para esta nueva versión del proyecto, el script realiza automáticamente las siguientes acciones:

* 📦 Actualiza los paquetes del sistema operativo.
* 🌐 Instala el servidor web Apache.
* ▶️ Habilita e inicia automáticamente el servicio HTTP.
* 🆔 Obtiene el **Instance ID** utilizando **IMDSv2**.
* 📄 Genera dinámicamente una página HTML identificando la instancia que está atendiendo la solicitud.

Como resultado, cualquier instancia creada por el **Auto Scaling Group** quedará lista para comenzar a recibir tráfico desde el **Application Load Balancer** pocos minutos después de su creación.

---

#### 💡 ¿Por qué todas las instancias ejecutan el mismo User Data?

En un **Auto Scaling Group**, todas las instancias representan réplicas de una misma aplicación.

Esto significa que cada instancia debe compartir exactamente:

* ⚙️ La misma configuración.
* 📦 Las mismas dependencias.
* 🌐 Los mismos servicios.
* 🚀 La misma aplicación.

De esta manera, cualquiera de ellas podrá atender solicitudes enviadas por el **Application Load Balancer** de forma completamente transparente.

> 🏗️ **Buenas prácticas**
>
> En entornos productivos es habitual utilizar una **AMI personalizada**, la cual ya incluye el sistema operativo, dependencias y el código de la aplicación.
>
> Esto reduce considerablemente el tiempo necesario para aprovisionar nuevas instancias y disminuye la cantidad de tareas ejecutadas durante el proceso de arranque (*bootstrapping*).
>
> Accedemos al User data en **Advanced details** y copiamos el siguiente script: [Acceder-User-Data](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/assets/user-data.sh)
---

### ✅ Resultado

Finalmente, seleccionamos **`Create Launch Template`** para completar la creación de la plantilla.

🚀 A partir de este momento, el **Launch Template** quedará disponible para ser utilizado por el **Auto Scaling Group**, quien lo empleará como base para aprovisionar automáticamente nuevas instancias EC2 cada vez que la demanda de la aplicación lo requiera.

---

## 🚀 Paso 4. Creación del Auto Scaling Group (ASG)

Con el **Launch Template** ya configurado, el siguiente paso consiste en crear un **Amazon EC2 Auto Scaling Group (ASG)**, servicio encargado de aprovisionar, distribuir y administrar automáticamente las instancias EC2 que forman parte de nuestra aplicación.

Mientras que el **Launch Template** define **cómo debe ser una instancia EC2**, el **Auto Scaling Group** será el responsable de decidir:

* 🚀 Cuándo crear nuevas instancias.
* 🌐 Dónde desplegarlas.
* 📈 Cuántas instancias mantener en ejecución.
* ❤️ Cuándo reemplazar automáticamente aquellas que presenten fallos.

En otras palabras, el Auto Scaling Group actuará como el "administrador" de nuestras instancias EC2, garantizando que la infraestructura mantenga siempre la capacidad deseada y responda automáticamente ante cambios en la demanda de la aplicación.

```yml
Launch Template
        ↓
Auto Scaling Group
        ↓
Amazon EC2
```

Accedemos al servicio:

```yml
Amazon EC2
    → Auto Scaling Groups
        → Create Auto Scaling Group
```

---

### ⚙️ Configuración General

En esta primera sección indicaremos qué **Launch Template** utilizará el Auto Scaling Group para crear automáticamente las nuevas instancias EC2.

| Parámetro           | Valor         |
| ------------------- | ------------- |
| **Auto Scaling group name**          | `ASG-HA-v2`    |
| **Launch Template** | `LT-ASG-HA-v2` |
| **Versión**         | 1        |

> 💡 Cada vez que el Auto Scaling Group necesite crear una nueva instancia, utilizará este Launch Template como referencia para replicar exactamente la misma configuración. Damos click en **Next**

---

### 🌐 Configuración de Red (Network)

El Auto Scaling Group utilizará la infraestructura creada previamente en la **Versión 1** para decidir dónde desplegar automáticamente las nuevas instancias EC2.

📖 **Consultar la creación de la infraestructura de red en la Versión 1:** *[Acceder](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/01-High-Availability-Architecture.md)*

* **VPC**: Seleccionamos la VPC utilizada durante la implementación de la arquitectura (`vpc-brayan-projects`).

* **Availability Zones y Subnets**: Seleccionamos las subredes donde el Auto Scaling Group podrá lanzar nuevas instancias.

    * La selección de subredes dependerá del objetivo de la solución. En este caso, las instancias de la aplicación se desplegarán dentro de las **Subredes Privadas** (`Private-1-SN` y `Private-2-SN`), permitiendo que únicamente el **Application Load Balancer** tenga acceso directo desde Internet. Asimismo, `el bastion host quedará inhabilitado para esta actualización del proyecto.`

* Es importante destacar que el **Launch Template** no define la ubicación de las instancias. Esta responsabilidad corresponde exclusivamente al **Auto Scaling Group**, quien decidirá en qué **Availability Zone** y **Subnet** desplegar cada nueva instancia para mantener la disponibilidad de la aplicación.

* ⚖️ **Availability Zone distribution (Distribución entre Zonas de Disponibilidad)**: `Balanced Best Effort`
> - *Esta estrategia distribuye las instancias de forma equilibrada entre todas las **Availability Zones** configuradas. 
> - Y, si alguna zona presenta limitaciones temporales de capacidad, AWS permitirá crear una mayor cantidad de instancias en las zonas restantes para mantener la capacidad deseada del grupo y garantizar la disponibilidad de la aplicación.

> - Otras estrategias disponibles de *Availability Zone distribution* (No aplicadas a este proyecto):
>>> * **Balanced Best Effort** : Mantiene el equilibrio entre zonas, permitiendo desviaciones cuando una zona no dispone de capacidad suficiente.
>>> * **Balanced Only**: Mantiene una distribución estrictamente equilibrada entre las zonas seleccionadas.
>>> * **Reservations Then Balanced**: Prioriza el uso de Capacity Reservations antes de equilibrar el resto de las instancias. 

---

* **🏗️ Capacity Reservation Preference**: `Default`
> * Esta configuración determina si el Auto Scaling Group debe utilizar **EC2 Capacity Reservations** al lanzar nuevas instancias.
> * Una **Capacity Reservation** permite reservar capacidad de cómputo dentro de AWS para garantizar que determinadas instancias puedan iniciarse incluso cuando exista una alta demanda en una región.
> * En este proyecto no se utilizan Capacity Reservations, por lo que la configuración predeterminada resulta suficiente. 
> * Damos click en **Next**

---

### 🔗 Integración con otros servicios (Integrate with other services)

Uno de los principales beneficios del Auto Scaling Group es su capacidad para integrarse automáticamente con otros servicios de AWS.

* #### ⚖️ Application Load Balancer: Seleccionaremos `Attach to an existing load balancer` y `Choose from your load balancer target groups`

>>> * Posteriormente elegimos en `Existing load balancer target groups`, el **Target Group** creado durante la **Versión 1** del proyecto (`grupo-destino-servers-privados`).

>>> * 📖 **Consultar la implementación del Application Load Balancer:** *[Acceder](https://github.com/BrayanR03/Proyecto-Infraestructura-Alta-Disponibilida-AWS/tree/main/documentation/01-High-Availability-Architecture.md)*

>>> * Gracias a esta integración, cualquier instancia creada por el Auto Scaling Group será registrada automáticamente dentro del **Target Group**, permitiendo que el **Application Load Balancer** comience a distribuir tráfico hacia ella sin necesidad de intervención manual.

---

* #### 🌐 VPC Lattice: Para este proyecto seleccionaremos `No VPC Lattice Service`

>>> * Amazon **VPC Lattice** es un servicio orientado a arquitecturas de microservicios, permitiendo la comunicación segura entre aplicaciones distribuidas en múltiples VPC y cuentas de AWS. 
>>> * Debido a que este proyecto implementa una arquitectura web tradicional, esta funcionalidad no será utilizada.

---

* #### 🛡️ Application Recovery Controller (ARC): La opción `Zonal Shift` permanecerá deshabilitada.

>>> * Esta característica permite redirigir temporalmente el tráfico desde una **Availability Zone** con problemas hacia otra zona saludable, siendo especialmente útil en aplicaciones empresariales con altos requisitos de disponibilidad.

---

* #### ❤️ Health Checks: Para este proyecto habilitaremos `Turn on Elastic Load Balancing health checks`

>>> * Esta configuración permite que el Auto Scaling Group no solo supervise el estado de las instancias EC2, sino también el estado de la aplicación mediante los **Health Checks** realizados por el **Application Load Balancer**.

>>> * Cuando una instancia deja de responder correctamente, AWS ejecutará automáticamente el siguiente proceso:
`Health Check falla` ➡️ `Auto Scaling Group detecta el problema` ➡️ `Finaliza la instancia` ➡️ `Crea una nueva instancia` ➡️ `La registra automáticamente en el Target Group`

>>> * El parámetro **Health Check Grace Period** se mantiene en **300 segundos**, permitiendo que las nuevas instancias completen correctamente su proceso de inicialización antes de comenzar a ser evaluadas. Damos click en **Next**

---

### 📈 Configuración del Escalamiento (Configure group size and scaling )

* **Group Size**: 

   * Desired Capacity: **2**
   * Minimum Capacity: **1**
   * Maximum Capacity: **3**

>>> Inicialmente, el Auto Scaling Group intentará mantener **dos instancias EC2** en ejecución.


* En **Choose whether to use a target tracking policy** elegiremos: `Target Tracking Scaling Policy`, para automatizar el escalamiento configurando una política:

   * Scaling Policy Name: `SP-ASG-CPU`
   * Metric Type: `Average CPU Utilization`
   * Target Value: `50`
   * Instance Warmup: `300 segundos`

>>>> * Esta política supervisa continuamente la utilización promedio de CPU del grupo.
>>>> * Cuando la utilización supere el **50%**, el Auto Scaling Group incrementará automáticamente la capacidad del grupo creando nuevas instancias.
>>>> * Posteriormente, cuando la utilización disminuya de forma sostenida, reducirá nuevamente la cantidad de instancias, respetando siempre los límites mínimo y máximo definidos.
>>>> * El parámetro **Instance Warmup** evita que una instancia recién creada participe inmediatamente en el cálculo de las métricas, permitiendo que finalice correctamente su proceso de inicialización antes de ser considerada dentro del escalamiento automático.

---

* 🔄 Instance Maintenance Policy: Para mantener la disponibilidad durante el reemplazo de instancias seleccionaremos `Launch Before Terminating`

>>>> * Con esta estrategia, el Auto Scaling Group crea primero una nueva instancia y únicamente elimina la anterior cuando la nueva ya se encuentra completamente saludable.

>>>> * Asimismo, se mantiene la configuración predeterminada del porcentaje mínimo y máximo de instancias saludables, permitiendo que AWS incremente temporalmente la capacidad del grupo durante eventos de reemplazo.

---

* ⚙️ Configuraciones Adicionales (Additional settings): Se habilitan las siguientes opciones:

     * ✅ **Enable group metrics collection within CloudWatch**
     * ✅ **Enable default instance warmup:** 300 segundos
     * Se mantienen los siguientes valores predeterminados:
       * Instance Scale-In Protection: Deshabilitado.
       * Auto Scaling Group Deletion Protection: None.
       * Placement Group: No configurado.
     * Damos click en **Next**
---

### ⏰ Agregar notificaciones (Add notifications): 
* No configuramos nada y damos click en **Next**
---
### 📝 Agregar etiquetas (Add tags): 
* No configuramos nada y damos click en **Next**
---
### 👁️ Revisión (Review):
* Finalmente, revisamos toda la configuración y seleccionamos **Create Auto Scaling Group**.
* Durante el proceso de aprovisionamiento podremos observar que el estado del grupo cambia de:

```yml
Updating Capacity
        ↓
At Desired Capacity
```

Cuando el Auto Scaling Group alcance el estado **At Desired Capacity**, significará que AWS ha creado correctamente las dos instancias EC2 definidas como capacidad inicial.

🚀 A partir de este momento, la arquitectura será capaz de crear, reemplazar y administrar automáticamente las instancias EC2 según la demanda de la aplicación, dejando atrás la administración manual realizada en la **Versión 1** y dando un paso más hacia una infraestructura verdaderamente auto escalable.

---

### 🧪 Paso 5. Simulación de carga de trabajo

Para validar el funcionamiento del **Auto Scaling Group**, se simula una carga elevada sobre una de las instancias EC2 mediante la herramienta `stress`.

Esta prueba incrementa artificialmente la utilización del CPU, permitiendo que la política de auto escalamiento detecte el aumento de la carga y aprovisione automáticamente nuevas instancias cuando se alcance el umbral configurado.

```bash
sudo dnf install -y stress
stress --cpu 2 --timeout 600
```