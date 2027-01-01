<div align="center">
    <img src="./assets/thompson_icon.png" width="400" height="400">
</div>

<div align="center">

# Thompson <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CWE-1392: Use of Default Credentials**, **CWE-434: Unrestricted Upload of File with Dangerous Type**, **CWE-732: Incorrect Permission Assignment for Critical Resource**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con tomcat](#shell-con-tomcat)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -v -oG openPorts.log 10.114.160.152
```

```log
# Nmap 7.95 scan initiated Fri Jan  1 15:04:47 2027 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -v -oG openPorts.log 10.114.160.152
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.160.152 ()	Status: Up
Host: 10.114.160.152 ()	Ports: 22/open/tcp//ssh///, 8009/open/tcp//ajp13///, 8080/open/tcp//http-proxy///
# Nmap done at Fri Jan  1 15:05:09 2027 -- 1 IP address (1 host up) scanned in 22.00 seconds
```

```shell
nmap -p22,8009,8080 -sV -sC -v -oN target.log 10.114.160.152
```

```log
# Nmap 7.95 scan initiated Fri Jan  1 15:05:26 2027 as: nmap -p22,8009,8080 -sV -sC -v -oN target.log 10.114.160.152
Nmap scan report for thompson.thm (10.114.160.152)
Host is up (0.088s latency).

PORT     STATE SERVICE VERSION
22/tcp   open  ssh     OpenSSH 7.2p2 Ubuntu 4ubuntu2.8 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   2048 fc:05:24:81:98:7e:b8:db:05:92:a6:e7:8e:b0:21:11 (RSA)
|   256 60:c8:40:ab:b0:09:84:3d:46:64:61:13:fa:bc:1f:be (ECDSA)
|_  256 b5:52:7e:9c:01:9b:98:0c:73:59:20:35:ee:23:f1:a5 (ED25519)
8009/tcp open  ajp13   Apache Jserv (Protocol v1.3)
|_ajp-methods: Failed to get a valid response for the OPTION request
8080/tcp open  http    Apache Tomcat 8.5.5
|_http-favicon: Apache Tomcat
| http-methods: 
|_  Supported Methods: GET HEAD POST
|_http-title: Apache Tomcat/8.5.5
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Read data files from: /usr/bin/../share/nmap
Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Fri Jan  1 15:05:36 2027 -- 1 IP address (1 host up) scanned in 10.21 seconds
```

### Investigando servicio web

Al ingresar por el servicio `8080/HTTP` encontraremos la página de inicio de `Apache Tomcat 8.5.5`, si vamos al botón "Server Status" nos dará un _prompt_ y pedirá credenciales, al cancelar nos enviará a la página de **401 Unauthorized** y podremos ver las credenciales por defecto: usuario **tomcat**, contraseña **s3cret**, las tomamos e introducimos en el _prompt_ ahora podemos acceder a los recursos internos del servidor

<div align="center">
    <img src="./assets/tomcat_homepage.png">
    <br>
    <em>Apache Tomcat - Página de documentación</em>
    <br><br>
    <img src="./assets/tomcat_prompt.png">
    <br>
    <em>Prompt de login de Apache Tomcat</em>
    <br><br>
    <img src="./assets/default_creds.png">
    <br>
    <em>Credenciales por defecto</em>
    <br><br>
    <img src="./assets/tomcat_server.png">
    <br>
    <em>Página "Server Status" del servidor (ya logueado)</em>
</div>

<br><br>

### Shell con tomcat

Una vez estando dentro, si vamos a la ruta `/manager/html/` veremos que se puede cargar un archivo `WAR` (puedes leer qué es un archivo `WAR` en [esta página](https://jar.tools/kb/what-is-a-war-file)). Así que investigué un poco si era posible cargar un archivo **WAR** malicioso y es totalmente posible y lo podemos craftear con `msfvenom`, puedes leer el modelo de explotación en [esta página](https://hackviser.com/tactics/pentesting/services/tomcat#war-file-upload-manager-access); una vez que tengamos el archivo `WAR` creado, podemos cargarlo a la página y tendremos disponible la ruta del archivo en el contenido, simplemente nos dirigimos a esa ruta con el puerto previamente a la escucha y nos dará una Shell Reverse

> [!NOTE]
> La página que he propuesto para el modelo de explotación NO es igual al vector de ataque que usé para este reto, es simplemente una guía útil del proceso a seguir.
>
> Si vas a usar un archivo `WAR` puedes apoyarte con [esta página](https://charlesreid1.com/wiki/MSFVenom) para entender la creación del payload

<div align="center">
    <img src="./assets/upload_warfile.png">
    <br>
    <em>Sección para cargar el archivo <code>WAR</code></em>
    <br><br>
    <img src="./assets/war_route.png">
    <br>
    <em>Ruta del archivo <code>WAR</code></em>
    <br><br>
    <img src="./assets/rev_shell.png">
    <br>
    <em>Shell Reverse</em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Ahora que tenemos la Shell Reverse, buscamos por servicios y usuarios en el sistema, así que si vemos en el directorio del usuario **jack** encontraremos el primer flag 'user.txt'; además, un script bastante curioso llamado `id.sh`, el cual está bastante interesante ya que tiene permisos bastante abiertos, por lo que tendremos permiso de escritura y ejecución pero por sí mismo no sirve, ya que si lo ejecutamos con el usuario actual **tomcat** seguirá ejecutando los comandos como el usuario en cuestión; si revisamos el archivo `/etc/crontab` veremos que ahí está justamente lo que necesitamos, se está ejecutando el script cada 60 segundos (1 minuto) con el usuario **root** así que solamente tenemos que poner un payload malicioso que nos beneficie y escalaremos privilegios, esperamos que se ejecute el script y seremos **root**

<div align="center">
    <img src="./assets/first_flag.png">
    <br>
    <em>Flag 'user.txt'</em>
    <br><br>
    <img src="./assets/crontab.png">
    <br>
    <em><code>/etc/crontab</code></em>
    <br><br>
    <img src="./assets/bash_perms.png">
    <br>
    <em>Payload malicioso</em>
    <br><br>
    <img src="./assets/root_flag.png">
    <br>
    <em>Flag 'root.txt'</em>
</div>

<br><br>

---

<div align="center">

**HellHound DevSecOps**<br>
*Ciberseguridad, Análisis de Sistemas & Reports*

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/xhellhoundx/)
[![YouTube](https://img.shields.io/badge/YouTube-FF0000?style=flat&logo=youtube&logoColor=white)](https://www.youtube.com/@H3llH0undDSO)
[![X](https://img.shields.io/badge/X-000000?style=flat&logo=x&logoColor=white)](https://x.com/hellhoundso)

</div>