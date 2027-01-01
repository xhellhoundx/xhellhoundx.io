<div align="center">
    <img src="./assets/ignite_icon.png" width="400" height="400">
</div>

<div align="center">

# Ignite <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CWE-1392: Use of Default Credentials**, **Pre-Auth Remote Code Execution**, **CVE-2018-16763**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con www-data](#shell-con-www-data)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -v -oG openPorts.log 10.114.182.222
```

```log
# Nmap 7.95 scan initiated Tue Dec 29 18:15:55 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -v -oG openPorts.log 10.114.182.222
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.182.222 ()	Status: Up
Host: 10.114.182.222 ()	Ports: 80/open/tcp//http///
# Nmap done at Tue Dec 29 18:16:11 2026 -- 1 IP address (1 host up) scanned in 16.08 seconds
```

```shell
nmap -p80 -sV -sC -v -oN target.log 10.114.182.222
```

```log
# Nmap 7.95 scan initiated Tue Dec 29 18:16:28 2026 as: nmap -p80 -sV -sC -v -oN target.log 10.114.182.222
Nmap scan report for ignite.thm (10.114.182.222)
Host is up (0.070s latency).

PORT   STATE SERVICE VERSION
80/tcp open  http    Apache httpd 2.4.18 ((Ubuntu))
| http-methods: 
|_  Supported Methods: GET HEAD POST OPTIONS
|_http-server-header: Apache/2.4.18 (Ubuntu)
| http-robots.txt: 1 disallowed entry 
|_/fuel/
|_http-title: Welcome to FUEL CMS

Read data files from: /usr/bin/../share/nmap
Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Tue Dec 29 18:16:40 2026 -- 1 IP address (1 host up) scanned in 11.65 seconds
```

### Investigando servicio web

Como se puede ver en el escaneo de puertos con `nmap`, solo está el puerto `80/HTTP` abierto, y en él está corriendo el CMS **Fuel v1.4**, no le han cambiado el documento HTML de la documentación así que podemos leer la configuración inicial del CMS, sin embargo, en el mismo escaneo marca la ruta `/fuel/` el cual tiene un formulario de login y que también podremos encontrar si leemos la documentación en cuestión, así que si buscamos por credenciales por defecto en internet (_default credentials_) para el CMS, encontraremos que se puede acceder con las credenciales `admin:admin`, si las probamos en este servidor, funcionará, lo cual tampoco deja muchas dudas ya que ni siquiera han sacado la guía de configuración inicial.

<div align="center">
    <img src="./assets/docs_config.png">
    <br>
    <em>HTML de documentación</em>
    <br><br>
    <img src="./assets/login_form.png">
    <br>
    <em>Formulario de Login</em>
    <br><br>
    <img src="./assets/cms_dashboard.png">
    <br>
    <em>Dashboard</em>
</div>

<br><br>

### Shell con www-data

Si buscamos vulnerabilidades para esta versión de **Fuel** encontraremos muchas, yo personalmente usaré [este exploit](https://www.exploit-db.com/exploits/50477) (merecidos agradecimientos al desarrollador) el cual nos ofrece "Ejecución remota de código" - **Pre-Auth Remote Code Execution** - **CVE-2018-16763**. Así que tomaremos el exploit y lo ejecutamos, podremos ejecutar comandos y obtener el primer flag 'flag.txt'

<div align="center">
    <img src="./assets/first_flag.png">
    <br>
    <em>HTML de documentación</em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Ahora que tenemos el primer flag, podemos conectarnos con una Shell Reverse, directamente enumeramos usuarios, permisos, puertos abiertos, etc en esta máquina objetivo, lo que me llama la atención es que está el puerto `3306` abierto, lo que es común para el gestor MySQL, así que sin ir muy lejos de los archivos locales del CMS, buscaremos el archivo de configuración con la BBDD donde seguramente encontraremos credenciales, para nuestra sorpresa (ya que no habían más usuarios que root) encontraremos las credenciales de **root** en la ruta `/var/www/html/fuel/application/config` estará el archivo `database.php` y tendrá las credenciales, cambiamos de usuario y obtendremos el flag 'root.txt'

<div align="center">
    <img src="./assets/rev_shell.png">
    <br>
    <em>Shell Reverse</em>
    <br><br>
    <img src="./assets/root_creds.png">
    <br>
    <em>Credenciales de <strong>root</strong></em>
</div>

<br><br>
Foto: rev_shell; root_creds; root_flag

---

<div align="center">

**HellHound DevSecOps**<br>
*Ciberseguridad, Análisis de Sistemas & Reports*

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/xhellhoundx/)
[![YouTube](https://img.shields.io/badge/YouTube-FF0000?style=flat&logo=youtube&logoColor=white)](https://www.youtube.com/@H3llH0undDSO)
[![X](https://img.shields.io/badge/X-000000?style=flat&logo=x&logoColor=white)](https://x.com/hellhoundso)

</div>