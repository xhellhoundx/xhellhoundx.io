<div align="center">
    <img src="./assets/soupedecode_icon.png" width="400" height="400">
</div>

<div align="center">

# Soupedecode 01 <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**vuln1**, **vuln2**, **vuln3**, **vulnN**, **tool1**, **tool2**, **toolN**, **xN**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Listando usuarios](#listando-usuarios)
- [Primer flag y Kerberoasting](#primer-flag-y-kerberoasting)
- [Root flag y BruteForce a SMB](#root-flag-y-bruteforce-a-smb)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log 10.113.168.228
```

```log
# Nmap 7.95 scan initiated Tue Dec 15 11:19:51 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log 10.113.168.228
Host: 10.113.168.228 ()	Status: Up
Host: 10.113.168.228 ()	Ports: 53/open/tcp//domain///, 88/open/tcp//kerberos-sec///, 135/open/tcp//msrpc///, 139/open/tcp//netbios-ssn///, 445/open/tcp//microsoft-ds///, 464/open/tcp//kpasswd5///, 3389/open/tcp//ms-wbt-server///, 49732/open/tcp/////	Ignored State: filtered (65527)
# Nmap done at Tue Dec 15 11:20:33 2026 -- 1 IP address (1 host up) scanned in 41.59 seconds
```

```shell
nmap -p53,88,135,139,445,464,3389,49732 -sV -sC -oN openPorts.log 10.113.168.228
```

```log
# Nmap 7.95 scan initiated Tue Dec 15 11:21:24 2026 as: nmap -p53,88,135,139,445,464,3389,49732 -sV -sC -oN openPorts.log 10.113.168.228
Nmap scan report for soup.thm (10.113.168.228)
Host is up (0.10s latency).

PORT      STATE SERVICE       VERSION
53/tcp    open  domain        Simple DNS Plus
88/tcp    open  kerberos-sec  Microsoft Windows Kerberos (server time: 2026-12-15 10:21:30Z)
135/tcp   open  msrpc         Microsoft Windows RPC
139/tcp   open  netbios-ssn   Microsoft Windows netbios-ssn
445/tcp   open  microsoft-ds?
464/tcp   open  kpasswd5?
3389/tcp  open  ms-wbt-server Microsoft Terminal Services
| ssl-cert: Subject: commonName=DC01.SOUPEDECODE.LOCAL
| Not valid before: 2026-12-14T10:18:23
|_Not valid after:  2027-06-15T10:18:23
| rdp-ntlm-info: 
|   Target_Name: SOUPEDECODE
|   NetBIOS_Domain_Name: SOUPEDECODE
|   NetBIOS_Computer_Name: DC01
|   DNS_Domain_Name: SOUPEDECODE.LOCAL
|   DNS_Computer_Name: DC01.SOUPEDECODE.LOCAL
|   Product_Version: 10.0.20348
|_  System_Time: 2026-12-15T10:22:20+00:00
|_ssl-date: 2026-12-15T10:23:00+00:00; 0s from scanner time.
49732/tcp open  msrpc         Microsoft Windows RPC
Service Info: OS: Windows; CPE: cpe:/o:microsoft:windows

Host script results:
| smb2-security-mode: 
|   3:1:1: 
|_    Message signing enabled and required
| smb2-time: 
|   date: 2026-12-15T10:22:21
|_  start_date: N/A

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Tue Dec 15 11:23:00 2026 -- 1 IP address (1 host up) scanned in 96.45 seconds
```

<br>

### Listando usuarios

Ya que el escaneo con `nmap` ha dado buenos resultados, debemos agregar la DNS y el nombre de la máquina (si queremos) en nuestro `/etc/hosts`. Para poder enumerar tranquilamente.

> [!TIP]
> DC01.SOUPEDECODE.LOCAL
>
> SOUPEDECODE.LOCAL

Enumeramos el servicio SMB con `netexec`: 

```bash
nxc smb SOUPEDECODE.LOCAL -u 'guest' -p '' --shares
```

<div align="center">
    <img src="./assets/smb_enum.png">
    <br>
    <em></em>
</div>

<br><br>

> [!NOTE]
> Si enumeramos con otro usuario (como `anonymous`) Nos dirá inmediatamente usar `Guest`
>
> `SMB           10.113.168.228  445    DC01             [+] SOUPEDECODE.LOCAL\anonymous: (Guest)`

Ya que podemos ver todos los recursos y el `IPC$` está en modo **READ** (algo normal en servicio SMB), podemos listar los usuarios con el parámetro `--rid-brute NUM` de `nxc`, en este caso guardaré la salida para revisarla posteriormente. Limpiamos un poco la lista para hacer Fuerza Bruta (_BruteForce_) y luego ejecutamos `nxc` para obtener el usuario correcto. Encontraremos el usuario y podremos listar los permisos para este mismo

<div align="center">
    <img src="./assets/smb_rid_users.png">
    <br>
    <em>Listamos usuarios para el servicio SMB</em>
    <br><br>
    <img src="./assets/clean_list.png">
    <br>
    <em>Limpiamos el listado para obtener solo los nombres de usuarios</em>
    <br><br>
    <img src="./assets/smb_bruteforce.png">
    <br>
    <em>Fuerza bruta (BruteForce) con los usuarios encontrados</em>
    <br><br>
    <img src="./assets/user_permissions.png">
    <br>
    <em>Listamos permisos para el usuario encontrado</em>
</div>

<br><br>

### Primer flag y Kerberoasting

Ahora que sabemos que podemos leer el recurso **Users** podemos ingresar con `smbclient` al directorio `/Users/`, encontraremos múltiples rutas de usuarios, si vamos al directorio **\Desktop** del usuario en cuestión encontraremos el primer flag 'user.txt'

<div align="center">
    <img src="./assets/users_dir.png">
    <br>
    <em>Listamos usuarios para el servicio SMB</em>
    <br><br>
    <img src="./assets/user_flag.png">
    <br>
    <em>Limpiamos el listado para obtener solo los nombres de usuarios</em>
</div>

<br><br>

Ahora tenemos que encontrar el TGS de los servicios en Kerberos. En principio los listamos y posteriormente obtenemos los **Ticket Granting Service**, una vez obtenidos los crackeamos con `john` ...

<div align="center">
    <img src="./assets/kerberos_services_spn.png">
    <br>
    <em>Listamos los servicios de Kerberos</em>
    <br><br>
    <img src="./assets/kerberos_services_tgs.png">
    <br>
    <em>Extraemos los TGS</em>
    <br><br>
    <img src="./assets/spn_cracked.png">
    <br>
    <em>Cracking con <code>john</code></em>
</div>

<br><br>

### Root flag y BruteForce a SMB

Ahora que tenemos la contraseña, tomaremos los usuarios de listar el servicio Kerberos para ver cuál podría funcionar para entrar en el recurso **Backup** de SMB. Una vez que lo encontramos, entramos al servicio y obtendremos un archivo `backup_extract.txt`, lo descargamos a nuestra máquina atacante y podemos ver que es un SAM Dump de Windows (pwdump), así que extraemos los usuarios y los hashes en archivos separados para hacer de nuevo un **BruteForce Attack** por el servicio **SMB**

<div align="center">
    <img src="./assets/backup_users.png">
    <br>
    <em>Extrayendo usuarios de SMB</em>
    <br><br>
    <img src="./assets/smb_backup_user.png">
    <br>
    <em>Descubriendo usuario con Fuerza Bruta y la contraseña encontrada</em>
    <br><br>
    <img src="./assets/user_read_permission.png">
    <br>
    <em>Leyendo permisos del usuario</em>
    <br><br>
    <img src="./assets/backup_extract.png">
    <br>
    <em>Extrayendo el archivo <code>backup_extract.txt</code></em>
    <br><br>
    <img src="./assets/users_hashes_extract.png">
    <br>
    <em>Extrayendo usuarios y hashes del <strong>SAM Dump</strong></em>
    <br><br>
    <img src="./assets/sam_bruteforce.png">
    <br>
    <em>Extrayendo usuarios y hashes del <strong>SAM Dump</strong></em>
</div>

<br><br>

```
WebServer$:2119:aad3b435b51404eeaad3b435b51404ee:c47b45f5d4df5a494bd19f13e14f7902:::
DatabaseServer$:2120:aad3b435b51404eeaad3b435b51404ee:406b424c7b483a42458bf6f545c936f7:::
CitrixServer$:2122:aad3b435b51404eeaad3b435b51404ee:48fc7eca9af236d7849273990f6c5117:::
REDACTED$:2065:aad3b435b51404eeaad3b435b51404ee:REDACTED:::
MailServer$:2124:aad3b435b51404eeaad3b435b51404ee:46a4655f18def136b3bfab7b0b4e70e3:::
BackupServer$:2125:aad3b435b51404eeaad3b435b51404ee:46a4655f18def136b3bfab7b0b4e70e3:::
ApplicationServer$:2126:aad3b435b51404eeaad3b435b51404ee:8cd90ac6cba6dde9d8038b068c17e9f5:::
PrintServer$:2127:aad3b435b51404eeaad3b435b51404ee:b8a38c432ac59ed00b2a373f4f050d28:::
ProxyServer$:2128:aad3b435b51404eeaad3b435b51404ee:4e3f0bb3e5b6e3e662611b1a87988881:::
MonitoringServer$:2129:aad3b435b51404eeaad3b435b51404ee:48fc7eca9af236d7849273990f6c5117:::
```

Ahora si listamos los permisos que tiene este usuario en el servicio **SMB** veremos que tiene permisos de administrador local, así que podemos conectarnos con `smbclient.py` y podremos ingresar al recurso **C$** vamos hasta el directorio `/Users/Administrator/Desktop` y obtendremos el flag 'root.txt'

<div align="center">
    <img src="./assets/c_resource.png">
    <br>
    <em>Descubriendo usuario con Fuerza Bruta y la contraseña encontrada</em>
    <br><br>
    <img src="./assets/root_flag.png">
    <br>
    <em>Leyendo permisos del usuario</em>
</div>

<br><br>
Foto: smb_admin; c_resource; root_flag

---

<div align="center">

**HellHound DevSecOps**<br>
*Ciberseguridad, Análisis de Sistemas & Reports*

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/xhellhoundx/)
[![YouTube](https://img.shields.io/badge/YouTube-FF0000?style=flat&logo=youtube&logoColor=white)](https://www.youtube.com/@H3llH0undDSO)
[![X](https://img.shields.io/badge/X-000000?style=flat&logo=x&logoColor=white)](https://x.com/hellhoundso)

</div>