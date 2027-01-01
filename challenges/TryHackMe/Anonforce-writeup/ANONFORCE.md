<div align="center">
    <img src="./assets/anonforce_icon.png" width="400" height="400">
</div>

<div align="center">

# Anonforce <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CWE-521: Weak Password Requirements**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio FTP](#investigando-servicio-ftp)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -v -oG openPorts.log 10.114.189.117
```

```log
# Nmap 7.95 scan initiated Fri Jan  1 13:12:03 2027 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -v -oG openPorts.log 10.114.189.117
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.189.117 ()	Status: Up
Host: 10.114.189.117 ()	Ports: 21/open/tcp//ftp///, 22/open/tcp//ssh///	Ignored State: closed (65533)
# Nmap done at Fri Jan  1 13:12:17 2027 -- 1 IP address (1 host up) scanned in 13.75 seconds
```

```shell
nmap -p21,22 -sV -sC -v -oN target.log 10.114.189.117
```

```log
# Nmap 7.95 scan initiated Fri Jan  1 13:12:40 2027 as: nmap -p21,22 -sV -sC -v -oN target.log 10.114.189.117
Nmap scan report for anonforce.thm (10.114.189.117)
Host is up (0.077s latency).

PORT   STATE SERVICE VERSION
21/tcp open  ftp     vsftpd 3.0.3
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
|      At session startup, client count was 2
|      vsFTPd 3.0.3 - secure, fast, stable
|_End of status
| ftp-anon: Anonymous FTP login allowed (FTP code 230)
| drwxr-xr-x    2 0        0            4096 Aug 11  2019 bin
| drwxr-xr-x    3 0        0            4096 Aug 11  2019 boot
| drwxr-xr-x   17 0        0            3700 Jan 01 10:08 dev
| drwxr-xr-x   85 0        0            4096 Aug 13  2019 etc
| drwxr-xr-x    3 0        0            4096 Aug 11  2019 home
| lrwxrwxrwx    1 0        0              33 Aug 11  2019 initrd.img -> boot/initrd.img-4.4.0-157-generic
| lrwxrwxrwx    1 0        0              33 Aug 11  2019 initrd.img.old -> boot/initrd.img-4.4.0-142-generic
| drwxr-xr-x   19 0        0            4096 Aug 11  2019 lib
| drwxr-xr-x    2 0        0            4096 Aug 11  2019 lib64
| drwx------    2 0        0           16384 Aug 11  2019 lost+found
| drwxr-xr-x    4 0        0            4096 Aug 11  2019 media
| drwxr-xr-x    2 0        0            4096 Feb 26  2019 mnt
| drwxrwxrwx    2 1000     1000         4096 Aug 11  2019 notread [NSE: writeable]
| drwxr-xr-x    2 0        0            4096 Aug 11  2019 opt
| dr-xr-xr-x   94 0        0               0 Jan 01 10:08 proc
| drwx------    3 0        0            4096 Aug 11  2019 root
| drwxr-xr-x   18 0        0             540 Jan 01 10:08 run
| drwxr-xr-x    2 0        0           12288 Aug 11  2019 sbin
| drwxr-xr-x    3 0        0            4096 Aug 11  2019 srv
| dr-xr-xr-x   13 0        0               0 Jan 01 10:08 sys
| drwxrwxrwt    9 0        0            4096 Jan 01 10:08 tmp [NSE: writeable]
| drwxr-xr-x   10 0        0            4096 Aug 11  2019 usr
| drwxr-xr-x   11 0        0            4096 Aug 11  2019 var
| lrwxrwxrwx    1 0        0              30 Aug 11  2019 vmlinuz -> boot/vmlinuz-4.4.0-157-generic
|_lrwxrwxrwx    1 0        0              30 Aug 11  2019 vmlinuz.old -> boot/vmlinuz-4.4.0-142-generic
22/tcp open  ssh     OpenSSH 7.2p2 Ubuntu 4ubuntu2.8 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   2048 8a:f9:48:3e:11:a1:aa:fc:b7:86:71:d0:2a:f6:24:e7 (RSA)
|   256 73:5d:de:9a:88:6e:64:7a:e1:87:ec:65:ae:11:93:e3 (ECDSA)
|_  256 56:f9:9f:24:f1:52:fc:16:b7:7b:a3:e2:4f:17:b4:ea (ED25519)
Service Info: OSs: Unix, Linux; CPE: cpe:/o:linux:linux_kernel

Read data files from: /usr/bin/../share/nmap
Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Fri Jan  1 13:12:43 2027 -- 1 IP address (1 host up) scanned in 3.59 seconds
```

### Investigando servicio FTP

Al no tener servicio web en esta máquina objetivo, ingresaremos como '_anonymous_' por el servicio `21/FTP`, donde veremos en el directorio del usuario `/home/melodias` el primer flag 'user.txt', lo descargamos a nuestra máquina atacante y tendremos el primer flag.

<div align="center">
    <img src="./assets/first_flag.png">
</div>

<br><br>

Posteriormente, podremos ver que en directorio raíz `/` hay un directorio llamado `/notread` si entramos veremos dos archivos: `backup.pgp` y `private.asc`, descargamos ambos a nuestra máquina atacante

<div align="center">
    <img src="./assets/pgp_files.png">
</div>

<br><br>

Ahora para leer el contenido de `backup.pgp` necesitamos la llave privada, y esta última a su vez necesita un passphrase, podremos comprobarlo con `gpg --list-packet <file>`, nótese que `private.asc` dice que tiene un "**S2K**" (_String to Key_) que es el passphrase, para esto usaremos dos comandos: `gpg2john` y luego el mismo `john` para crackear el passphrase

<div align="center">
    <img src="./assets/list_packet_backup.png">
    <br>
    <em>Packet <code>backup.gpg</code></em>
    <br><br>
    <img src="./assets/list_packet_private.png">
    <br>
    <em>Packet <code>backup.asc</code></em>
    <br><br>
    <img src="./assets/crack_private.png">
    <br>
    <em>Crackeando <code>private.asc</code></em>
</div>

<br><br>

Ahora tenemos que importar la llave privada, una vez que la hallamos importado podemos desencriptar el archivo `backup.pgp` que será una copia del archivo `/etc/shadow` de la máquina objetivo, ahora que tenemos las contraseñas cifradas de ambos usuarios: **melodias** y **root** podríamos crackear ambas:

> [!NOTE]
> El usuario **melodias** no me ha dado ninguna contraseña

<div align="center">
    <img src="./assets/import_and_decrypt.png">
    <br>
    <em>Importando llave privada</em>
    <br><br>
    <img src="./assets/root_crypt.png">
    <br>
    <em>Código de <code>hashcat</code> para desencriptar la contraseña</em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Una vez que crackeamos el hash de **root** podemos ingresar por el servicio `22/SSH` y tomar el flag 'root.txt'.

<div align="center">
    <img src="./assets/root_decrypt.png">
    <br>
    <em>Contraseña de <strong>root</strong> desencriptada</em>
    <br><br>
    <img src="./assets/both_flags.png">
    <br>
    <em>Ambos flags encontrados</em>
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