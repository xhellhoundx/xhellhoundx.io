<div align="center">
    <img src="./assets/cyborg_icon.jpeg" width="400" height="400">
</div>

<div align="center">

# Cyborg <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CWE-200: Exposure of Sensitive Information to an Unauthorized Actor**, **CWE-552: Files or Directories Accessible to External Parties**, **vuln3**, **CWE-328: Use of Weak Hash**, **CWE-78: Improper Neutralization of Special Elements used in an OS Command**, **CWE-250: Execution with Unnecessary Privileges**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con alex](#shell-con-alex)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)
- [Parte 5](#parte-5)
- [Parte N](#parte-n)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -vvv 10.114.154.175 -oG target.log
```

```log
# Nmap 7.95 scan initiated Sun Nov 29 20:00:42 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -vvv -oG target.log 10.114.154.175
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.154.175 ()	Status: Up
Host: 10.114.154.175 ()	Ports: 22/open/tcp//ssh///, 80/open/tcp//http///
# Nmap done at Sun Nov 29 20:00:59 2026 -- 1 IP address (1 host up) scanned in 16.81 seconds
```

```shell
nmap -p 22,80 -sV -sC -oN 10.114.154.175 openPorts.log
```

```log
# Nmap 7.95 scan initiated Sun Nov 29 20:01:36 2026 as: nmap -p 22,80 -sV -sC -oN openPorts.log 10.114.154.175
Nmap scan report for cyborg.thm (10.114.154.175)
Host is up (0.093s latency).

PORT   STATE SERVICE VERSION
22/tcp open  ssh     OpenSSH 7.2p2 Ubuntu 4ubuntu2.10 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   2048 db:b2:70:f3:07:ac:32:00:3f:81:b8:d0:3a:89:f3:65 (RSA)
|   256 68:e6:85:2f:69:65:5b:e7:c6:31:2c:8e:41:67:d7:ba (ECDSA)
|_  256 56:2c:79:92:ca:23:c3:91:49:35:fa:dd:69:7c:ca:ab (ED25519)
80/tcp open  http    Apache httpd 2.4.18 ((Ubuntu))
|_http-server-header: Apache/2.4.18 (Ubuntu)
|_http-title: Apache2 Ubuntu Default Page: It works
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Sun Nov 29 20:01:46 2026 -- 1 IP address (1 host up) scanned in 9.58 seconds
```

<br><br>

### Investigando servicio web

Por el puerto 80 - Servicio HTTP encontraremos la página de inicio de Apache, así que hacemos fuzzing por rutas existentes y encontramos dos adicionales: 

<div align="center">
    <img src="./assets/apache_homepage.png">
    <br>
    <em>Página de inicio de Apache</em>
    <br><br>
    <img src="./assets/fuzzing_routes.png">
    <br>
    <em>Descubriendo rutas alternas</em>
</div>

<br><br>

Si nos vamos a la ruta `/admin/` veremos que pocos enlaces funcionarán, sin embargo en el Navbar encontraremos la pestaña "Archive > Download", descargaremos el `archive.tar` y lo descomprimimos, tiene algunos directorios

<div align="center">
    <img src="./assets/archive_decompress.png">
    <br>
    <em>Directorio comprimido en <code>archive.tar</code></em>
    <br><br>
</div>

<br><br>

En los directorios anidados que acabamos de extraer encontraremos el archivo `README` que contiene el enlace a la documentación de `Borg`. Habría que descargar el binario de `BorgBackup` y luego hacer `borg info [dir]` sobre el directorio `/final_archive/` encontrado en la descompresión, eso solicitará un "**Passphrase**". Para encontrar dicho "**Passphrase**" debemos ir al archivo en la ruta `/etc/squid/passwd` encontraremos una credencial llamada "**music_archive**" que tiene una contraseña encriptada en formato `md5-cryptd`, la desencriptamos con `john` y podemos acceder al repositorio.

<div align="center">
    <img src="./assets/borg_pass_req.png">
    <br>
    <em>Solicita el passphrase</em>
    <br><br>
    <img src="./assets/hash_squid.png">
    <br>
    <em>Hash encontrado en <code>http://cyborg.thm/etc/squid/passwd</code></em>
    <br><br>
    <img src="./assets/hash_crack.png">
    <br>
    <em>Hash crackeado</em>
    <br><br>
    <img src="./assets/borg_list.png">
    <br>
    <em>Listando el repositorio con <code>borg</code></em>
</div>

<br><br>

Una vez teniendo todo listo podemos extraer el contenido `music_archive` del repo y se agregará un directorio llamado `alex` en `./home/alex`, parece ser el directorio personal del usuario en el SO objetivo. Encontraremos dos archivos en los directorios `Desktop/` y `Documents/` en el cuál uno tiene las credenciales del usuario **alex**

> [!TIP]
> `borg extract /path/to/repo::FILE`

<br>

<div align="center">
    <img src="./assets/borg_extract_file.png">
    <br>
    <em>Extrayendo el contenido</em>
    <br><br>
    <img src="./assets/file_extracted_alex.png">
    <br>
    <em>Listando contenido en <code>./home/alex/</code></em>
    <br><br>
    <img src="./assets/files_directories.png">
    <br>
    <em>Notas encontradas en los directorios <code>Desktop/</code> y <code>Documents/</code></em>
    <br><br>
    <img src="./assets/alex_credentials.png">
    <br>
    <em>Credenciales del usuario <strong>alex</strong></em>
</div>

<br><br>

### Shell con alex

Con esas credenciales logramos entrar por el puerto 22 - Servicio SSH con el usuario **alex** y encontramos el primer flag 'user.txt'

<div align="center">
    <img src="./assets/ssh_flag1.png">
    <br>
    <em>Ingresando por servicio <strong>SSH</strong> y obteniendo flag 'user.txt'</em>
</div>

<br><br>

Si listamos los permisos del usuario veremos que hay un script en `/etc/mp3backups/backup.sh` el cual podemos ejecutar como **root**

> [!NOTE]
> [Puedes leer el script aquí](./assets/backup.sh)

<div align="center">
    <img src="./assets/sudo_perms.png">
    <br>
    <em>Permisos de sudo del usuario <strong>alex</strong></em>
</div>

<br><br>

Las partes que nos interesan son:

```bash
while getopts c: flag
do
        case "${flag}" in 
                c) command=${OPTARG};;
        esac
done

# ...

cmd=$($command)
echo $cmd
```
<br><br>

### Shell con root - escalada de privilegios

Entonces lo que tendríamos que pasar es un comando para ejecutar en el parámetro '-c', asignaremos el bit **SUID** a `/bin/bash` y lo ejecutamos con el parámetro `-p` para mantener privilegios. Seremos root y obtendremos el flag

> [!TIP]
> `chmod u+s /bin/bash`
> 
> `/bin/bash -p`

<div align="center">
    <img src="./assets/bit_suid.png">
    <br>
    <em>Permisos de sudo del usuario <strong>alex</strong></em>
    <br><br>
    <img src="./assets/root_flag.png">
    <br>
    <em>Flag 'root.txt'</em>
</div>

<br><br>

Foto: bit_suid; root_flag
---

<div align="center">

**HellHound DevSecOps**<br>
*Ciberseguridad, Análisis de Sistemas & Reports*

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/xhellhoundx/)
[![YouTube](https://img.shields.io/badge/YouTube-FF0000?style=flat&logo=youtube&logoColor=white)](https://www.youtube.com/@H3llH0undDSO)
[![X](https://img.shields.io/badge/X-000000?style=flat&logo=x&logoColor=white)](https://x.com/hellhoundso)

</div>