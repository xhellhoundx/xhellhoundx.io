<div align="center">
    <img src="./assets/dreaming_icon.png" width="400" height="400">
</div>

<div align="center">

# Dreaming <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CVE-2020-29607**, **Second-Order SQL Injection**, **Python Library Hijacking**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con www-data y lucien](#shell-con-www-data-y-lucien)
- [Shell con death](#shell-con-death)
- [Shell con morpheus](#shell-con-morpheus)


### Escaneos

```shell
nmap -p- -sS --open --min-rate 5000 -Pn -n -oG target.log 10.114.182.94
```

```log
# Nmap 7.95 scan initiated Fri Dec 25 03:50:24 2026 as: nmap -p- -sS --open --min-rate 5000 -Pn -n -oG target.log 10.114.182.94
Host: 10.114.182.94 ()	Status: Up
Host: 10.114.182.94 ()	Ports: 22/open/tcp//ssh///, 80/open/tcp//http///	Ignored State: closed (65533)
# Nmap done at Fri Dec 25 03:50:38 2026 -- 1 IP address (1 host up) scanned in 13.60 seconds
```

```shell
nmap -p22,80 -sV -sC -v -oN openPorts.log 10.114.182.94
```

```log
# Nmap 7.95 scan initiated Fri Dec 25 03:52:00 2026 as: nmap -p22,80 -sV -sC -v -oN openPorts.log 10.114.182.94
Nmap scan report for dreaming.thm (10.114.182.94)
Host is up (0.079s latency).

PORT   STATE SERVICE VERSION
22/tcp open  ssh     OpenSSH 8.2p1 Ubuntu 4ubuntu0.13 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   3072 3f:93:4b:05:5a:8d:4f:6e:99:ea:88:37:dd:69:c8:2f (RSA)
|   256 2e:92:a1:de:37:4d:32:2c:5f:b9:34:db:11:00:54:70 (ECDSA)
|_  256 b2:36:83:86:d5:51:d9:d5:db:3d:9f:1b:13:7a:4d:7e (ED25519)
80/tcp open  http    Apache httpd 2.4.41 ((Ubuntu))
|_http-title: Apache2 Ubuntu Default Page: It works
| http-methods: 
|_  Supported Methods: GET POST OPTIONS HEAD
|_http-server-header: Apache/2.4.41 (Ubuntu)
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Read data files from: /usr/bin/../share/nmap
Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Fri Dec 25 03:52:10 2026 -- 1 IP address (1 host up) scanned in 9.93 seconds
```

### Investigando servicio web

Al ingresar al servicio web por el puerto `80/HTTP` nos encontramos con la página de inicio de `Apache Server`, así que si ejecutamos un escaneo con `ffuf` contraremos que existe la ruta `/app` la cual contiene un directorio, que es otra ruta, llamado `pluck-4.7.13/` ingresamos y nos encontraremos con una página llamada "**dreaming**"; como podemos notar, si revisamos el código fuente, está gestionado por "**Pluck CMS**"; un poco de información:

> Pluck is a small and simple content management system (CMS), written in PHP. With Pluck, you can easily manage your own website. Pluck focuses on simplicity and ease of use. This makes Pluck an excellent choice for every small website. Licensed under the General Public License (GPL), Pluck is completely open source. This allows you to do with the software whatever you want, as long as the software stays open source.

Si leemos un poco de información extra en internet encontraremos una característica que este CMS se gestiona sin base de datos, a través de "_flat-files_", es decir archivos con información.

En este caso la versión que se está gestionando es **pluck 4.7.13**.

<div align="center">
    <img src="./assets/apache_homepage.png">
    <br>
    <em>Página de inicio de Apache - Homepage</em>
    <br><br>
    <img src="./assets/web_app_route.png">
    <br>
    <em>Ruta <code>/app</code></em>
    <br><br>
    <img src="./assets/dreaming_homepage.png">
    <br>
    <em>Página de inicio de "dreaming"</em>
    <br><br>
    <img src="./assets/pluck_version.png">
    <br>
    <em>Versión de <strong>pluck</strong></em>
</div>

<br><br>

### Shell con www-data y lucien

Como podemos ver en el footer de la página hay un pequeño enlace que dice `admin`, nos redirige al login del CMS, si probamos algunas contraseñas basicas, encontraremos que la contraseña es "__password__" y lograremos ingresar como **admin** al CMS.

Si buscamos por vulnerabilidades para este CMS por su versión, encontraremos el **CVE-2020-29607**, que cuenta con múltiples scripts de explotación de la vulnerabilidad "RCE", puede verificarse en los siguientes enlaces.

> [!TIP]
> https://nvd.nist.gov/vuln/detail/cve-2020-29607
> 
> https://github.com/MarkLee131/awesome-web-pocs/blob/main/CVE-2020-29607.md
>
> https://github.com/abbarhissarh/CVE-2020-29607


> [!NOTE]
> Si van a usar el exploit de https://github.com/abbarhissarh/CVE-2020-29607
> 
> El comando el la CLI es:
> 
> `python3 exploit.py <IP> <PORT> password /app/pluck-4.7.13`

Ejecutamos el exploit y nos dará una web shell. Si buscamos usuarios dentro del sistema encontraremos varios. Nos dirigimos a la ruta `/opt` del sistema y encontraremos dos scripts: `getDreams.py` y `test.php` teniendo este último la contraseña del usuario **lucien**, la tomaremos y podremos entrar por el puerto 22 - SSH, al ingresar encontraremos el primer flag 'lucien_flag'

> [!NOTE]
> Personalmente decidí hacer una shell reverse desde la web shell para trabajar más cómodo.

<div align="center">
    <img src="./assets/exploit_execution.png">
    <br>
    <em>Ejecución del exploit</em>
    <br><br>
    <img src="./assets/web_shell.png">
    <br>
    <em>Web Shell</em>
    <br><br>
    <img src="./assets/users_listing.png">
    <br>
    <em>Enumeración de usuarios del sistema</em>
    <br><br>
    <img src="./assets/test_script.png">
    <br>
    <em>Script de prueba</em>
    <br><br>
    <img src="./assets/lucien_flag.png">
    <br>
    <em>Flag 'lucien_flag.txt'</em>
</div>

<br><br>

Si listamos los permisos de **lucien** con `sudo -l` encontraremos que podemos ejecutar el script `getDreams.py` en la ruta `/home/death` con el usuario **death** sin necesidad de contraseña, así que podemos intentar conectarnos a `mysql` antes con **lucien** pero la contraseña que conseguimos anteriormente fallará, por lo que si buscamos en el archivo `.bash_history` de **lucien** encontraremos otra contraseña que nos servirá para conectarnos a la BBDD para revisar las tablas y encontrar los '__dreamers__' con su '__dream__' que se ejecutan en el script.

<div align="center">
    <img src="./assets/getdreams_script_perms.png">
    <br>
    <em>Permisos <code>sudo</code> con <strong>lucien</strong></em>
    <br><br>
    <img src="./assets/lucien_history.png">
    <br>
    <em>Historial de comandos de <strong>lucien</strong></em>
    <br><br>
    <img src="./assets/getdreams_script.png">
    <br>
    <em>Script <code>getDreams.py</code></em>
    <br><br>
    <img src="./assets/library_db.png">
    <br>
    <em>BBDD library</em>
</div>

<br><br>

### Shell con death

Entonces en este punto lo que podemos hacer es añadir un comando malicioso a la base de datos **library** que se ejecute en el script, ya que el método `subprocess.check_output` tiene el argumento `shell=True` ejecutaría una `/bin/sh` y podemos pasar metacaracteres como `; && ||`; así que usaremos una Shell Reverse de `mkfifo` para evitar inconvenientes como comillas dentro de comillas en la query, ejecutamos el script como **death** y obtendremos una Shell Reverse, al ingresar podremos leer el flag 'death_flag.txt'

<div align="center">
    <img src="./assets/evil_query.png">
    <br>
    <em>Query maliciosa</em>
    <br><br>
    <img src="./assets/death_rev_shell.png">
    <br>
    <em>Shell reverse con <strong>death</strong></em>
    <br><br>
    <img src="./assets/death_flag.png">
    <br>
    <em>Flag 'death_flag.txt'</em>
</div>

<br><br>

### Shell con morpheus

En este punto extraemos la contraseña del script (ya sabemos que estaba en texto plano cuando vimos el script modelo) y nos conectamos por el servicio SSH. Estando con el usuario **death** el cual realmente no tiene privilegios con `sudo` decidimos buscar en el directorio del usuario **morpheus** y encontramos un script `restore.py` el cual está usando la librería `shutil`, si listamos los permisos de esa librería veremos que el grupo es **death**, así que tendremos permisos de escritura en ese archivo, sin embargo como no podemos ejecutar el script, traeré a esta máquina **pspy64** para confirmar que se esté ejecutando con un `cronjob`; una vez confirmado solo tendriamos que incluir código malicioso dentro del archivo `/usr/lib/python3.8/shutil.py` en el método `copy2`; esperamos que se ejecute y obtendremos una Shell Reverse como **morpheus**, obtendremos el último flag 'morpheus_flag.txt'

<div align="center">
    <img src="./assets/lib_perms.png">
    <br>
    <em>Permisos de librerías/archivos</em>
    <br><br>
    <img src="./assets/script_execution_bak.png">
    <br>
    <em>Ejecución <code>pspy64</code> - Script se está ejecutando</em>
    <br><br>
    <img src="./assets/lib_file.png">
    <br>
    <em>Payload malicioso en el archivo de la librería</em>
    <br><br>
    <img src="./assets/morpheus_rev_shell.png">
    <br>
    <em>Shell Reverse con <strong>morpheus</strong></em>
    <br><br>
    <img src="./assets/morpheus_flag.png">
    <br>
    <em>Flag 'morpheus_flag.txt'</em>
</div>

<br><br>

Foto: `lib_perms`; script_execution_bak; lib_file; morpheus_rev_shell; morpheus_flag <- Tapar flag 'morpheus_flag'

---

<div align="center">

**HellHound DevSecOps**<br>
*Ciberseguridad, Análisis de Sistemas & Reports*

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/xhellhoundx/)
[![YouTube](https://img.shields.io/badge/YouTube-FF0000?style=flat&logo=youtube&logoColor=white)](https://www.youtube.com/@H3llH0undDSO)
[![X](https://img.shields.io/badge/X-000000?style=flat&logo=x&logoColor=white)](https://x.com/hellhoundso)

</div>