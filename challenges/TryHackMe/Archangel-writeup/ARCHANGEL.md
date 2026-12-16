<div align="center">
    <img src="./assets/archangel_icon.png" width="400" height="400">
</div>

<div align="center">

# Archangel <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**Local File Inclusion - LFI**, **CWE-98: Improper Control of Filename for Include/Require Statement in PHP Program**, **Log Poisoning**, **CWE-117: Improper Output Neutralization for Logs**, **CWE-732: Incorrect Permission Assignment for Critical Resource**, **tool2**, **toolN**, **xN**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Reconocimiento Web](#reconocimiento-web)
- [Shell con archangel](#shell-con-archangel)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -vvv -oG target.log 10.114.132.168
```

```log
# Nmap 7.95 scan initiated Mon Nov 30 12:51:35 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -vvv -oG target.log 10.114.132.168
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.132.168 ()	Status: Up
Host: 10.114.132.168 ()	Ports: 22/open/tcp//ssh///, 80/open/tcp//http///
# Nmap done at Mon Nov 30 12:51:49 2026 -- 1 IP address (1 host up) scanned in 14.54 seconds
```

```shell
nmap -p 22,80 -sV -sC -oN openPorts.log 10.114.132.168
```

```log
# Nmap 7.95 scan initiated Mon Nov 30 13:13:37 2026 as: nmap -p 22,80 -sV -sC -oN openPorts.log 10.114.132.168
Nmap scan report for archangel.thm (10.114.132.168)
Host is up (0.094s latency).

PORT   STATE SERVICE VERSION
22/tcp open  ssh     OpenSSH 7.6p1 Ubuntu 4ubuntu0.3 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   2048 9f:1d:2c:9d:6c:a4:0e:46:40:50:6f:ed:cf:1c:f3:8c (RSA)
|   256 63:73:27:c7:61:04:25:6a:08:70:7a:36:b2:f2:84:0d (ECDSA)
|_  256 b6:4e:d2:9c:37:85:d6:76:53:e8:c4:e0:48:1c:ae:6c (ED25519)
80/tcp open  http    Apache httpd 2.4.29 ((Ubuntu))
|_http-title: Wavefire
|_http-server-header: Apache/2.4.29 (Ubuntu)
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Mon Nov 30 13:13:47 2026 -- 1 IP address (1 host up) scanned in 10.02 seconds
```

<br>

### Reconocimiento Web

Encontramos por el puerto 80 - Protocolo HTTP, una página de inicio sobre una organización llamada "MafiaLive". El servidor está gestionado por `Apache`. En el código fuente podemos ver algunas rutas como `/layout/` y `/pages/`. Sin embargo hay algo que llama mucho la atención y es que en el banner del inicio podemos ver algo de información y el correo electrónico pertenece a un dominio diferente del actual.

> [!NOTE]
> Suponiendo que hayas incluido el nombre de la máquina en `/etc/hosts` o uses la IP de la máquina

<br>

Así que agregamos `mafialive.thm` al resolver (`/etc/hosts`) de nuestra máquina atacante e ingresamos. Encontraremos un mensaje que está "Bajo desarrollo" y el primer flag 'flag 1'. Hasta ahora ya tenemos dos de las respuestas

> [!TIP]
> Respuesta 1: 'mafialive.thm'; Respuesta 2: 'flag 1'

<br>

<div align="center">
    <img src="./assets/archangel_homepage.png">
    <br>
    <em>Homepage con dominio</em>
    <br><br>
    <img src="./assets/flag_2.png">
    <br>
    <em>Segunda respuesta</em>
</div>

<br><br>

Al hacer enumeración de rutas con `ffuf` podemos encontrar el archivo `robots.txt` y la página en desarrollo la cual a su vez es la **Respuesta 3**: 'test.php'. Entramos a la ruta y se supone que este documento no debería estar desplegado, sin embargo tiene un botón que escribe en el documento "_Control is an ilusion_" y además agrega un parámetro `?view=` a la URL, inicialmente está llamando a algún documento en conjunto en el directorio del servidor lo que tiene inclusión para un **LFI** (_Local File Inclusion_).

> [!IMPORTANT]
> En este punto hago enumeración con extensiones `.php` porque ya sé que el servidor está gestionado por `Apache Server`

<div align="center">
    <img src="./assets/ffuf_scan.png">
    <br>
    <em>Escaneo con <code>ffuf</code></em>
    <br><br>
    <img src="./assets/robots_txt.png">
    <br>
    <em>robots.txt</em>
    <br><br>
    <img src="./assets/test_page.png">
    <br>
    <em>Parámetro <code>view</code></em>
</div>

<br><br>

Si intentamos llamar sin filtros cualquier archivo del sistema nos dirá que no está permitido "Sorry, that's not allowed", así que mejor usar el filtro `php://filter/convert.base64-encode/resource=[file]`, si solicitamos archivos en el sistema seguirá diciendo el mismo mensaje que no está permitido, pero si solicitamos el mismo script `test.php` obtendremos buenos resultados y la **Respuesta 4** con el 'flag 2'.

<div align="center">
    <img src="./assets/test_php_flag.png">
    <br>
    <em>Respuesta 4, flag en código fuente de <code>test.php</code></em>
</div>

<br><br>

Ahora que sabemos que los filtros son `../..` y que debe estar en la ruta `/var/www/html/development_testing` podemos hacer el **LFI** con la sintaxis `..//..//` al final de la ruta:

<div align="center">
    <img src="./assets/lfi_bypass.png">
    <br>
    <em>Archivo <code>/etc/passwd</code> a través de <strong>LFI</strong></em>
</div>

<br><br>

Sin embargo a través de **LFI** no encontraremos algún archivo útil salvo por el archivo `/var/log/apache2/access.log` con el cual podremos hacer **Log Poisoning** aprovechando que acepta que en `robots.txt` existe la directiva `User-agent: *`, debemos mandar código PHP en el Header **User-Agent** y ejecutará nuestro comando. Obtenemos una Shell Reverse

> [!TIP]
> https://www.hackingarticles.in/apache-log-poisoning-through-lfi/
>
> [Puedes usar este script](./assets/log_poisoning.sh)
>
> https://www.revshells.com/

Foto: access_log_file; log_poisoning_script; rev_shell

### Shell con archangel

Nos dirigimos la directorio del usuario **archangel** y conseguimos el flag 'user.txt'. Si revisamos el archivo `/etc/crontab` encontraremos que se está ejecutando el script `/opt/helloworld.sh` cada 1 minuto, sin embargo cuando leemos el script podemos notar que no hace mayor cosa que escribir "Hello World" en un archivo de backup, sin embargo lo que nos interesa son los permisos del script en cuestion ya que están ampliamente abiertos, teniendo permisos de escritura asignados para otros, así que podemos aprovechar esto para meter una Shell Reverse en este script e ingresar como **archangel**

<div align="center">
    <img src="./assets/user_flag_1.png">
    <br>
    <em>Flag 'user.txt'</em>
    <br><br>
    <img src="./assets/crontab_script.png">
    <br>
    <em>Script en <code>/etc/crontab</code></em>
    <br><br>
    <img src="./assets/script_perms.png">
    <br>
    <em>Permisos del script y el directorio que lo contiene</em>
    <br><br>
    <img src="./assets/archangel_shell.png">
    <br>
    <em>Movimiento lateral al usuario <strong>archangel</strong></em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Ahora que hemos ingresado como **archangel**, podemos ir al directorio `~/secret/` y encontraremos el flag 'user2.txt'. Adicional en este directorio se encuentra un binario llamado `backup` el cual si analizamos con `strings` veremos que hace una copia del directorio `/home/user/archangel/myfiles/*` `/opt/backupfiles`, sin embargo también podemos apreciar dos cosas: La primera está asignando el bit SUID, la segunda que está llamando `cp` sin su ruta absoluta, lo que podría conducir en un **Path Hijacking**.

> [!NOTE]
> Personalmente me gusta crear persistencia por el protocolo SSH

<br>

<div align="center">
    <img src="./assets/user_flag_2.png">
    <br>
    <em>Flag 'user2.txt'</em>
    <br><br>
    <img src="./assets/backup_bin.png">
    <br>
    <em><code>strings</code> sobre el binario <strong>backup</strong></em>
    <br><br>
    <img src="./assets/ghidra_analisys.png">
    <br>
    <em>Análisis con <code>ghidra</code></em>
    <br><br>
</div>

<br><br>

Así que el binario en cuestión no está llamando a `cp` desde su ruta absoluta, lo que haremos será un pequeño script de `bash` llamado `cp` donde asignemos el bit SUID a `/bin/bash` y luego lo llamaremos mantieniendo los permisos, escalamos privilegios y obtenemos el flag 'root.txt'

<div align="center">
    <img src="./assets/root_flag.png">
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