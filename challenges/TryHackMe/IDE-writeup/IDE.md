<div align="center">
    <img src="./assets/ide-icon.png" width="400" height="400">
</div>

<div align="center">

# IDE <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CVE-2018-14009**, **RCE - Remote Command Execution**, **CWE-20: Improper Input Validation**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con www-data](#shell-con-www-data)
- [Shell con drac](#shell-con-drac)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n 10.114.136.122 -oG target.log
```

```log
# Nmap 7.95 scan initiated Wed Nov 18 21:03:05 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log 10.114.136.122
Host: 10.114.136.122 ()	Status: Up
Host: 10.114.136.122 ()	Ports: 21/open/tcp//ftp///, 22/open/tcp//ssh///, 80/open/tcp//http///, 62337/open/tcp/////
# Nmap done at Wed Nov 18 21:03:26 2026 -- 1 IP address (1 host up) scanned in 21.06 second
```

```shell
nmap -p21,22,80,62337 -sV -sC 10.114.136.122 -oN openPorts.log
```

```log
# Nmap 7.95 scan initiated Wed Nov 18 21:03:49 2026 as: nmap -p21,22,80,62337 -sV -sC -oN openPorts.log 10.114.136.122
Nmap scan report for ide.thm (10.114.136.122)
Host is up (0.11s latency).

PORT      STATE SERVICE VERSION
21/tcp    open  ftp     vsftpd 3.0.3
| ftp-syst: 
|   STAT: 
| FTP server status:
|      Connected to ::ffff:192.168.137.54
|      Logged in as ftp
|      TYPE: ASCII
|      No session bandwidth limit
|      Session timeout in seconds is 300
|      Control connection is plain text
|      Data connections will be plain text
|      At session startup, client count was 1
|      vsFTPd 3.0.3 - secure, fast, stable
|_End of status
|_ftp-anon: Anonymous FTP login allowed (FTP code 230)
22/tcp    open  ssh     OpenSSH 7.6p1 Ubuntu 4ubuntu0.3 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   2048 e2:be:d3:3c:e8:76:81:ef:47:7e:d0:43:d4:28:14:28 (RSA)
|   256 a8:82:e9:61:e4:bb:61:af:9f:3a:19:3b:64:bc:de:87 (ECDSA)
|_  256 24:46:75:a7:63:39:b6:3c:e9:f1:fc:a4:13:51:63:20 (ED25519)
80/tcp    open  http    Apache httpd 2.4.29 ((Ubuntu))
|_http-title: Apache2 Ubuntu Default Page: It works
|_http-server-header: Apache/2.4.29 (Ubuntu)
62337/tcp open  http    Apache httpd 2.4.29 ((Ubuntu))
|_http-title: Codiad 2.8.4
|_http-server-header: Apache/2.4.29 (Ubuntu)
Service Info: OSs: Unix, Linux; CPE: cpe:/o:linux:linux_kernel

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Wed Nov 18 21:04:05 2026 -- 1 IP address (1 host up) scanned in 15.98 second
```

<br><br>

### Investigando servicio web

Encontramos dos servicios HTTP corriendo: uno por el puerto `80` y otro en el puerto `62337`. El del puerto `80` tiene la página de inicio de `Apache` y el otro tiene un formulario de acceso (login). No tenemos credenciales ni parecen haber rutas escondidas (por el momento) en el puerto `80`; revisamos el puerto `21` servicio `FTP` y encontramos una nota de parte de **drac** a **john**, que además nos dan dos posibles usuarios para el sistema, donde dice que "ha cambiado su ... y que tenga cuidado con la imagen". Al entrar nos encontramos con un "**IDE**" (_Integrated Development Environment_ - _Entorno de desarrollo integrado_).

> [!TIP]
> La contraseña es bastante obvia.

<br>

<div align="center">
    <img src="./assets/homepage_80.png">
    <br>
    <em>Página de inicio de Apache - Puerto <strong>80</strong></em>
    <br><br>
    <img src="./assets/homepage_62337.png">
    <br>
    <em>Página de inicio de sesión puerto <strong>62337</strong></em>
    <br><br>
    <img src="./assets/ftp_note.png">
    <br>
    <em>Servicio <strong>FTP</strong></em>
    <br><br>
    <img src="./assets/note.png">
    <br>
    <em>Nota encontrada</em>
    <br><br>
    <img src="./assets/ide.png">
    <br>
    <em>IDE</em>
</div>

<br><br>

### Shell con www-data

Lo siguiente es bastante curioso ya que a pesar que este proyecto consiste en una conexión mediante sockets para video-stream, la vulnerabilidad no se encuentra en el código, sino en el IDE, es decir, si vemos la versión en el título de la página veremos que es **Codiad 2.8.4**, si buscamos información al respecto encontraremos una vulnerabilidad que consiste en **RCE** (_Remote Command Execution_), [**Exploit-DB**](https://www.exploit-db.com/exploits/49705) tiene un script muy bueno, si tienen `searchsploit` pueden usar `searchsploit -m 49705`, es un script de Python con indicaciones, lo ejecutamos y obtenemos una Shell Reverse como **www-data**

<div align="center">
    <img src="./assets/rev-shell.png">
    <br>
    <em>Shell Reverse</em>
</div>

<br><br>

### Shell con drac

Si nos dirigimos al directorio `/home/drac` veremos que en el flag 'user.txt' no tendremos permisos de lectura, pero sí en el archivo `.bash_history` del usuario **drac** y si lo leemos encontraremos las credenciales de `mysql`, la cual a su vez es la credencial del usuario **drac**, ahora podemos entrar por el servicio `SSH` y obtener el primer flag 'user.txt'

<div align="center">
    <img src="./assets/flag_creds.png">
    <br>
    <em>Archivo <code>.bash_history</code></em>
    <br><br>
    <img src="./assets/ssh_drac.png">
    <br>
    <em>Ingresando con usario <strong>drac</strong></em>
    <br><br>
    <img src="./assets/first_flag.png">
    <br>
    <em>Primer flag 'user.txt'</em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Ahora la escalada de privilegios es bastante simple, si listamos permisos con `sudo -l` veremos que podemos ejecutar sin contraseña `service vsftpd reload`, lo que debemos hacer es buscar el archivo `vsftpd.service` y escribir en él, para nuestra suerte el archivo pertenece a grupo **drac** y tenemos permiso de escritura, así que habría que cambiar las líneas que dicen `ExecStart=` y `ExecStartPre=` y enviarnos una Shell Reverse, escuchar en el puerto correspondiente y ejecutar el comando. Seremos **root** y obtendremos el flag ...

<div align="center">
    <img src="./assets/service_perms.png">
    <br>
    <em>Listando permisos y ubicando archivo <code>.service</code></em>
    <br><br>
    <img src="./assets/service_file_change.png">
    <br>
    <em>Editando archivo <code>vsftpd.service</code></em>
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