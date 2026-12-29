<div align="center">
    <img src="./assets/library_icon.jpeg" width="400" height="400">
</div>

<div align="center">

# Library <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**SSH Credential Brute-Forcing**, **CWE-307: Improper Restriction of Excessive Authentication Attempts**, **Sudo Misconfiguration – Writable Script Abuse**, **CWE-732: Incorrect Permission Assignment for Critical Resource**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con meliodas](#shell-con-meliodas)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)
- [Parte 5](#parte-5)
- [Parte N](#parte-n)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log -v 10.114.168.91
```

```log
# Nmap 7.95 scan initiated Sun Dec 27 09:08:37 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log -v 10.114.168.91
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.168.91 ()	Status: Up
Host: 10.114.168.91 ()	Ports: 22/open/tcp//ssh///, 80/open/tcp//http///
# Nmap done at Sun Dec 27 09:08:52 2026 -- 1 IP address (1 host up) scanned in 14.27 seconds
```

```shell
nmap -p22,80 -sV -sC -v -oN openPorts.log 10.114.168.91
```

```log
# Nmap 7.95 scan initiated Sun Dec 27 09:09:12 2026 as: nmap -p22,80 -sV -sC -v -oN openPorts.log 10.114.168.91
Nmap scan report for library.thm (10.114.168.91)
Host is up (0.090s latency).

PORT   STATE SERVICE VERSION
22/tcp open  ssh     OpenSSH 7.2p2 Ubuntu 4ubuntu2.8 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   2048 c4:2f:c3:47:67:06:32:04:ef:92:91:8e:05:87:d5:dc (RSA)
|   256 68:92:13:ec:94:79:dc:bb:77:02:da:99:bf:b6:9d:b0 (ECDSA)
|_  256 43:e8:24:fc:d8:b8:d3:aa:c2:48:08:97:51:dc:5b:7d (ED25519)
80/tcp open  http    Apache httpd 2.4.18 ((Ubuntu))
| http-methods: 
|_  Supported Methods: POST OPTIONS GET HEAD
|_http-title: Welcome to  Blog - Library Machine
|_http-server-header: Apache/2.4.18 (Ubuntu)
| http-robots.txt: 1 disallowed entry 
|_/
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Read data files from: /usr/bin/../share/nmap
Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Sun Dec 27 09:09:21 2026 -- 1 IP address (1 host up) scanned in 9.37 seconds
```

### Investigando servicio web

Al ingresar por el puerto `80/HTTP` veremos que estamos lidiando con un "blog" (_simulado_), podemos ver algo de información, algunas secciones en el navbar, pero no mucho más. Lo que si podemos remarcar por encima son dos cosas: 1. Hay un usuario llamado **meliodas**; 2. Más abajo podemos ver publicaciones de los usuarios del sistema (desconozco si es a modo simulación). Si observamos el archivo `/robots.txt` encontraremos que el "**User-Agent**" tiene valor **rockyou**

<br>

<div align="center">
    <img src="./assets/blog_homepage.png">
    <br>
    <em>Homepage - Blog</em>
    <br><br>
    <img src="./assets/users_comments.png">
    <br>
    <em>Comentarios de usuarios del sistema</em>
    <br><br>
    <img src="./assets/robots.png">
    <br>
    <em><code>/robots.txt</code></em>
</div>

<br><br>

### Shell con meliodas

Luego de intentar algunos escaneos y probar el formulario al final del blog, puedo notar que se agotan las posibilidades por el servidor web, así que pienso en que ya tenemos un usuario que es **meliodas**, lo otro es la referencia **rockyou** en el archivo `robots.txt`, si no tenemos ningún formulario (o por lo menos no lo encontré), intento hacer fuerza bruta por el puerto `22/SSH` y encontramos la contraseña para el usuario en cuestión, entramos por el servicio SSH y encontramos el primer flag 'user.txt'

<div align="center">
    <img src="./assets/hydra_pass.png">
    <br>
    <em>Contraseña obtenida con <code>hydra</code> - BruteForce</em>
    <br><br>
    <img src="./assets/first_flag.png">
    <br>
    <em>Flag 'user.txt'</em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Si listamos los permisos de **meliodas** con `sudo -l` podemos ejecutar `/usr/bin/python* /home/meliodas/bak.py` sin contraseña (NOPASSWD), sin embargo al ejecutar el script vemos que no ocurrirá nada, incluso si hacemos `unzip` no habrá mayor diferencia, lo cierto es que a pesar que no tenemos permisos de escritura sobre el archivo, si tenemos permisos de escritura en este directorio, ya que pertenece al usuario con el que estamos, en este caso lo que podríamos hacer es reemplazar el script en cuestión por uno a nuestra conveniencia que nos otorgue una Shell, así que reemplazamos el archivo, lo ejecutamos como **root** y escalamos privilegios, obtendremos el flag 'root.txt'

> [!NOTE]
> El script está haciendo backup del directorio `/var/www/html` en un archivo `.zip`

<div align="center">
    <img src="./assets/sudo_perms.png">
    <br>
    <em>Permisos con <code>sudo</code> para el usuario <strong>meliodas</strong></em>
    <br><br>
    <img src="./assets/script.png">
    <br>
    <em>Script malicioso</em>
    <br><br>
    <img src="./assets/root_flag.png">
    <br>
    <em>Flag 'root.txt'</em>
</div>

<br><br>
Foto: sudo_perms; script; root_flag <-- tapar flag en 'root_flag'

### Parte 5

### Parte N

---

<div align="center">

**HellHound DevSecOps**<br>
*Ciberseguridad, Análisis de Sistemas & Reports*

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/xhellhoundx/)
[![YouTube](https://img.shields.io/badge/YouTube-FF0000?style=flat&logo=youtube&logoColor=white)](https://www.youtube.com/@H3llH0undDSO)
[![X](https://img.shields.io/badge/X-000000?style=flat&logo=x&logoColor=white)](https://x.com/hellhoundso)

</div>