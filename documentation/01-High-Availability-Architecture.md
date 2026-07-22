# ☁️🧱 Implementación de Arquitectura Multi-AZ con Load Balancing en AWS

Este proyecto demuestra el diseño e implementación de una **arquitectura de alta disponibilidad (High Availability)** en AWS para aplicaciones web, aplicando principios fundamentales como **segmentación de red, balanceo de carga y tolerancia a fallos**.

En este caso, la arquitectura se construye utilizando servicios ampliamente adoptados como **Amazon VPC**, **Amazon EC2** y **Elastic Load Balancing**, junto con sus componentes internos (subredes, tablas de ruteo, grupos de seguridad, gateways, entre otros), permitiendo diseñar una infraestructura **robusta, distribuida en múltiples Availability Zones y preparada ante fallos**.

El objetivo principal de esta implementación es garantizar que, ante la caída de una instancia o incluso de una zona de disponibilidad, la aplicación continúe operando sin interrupciones perceptibles para el usuario final.

A continuación, detallo paso a paso cómo se desarrolló el proyecto:

---

## 🔄 Implementación End-to-End del Proyecto

En esta sección se detallan los pasos ejecutados a lo largo de todo el ciclo del proyecto, desde la configuración de la red base (VPC) hasta la implementación de los servidores y el Application Load Balancer.

---

### 🪣 Paso A: Configuración de Amazon VPC (Subredes, Internet Gateway, NAT Gateway y Route Tables)

En esta etapa se configura el ecosistema de red, el cual actúa como la capa base que permite la comunicación segura y segmentada entre todos los servicios dentro de AWS.

Aquí se define la estructura de red sobre la cual se desplegarán los servidores públicos, privados y el balanceador de carga.

---

#### 🌐 VPC

1. **Creación de la VPC**
   - Nombre: `vpc-brayan-projects`

2. **Bloque CIDR principal**
   - CIDR: `10.0.0.0/16`

3. Los demás valores se quedan por defecto. 

   Este rango permite subdividir la red en múltiples subredes manteniendo una estructura organizada y escalable.

---

#### 🧩 Subredes

Se crean cuatro subredes distribuidas en dos Availability Zones para garantizar alta disponibilidad.

##### 🔹 Subredes Públicas

- **Subred Pública 1**
  - Nombre: `Public-1-SN`
  - Bloque IPv4 subnet CIDR: `10.0.1.0/24`
  - Zona de disponibilidad: `us-east-1a`

- **Subred Pública 2**
  - Nombre: `Public-2-SN`
  - Bloque IPv4 subnet CIDR: `10.0.100.0/24`
  - Zona de disponibilidad: `us-east-1b`

Estas subredes alojan recursos que requieren acceso directo a Internet, como el Application Load Balancer y el servidor host/público.

---

##### 🔹 Subredes Privadas

- **Subred Privada 1**
  - Nombre: `Private-1-SN`
  - Bloque IPv4 subnet CIDR: `10.0.2.0/24`
  - Zona de disponibilidad: `us-east-1a`

- **Subred Privada 2**
  - Nombre: `Private-2-SN`
  - Bloque IPv4 subnet CIDR: `10.0.200.0/24`
  - Zona de disponibilidad: `us-east-1b`

Estas subredes alojan las instancias EC2 que ejecutan la aplicación web, manteniéndolas aisladas del acceso directo desde Internet.

---


#### 🌍 Internet Gateway (Salida a Internet para Subredes Públicas)

* **Creación del Internet Gateway**
  - Nombre: `igw-sn-publics`
  - Se asocia a la VPC creada previamente (`vpc-brayan-projects`).

El Internet Gateway permite que los recursos ubicados en subredes públicas puedan comunicarse directamente con Internet.  
Es un componente esencial para que el Application Load Balancer y el servidor público puedan recibir y enviar tráfico externo.

---

#### 🔄 NAT Gateway (Salida a Internet para Subredes Privadas)

* **Creación del NAT Gateway**
  - Nombre: `nat-sn-privates`
  - Modo de disponibilidad: **Zonal**
  - Subred: Se elige la subred pública donde se encuentra el servidor público.
  - Tipo de conectividad: **Pública**
  - Asignación automática de **Elastic IP** proporcionada por AWS.
  - Se procede con la creación del NAT Gateway.

El NAT Gateway permite que las instancias ubicadas en subredes privadas puedan salir a Internet (por ejemplo, para descargar paquetes o actualizaciones), 
sin permitir accesos entrantes desde el exterior.  

Esto mantiene el aislamiento de las instancias privadas, reforzando la seguridad de la arquitectura.

---

#### 🛹 Route Tables (Tablas de Enrutamiento)

Se crean dos tablas de ruteo:

- `rt-publics`
- `rt-privates`

Ambas se asocian a la VPC `vpc-brayan-projects`.

Posteriormente:

- `rt-publics` se asocia a las subredes públicas.
- `rt-privates` se asocia a las subredes privadas.

Ahora definimos las rutas:
- En `rt-publics`:
  - `0.0.0.0/0 → Internet Gateway (igw-sn-publics)`

  Esto permite que las subredes públicas tengan acceso directo a Internet.

- En `rt-privates`:
  - `0.0.0.0/0 → NAT Gateway (nat-sn-privates)`

  Esto permite que las subredes privadas tengan salida a Internet únicamente de forma saliente, sin exponerlas públicamente a través del NAT Gateway definido previamente.

---

### 🖥 Paso B: Implementación de Instancias EC2

En esta etapa se implementan las instancias que conforman la capa de cómputo de la arquitectura, donde, se define un **servidor público (Public Host)** para acceso seguro vía SSH y dos **servidores privados** que alojarán la aplicación web.

---

#### 🌐 i. Creación del Servidor Público (Public Host)

Este servidor permite establecer una conexión segura hacia las instancias privadas sin exponerlas directamente a Internet.

#### 🔹 Configuración de la instancia

- Nombre: `server-public-brayan`
- AMI: Linux
- Resto de configuraciones: por defecto
- Par de claves: `clave-server-public-brayan`

#### 🔹 Configuración de red (Actualizar por nuestra VPC y sub-componentes creados anteriormente)

- VPC: `vpc-brayan-projects`
- Subred: Pública en `us-east-1a`
- No asignar IP pública automática
- Crear Security Group: `publics-servers-sg`
- Descripción: Grupo de seguridad de servidor público
- Deshabilitar/Remover las reglas por defecto

Se procede con el lanzamiento de la instancia.

---

#### 🔹 Elastic IP

- Crear una Elastic IP, donde accederemos al apartado de:
  
  **Red y Seguridad (Network & Security)**>**IPs Elasticas (Elastic IPs)**>**Asignar dirección IP elástica (Allocate Elastic IP address)**>**Asignar**
- Una vez creado la IP elástica, la seleccionamos y la asociamos al `server-public-brayan`

Esto garantiza que el servidor público tenga una IP estática para acceso remoto.

---

#### 🔹 Configuración del Security Group

Se agrega la siguiente regla de entrada al grupo de seguridad `publics-servers-sg`:

- Tipo: SSH  
- Protocolo: TCP  
- Puerto: 22  
- Origen: Mi IP pública  

Esto restringe el acceso únicamente a la IP autorizada.

---

#### 🔹 Conexión vía SSH desde Windows 11

Desde PowerShell (ejecutado como administrador):

💡Para un mayor control, les recomiendo pegar uno por uno cada comando
```bash
# Sintaxis general:
icacls nombre_pares_claves_servidor_publico /inheritance:r

# Ejemplo aplicado al proyecto
icacls clave-server-public-brayan.pem /inheritance:r
```
```bash
#Sintaxis general:
icacls nombre_pares_claves_servidor_publico /remove "BUILTIN\Administradores"

# Ejemplo aplicado al proyecto
icacls clave-server-public-brayan.pem /remove "BUILTIN\Administradores"
```
```bash
#Sintaxis general:
icacls nombre_pares_claves_servidor_publico /remove "NT AUTHORITY\SYSTEM"

# Ejemplo aplicado al proyecto
icacls clave-server-public-brayan.pem /remove "NT AUTHORITY\SYSTEM"
```
```bash
#Sintaxis general:
icacls nombre_pares_claves_servidor_publico /grant:r "$($env:USERNAME):(R)"

# Ejemplo aplicado al proyecto
icacls clave-server-public-brayan.pem /grant:r "$($env:USERNAME):(R)"
```
```bash
#Sintaxis general:
ssh ec2-user@IP_PUBLICA -i nombre_pares_claves_servidor_publico

# Ejemplo aplicado al proyecto
ssh ec2-user@IP_PUBLICA -i clave-server-public-brayan.pem

## Después nos preguntará si queremos continuar la conexión (yes/no) e ingresamos:
yes
```
El ajuste de permisos con **icacls** es necesario para que SSH acepte la clave privada en entornos Windows.

---

#### 🔒 ii. Creación de Servidores Privados

Estas instancias alojarán la aplicación web y no tendrán acceso directo desde Internet.

---

#### 💻 Server Privado 1

* Nombre: `server-private-1-brayan`
* AMI: Linux
* Resto de configuraciones: por defecto
* Par de claves: `clave-server-1-private-brayan`

#### Configuración de red (Actualizar por nuestra VPC y sub-componentes creados anteriormente):

* VPC: `vpc-brayan-projects`
* Subred: `Private-1-SN`
* No asignar IP pública automática
* Crear Security Group: `privates-servers-sg`
* Descripción: Grupo de seguridad de servidores privados
* Deshabilitar/Remover las reglas por defecto

Se procede con el lanzamiento de la instancia.

---

#### 💻 Server Privado 2

* Nombre: `server-private-2-brayan`
* AMI: Linux
* Resto de configuraciones: por defecto
* Par de claves: `clave-server-2-private-brayan`

#### Configuración de red (Actualizar por nuestra VPC y sub-componentes creados anteriormente):

* VPC: `vpc-brayan-projects`
* Subred: `Private-2-SN`
* No asignar IP pública automática
* Asignar el Security Group: `privates-servers-sg`

Se procede con el lanzamiento de la instancia.

---

En este punto, se cuenta con:

* 1 servidor público (Public Host).
* 2 servidores privados distribuidos en diferentes Availability Zones.

Aislamiento completo de las instancias privadas respecto a Internet.

---

### 🔐 Paso C: Salto SSH desde Servidor Público hacia Servidores Privados

En esta etapa se configura el acceso seguro hacia las instancias privadas utilizando el servidor público como **Public Host**. El objetivo es mantener las instancias privadas completamente aisladas de Internet, permitiendo acceso únicamente desde el servidor público.

---

#### i. Configuración del Security Group de los Servidores Privados

Se debe agregar una regla de entrada en el Security Group `privates-servers-sg` con la siguiente configuración:

- Tipo: SSH  
- Protocolo: TCP  
- Puerto: 22  
- Origen: Personalizado → `publics-servers-sg`

⚠️ Importante:  
En lugar de permitir acceso desde una IP pública, se permite acceso únicamente desde el **Security Group del servidor público**.  

Esto garantiza que solo el Public Host pueda conectarse a los servidores privados.

---

#### ii. Preparación de las claves dentro del Servidor Público

Antes de realizar el salto SSH, es necesario copiar las claves privadas correspondientes a los servidores privados dentro del servidor público. Para ello, primero nos conectaremos mediante **ssh** al servidor público como lo realizamos anteriormente
y después, por cada servidor privado:

1. Crear un archivo `.pem` vacío dentro del servidor público (Crear uno por uno):

    ```bash
    sudo nano clave-server-1-private-salto-ssh.pem # Servidor privado 1
    sudo nano clave-server-2-private-salto-ssh.pem # Servidor privado 2
    ```
2. Abrir el archivo `.pem` original descargado al crear la instancia privada. Esto lo podemos realizar mediante VS Code.

3. Copiar su contenido (revisar si los datos de la clave privada se copiaron correctamente).

4. Pegar el contenido dentro del archivo creado en el servidor público.

5. Guardamos el contenido con `CTRL+X`, luego le damos a `y` y finalmente `ENTER`.
6. Asignar permisos correctos al archivo:
    ```bash
    sudo chmod 400 clave-server-1-private-salto-ssh.pem # Servidor privado 1
    sudo chmod 400 clave-server-2-private-salto-ssh.pem # Servidor privado 2
    ```

Este procedimiento se repite para cada servidor privado.

---

#### iii. Conexión SSH desde el Servidor Público hacia Servidores Privados

Una vez dentro del servidor público (Linux), se puede establecer conexión SSH hacia las instancias privadas utilizando su IP privada.
```bash
# Sintaxis general
sudo ssh ec2-user@IP_PRIVADA -i nombre_clave_privada.pem

# Ejemplo
sudo ssh ec2-user@IP_PRIVADA -i clave-server-1-private-salto-ssh.pem # Servidor privado 1
sudo ssh ec2-user@IP_PRIVADA -i clave-server-2-private-salto-ssh.pem # Servidor privado 2

## Después nos preguntará si queremos continuar la conexión (yes/no) e ingresamos:
yes
```
Este proceso aplica para cualquier cantidad de servidores privados que formen parte de la arquitectura.

---

Con esto se logra:

* Mantener instancias privadas aisladas de Internet.
* Centralizar el acceso administrativo en el Public Host.
* Aplicar el principio de mínimo privilegio en la conectividad de red.

---

---

### 🌐 Paso D: Instalación de Servidor Web en Instancias Privadas (Vía Public Host)

En esta etapa se instala y configura un servidor web Apache (`httpd`) en cada uno de los servidores privados. Este procedimiento se realiza accediendo primero al **servidor público (Public Host)** y desde allí realizando el salto SSH hacia cada servidor privado. 

El objetivo es validar que ambas instancias privadas puedan servir contenido web y posteriormente ser integradas al Application Load Balancer.

---

#### i. Instalación de Apache (Aplicar en Servidor Privado 1 y 2)

Dentro de cada servidor privado ejecutar:

```bash
sudo yum install httpd -y
```
Esto instala el servidor web Apache en la instancia.

#### ii. Creación del archivo `index.html`

Se crea un archivo HTML básico dentro del directorio raíz del servidor web:

```bash
sudo nano /var/www/html/index.html
```
Dentro del archivo agregar un mensaje diferenciador para identificar cada servidor:
```bash
HOLA DESDE EL SERVIDOR PRIVADO N° (Número del servidor privado accedido) 
FORMO PARTE DE LA INFRAESTRUCTURA DE ALTA DISPONIBILIDAD DEL PROYECTO
```
Guardamos el contenido con `CTRL+X`, luego le damos a `y` y finalmente `ENTER`.

#### iii. Reinicio del servicio Apache

Después de la instalación y configuración del archivo HTML:
```bash
sudo systemctl restart httpd
```

#### iv. Inicio y habilitación del servicio

Iniciar el servicio:
```bash
sudo systemctl start httpd
```
Habilitarlo para que inicie automáticamente al arrancar la instancia:
```bash
sudo systemctl enable httpd
```

---

Con esto se logra:

* Tener ambos servidores privados ejecutando un servicio web activo.
* Validar posteriormente la distribución de tráfico desde el Load Balancer.
* Confirmar que la arquitectura multi-AZ está preparada para servir contenido desde múltiples instancias.

---

### ⚖️ Paso E: Configuración del Application Load Balancer

En esta etapa se implementa el componente encargado de distribuir el tráfico entrante desde Internet hacia los servidores privados, garantizando alta disponibilidad y tolerancia a fallos.

---

#### i. Creación del Application Load Balancer

1. Nos dirigimos al servicio **EC2**.
2. En el panel lateral, seleccionamos **Load Balancing → Load Balancers**.
3. Elegimos **Create Load Balancer**.
4. Seleccionamos **Application Load Balancer** debido a que trabajaremos con solicitudes HTTP no muy potentes.

---

#### ii. Configuración del Balanceador de Carga

#### 🔹 Configuración básica

- Nombre: `alb-brayan-alta-dispo`
- Esquema: **Internet-facing** (Expuesto a Internet)
- Tipo de dirección IP: **IPv4**

---

#### 🔹 Mapeo de Red (Actualizar por nuestra VPC y sub-componentes creados anteriormente)

- VPC: `vpc-brayan-projects`

Al seleccionar la VPC previamente creada (con subredes en múltiples Availability Zones), el balanceador detectará automáticamente las zonas disponibles.

Se deben seleccionar:

- Subred pública en `us-east-1a`
- Subred pública en `us-east-1b`

⚠️ Es importante que el ALB esté en subredes públicas porque recibirá tráfico desde Internet.

---

#### 🔹 Security Group del Load Balancer

Crear un nuevo Security Group:

- Nombre: `alb-brayan-sg`
- Descripción: Grupo de seguridad de Balanceador de carga
- VPC: `vpc-brayan-projects`

Regla de entrada:

- Tipo: HTTP
- Protocolo: TCP
- Puerto: 80
- Origen: `0.0.0.0/0`

Esto permite que cualquier usuario desde Internet pueda acceder al balanceador por el puerto 80.

---

#### 🔹 Listeners y Target Group (Destino del tráfico)

El Listener define por dónde el balanceador recibe tráfico (debido a que aún no tenemos un certificado SSL o TSL).

- Protocolo: HTTP
- Puerto: 80

Como acción predeterminada, se debe crear un nuevo **Target Group**.

---

#### 🎯 Creación del Target Group

- Tipo de destino: **Instancias**
- Nombre: `grupo-destino-servers-privados`
- Protocolo: HTTP
- Puerto: 80
- Tipo de IP: IPv4
- VPC: `vpc-brayan-projects`

Luego debemos de configurar los: `Health Checks` (Comprobaciones de Estado)
donde el Load Balancer verifica constantemente el estado de las instancias antes de enviarles tráfico.

Configuración:

- Protocolo: HTTP
- Ruta: `/` (por defecto)

Configuraciones avanzadas incluyen:

- Umbral saludable (Healthy threshold): 5
- Umbral no saludable (Unhealthy threshold): 2
- Tiempo de espera de respuesta: 10 seconds
- Intervalo de tiempo para verificar estado (Interval): 20 seconds
- Codigo de estado correcto (Success codes): 200

Estas comprobaciones garantizan que el tráfico solo se envíe a instancias operativas. Asimismo, debemos registrar las instancias privadas en el Target Group. Dando click en **siguiente**, vamos a seleccionar:

- `server-private-1-brayan`
- `server-private-2-brayan`

Agregar ambas al Target Group (Incluir como pendientes a continuación) y crearlo.

Finalmente, asociar este Target Group al Application Load Balancer y proceder con su creación.

---

#### iii. Ajuste del Security Group de los Servidores Privados

Hasta este punto, el Load Balancer está creado, pero aún no puede comunicarse con los servidores privados por el puerto 80.

Para permitirlo, se debe agregar una nueva regla de entrada en el Security Group `privates-servers-sg`:

- Tipo: HTTP
- Protocolo: TCP
- Puerto: 80
- Origen: `alb-brayan-sg` (Security Group del Load Balancer)

⚠️ Esto permite que solo el Load Balancer pueda enviar tráfico HTTP hacia las instancias privadas.

---

### 🔍 Validación Final

Una vez configurado todo:

- Esperemos que el Application Load Balancer cambie su estado de: **Provisionando(Provisioning)** a **Activo (Active)**
- Accedemos al DNS público proporcionado por el Application Load Balancer: **Seleccionamos el Application Load Balancer > Details > DNS name**

  *Example: alb-brayan-alta-dispo-1835153004.us-east-1.elb.amazonaws.com*
  
  **👁️ Puede tomar unos minutos para que accedamos correctamente a los index.html de ambos servidores**
- Refrescar varias veces el navegador.

Se podrá observar cómo el tráfico se distribuye entre:

- `server-private-1-brayan`
- `server-private-2-brayan`

Confirmando así que la arquitectura Multi-AZ con Load Balancing funciona correctamente y que el sistema es tolerante a fallos a nivel de instancia.

---