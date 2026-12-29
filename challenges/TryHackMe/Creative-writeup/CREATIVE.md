<div align="center">
    <img src="./assets/creative_icon.png" width="400" height="400">
</div>

<div align="center">

# Creative <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**Server Side Request Forgery - SSRF**, **Dynamic Linker Hijacking**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con saad](#shell-con-saad)
- [Shell con root - Escalada de privilegios](#shell-con-root---escalada-de-privilegios)

### Escaneos

```shell
nmap -p- -sS --open --min-rate 5000 -Pn -n -vvv -oG target.log 10.112.148.151
```

```log
# Nmap 7.95 scan initiated Tue Dec 22 16:49:23 2026 as: nmap -p- -sS --open --min-rate 5000 -Pn -n -vvv -oG target.log 10.112.148.151
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.112.148.151 ()	Status: Up
Host: 10.112.148.151 ()	Ports: 22/open/tcp//ssh///, 80/open/tcp//http///	Ignored State: filtered (65533)
# Nmap done at Tue Dec 22 16:49:50 2026 -- 1 IP address (1 host up) scanned in 26.66 seconds
```

```shell
nmap -p22,80 -sV -sC -oN openPorts.log -vvv 10.112.148.151
```

```log
# Nmap 7.95 scan initiated Tue Dec 22 16:24:58 2026 as: nmap -p22,80 -sV -sC -oN openPorts.log -vvv 10.112.148.151
Nmap scan report for creative.thm (10.112.148.151)
Host is up, received echo-reply ttl 62 (0.089s latency).
Scanned at 2026-12-22 16:24:59 EST for 12s

PORT   STATE SERVICE REASON         VERSION
22/tcp open  ssh     syn-ack ttl 62 OpenSSH 8.2p1 Ubuntu 4ubuntu0.11 (Ubuntu Linux; protocol 2.0)
| ssh-hostkey: 
|   3072 8d:b4:59:4d:63:1e:51:33:90:6c:58:6d:df:ce:53:0d (RSA)
| ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCzKHQhNWHq+NUEqAOiuxar1NZFuAIhIKuiaRSGjUPJ8L+PbC/4QEY+0+Sv4iMHMNnz5TnXFYBnxI/RCTFqfze3AgLjl6/Pc+dUx5gE+pyENZnTg5eB9lHqMS9UfcGr7hqvVON+Q0s5Mhvfdhp7D4+GyhCkHARAf6EmG4Y8V6PLy9dZZR6uiKTeklnQvdHs9O1HLLW9/3DLVLZWyXONzJdrDaOmuaV/gMdMkByVasLOzSAptVc/mRRTl1P+Bo27NopLTtnPny0aB37Su+G8YBZ77FsPRBVkajc0xgm11noUJHr5MSkICG6tJaAeYDaQ+k6XSWDK0A1fVvCZNAC6DfdNgu8CCQJOvpaCOlMYUTCSEvbXBZky7MtVC/sOhLJ24EGRA9heBoLsffWmfvqt6PzTs6qNvq/jEe4uN5s2zcj2hpEuKrymJVJTT6CNijXFKF6IGkgaxV22PirTxZVHB76y+iqxq5mmOd/PEsfgc07bMr601rxIBygSW6sQlJl/GqE=
|   256 2d:ad:4f:7c:48:b7:21:e8:c0:22:8d:f0:9a:45:4f:1f (ECDSA)
| ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBL4B5vGJ72VMmUCwQ0dKgDNnafEeFD/CJWmYflhJ/xila9f6TjK4akxzNS1C6JhVRQdkXHLi6BLS9I4camjrbPs=
|   256 48:2b:9a:2a:f7:82:95:13:5a:8f:08:ac:f7:ca:04:ca (ED25519)
|_ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILVeBBGYlILbXU3DDGnoFV9iLSURPm5TF8bXXrWDPrit
80/tcp open  http    syn-ack ttl 62 nginx 1.18.0 (Ubuntu)
| http-methods: 
|_  Supported Methods: GET HEAD
|_http-title: Creative Studio | Free Bootstrap 4.3.x template
|_http-server-header: nginx/1.18.0 (Ubuntu)
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Read data files from: /usr/bin/../share/nmap
Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
# Nmap done at Tue Dec 22 16:25:11 2026 -- 1 IP address (1 host up) scanned in 12.20 seconds
```

### Investigando servicio web

Según entramos encontraremos una página de presentación de un servicio (no tiene un concepto) y podemos ver un navbar que apunta a varias secciones de la página, adicional un botón en el mismo navbar que carga el archivo `/components.html`, por el momento lo único seguro es que estamos tras un Ubuntu por los headers de respuesta de la URL (pueden verlos con `nmap`, `curl`, el navegador, etc). Sin embargo, si revisamos el código fuente y vemos las rutas, archivos CSS y las referencias que estos contienen, podemos ver que estamos ante una plantilla de "Creative Studio", podrán verlo con procesición en los footer del homepage y de la ruta `components.html`.

> [!NOTE]
> A la fecha de Diciembre 2026, lamentablemente, no funciona la página web de Creative Studio
> 
> Procedemos a realizar la intrusión con documentación registrada en la web

<br>

<div align="center">
    <img src="./assets/homepage.png">
    <br>
    <em>Página de inicio - Homepage</em>
    <br><br>
    <img src="./assets/footer_components.png">
    <br>
    <em>Footer - Copyright</em>
</div>

<br><br>

Tras realizar múltiples escaneos podremos comprobar que hay un subdominio `beta` respondiendo a la misma IP, en mi caso decido anexarlo en el resolver de mi máquina atacante y accedemos, encontraremos un "**Beta URL Tester**", intento hacer una solicitud hacia mi máquina atacante con un "Simple Server" y la recibo con éxito.

<div align="center">
    <img src="./assets/fuzz_subdo.png">
    <br>
    <em>Fuzzing de subdominios</em>
    <br><br>
    <img src="./assets/beta_homepage.png">
    <br>
    <em>Subdomain Beta - Homepage</em>
    <br><br>
    <img src="./assets/req_recv.png">
    <br>
    <em>Solicitud recibida</em>
    <br><br>
    <img src="./assets/req_send.png">
    <br>
    <em>Solicitud Enviada</em>
</div>

<br><br>

En este punto puedo pensar solamente que aunque intente poner un archivo con payload malicioso dentro no serviría de nada ya que no tendría forma de ejecutarlo, pero no es lo mismo si solicito rutas o puertos internos, así que hago otro escaneo con `ffuf` pasando un listado de puertos con la IP loopback, veremos que el puerto `1337` está abierto internamente, cuando intentamos acceder desde la misma web, veremos un sistema de archivos, así que pueden usar [este script](./assets/ssrf.sh) para facilitar las cosas en la búsqueda de archivos.

> [!TIP]
> Script para **SSRF** [aquí](./assets/ssrf.sh)

<br>

<div align="center">
    <img src="./assets/internals_ports_scan.png">
    <br>
    <em>Escaneo de puertos</em>
    <br><br>
    <img src="./assets/1337_filesystem.png">
    <br>
    <em>Sistema de archivos (File System) en puerto <code>1337</code></em>
    <br><br>
    <img src="./assets/filesystem_navigation.png">
    <br>
    <em>Navegación en el sistema de archivos en el puerto <code>1337</code></em>
</div>

<br><br>

### Shell con saad

Ahora que podemos navegar un poco entre el sistema, vamos al directorio del usuario **saad** y obtenemos el primer flag 'user.txt', con la misma herramienta aprovecharemos y miraremos en el directorio del usuario **saad**, encontramos y extraemos la llave privada `id_rsa` del usuario e ingresamos por el puerto `22/SSH`, sin embargo notaremos que nos solicita contraseña incluso teniendo la llave privada, así que la podemos crackear con `ssh2john`. Una vez crackeada podemos ingresar

<div align="center">
    <img src="./assets/first_flag.png">
    <br>
    <em>Primer flag 'user.txt'</em>
    <br><br>
    <img src="./assets/rsa_saad.png">
    <br>
    <em>Llave <code>id_rsa</code></em>
    <br><br>
    <img src="./assets/key_req.png">
    <br>
    <em>Solicita contraseña para ingreso</em>
    <br><br>
    <img src="./assets/key_cracked.png">
    <br>
    <em>Contraseña de acceso</em>
    <br><br>
    <img src="./assets/saad_access.png">
    <br>
    <em>Ingreso con usuario <strong>saad</strong></em>
</div>

<br><br>

### Shell con root - Escalada de privilegios

Dentro, podemos mirar el archivo `.bash_history` y encontraremos la contraseña en texto plano del usuario **saad** así que la tomamos y vemos que puede ejecutar con `sudo` el comando `ping` el cual, honestamente, no tiene vulnerabilidad alguna, sin embargo podemos notar que conserva la variable `LD_PRELOAD`, así que podemos escribir un programa bastante simple con `C` que podrás encontrar [en este archivo](./assets/evil.c), simplemente tendremos que compilarlo con `gcc -fPIC -shared -nostartfiles`, podremos escalar privilegios ejecutándolo como:

```bash
sudo LD_PRELOAD=/tmp/evil.so ping X.X.X.X
```

> [!TIP]
> Un poco de teoría:
>
> [LD_PRELOAD](https://abhijit-pal.medium.com/ld-preload-in-linux-a-powerful-tool-for-dynamic-library-interception-7f681d0b6556)
>
> [Privilege Escalation](https://dev.to/devon_argent_f9a11303298a/day-13-mastering-ldpreload-privilege-escalation-2gmp)
>
> Puedes usar [este payload](./assets/evil.c) y compilarlo en la máquina víctima.

<div align="center">
    <img src="./assets/bash_history_file.png">
    <br>
    <em></em>
    <br><br>
    <img src="./assets/sudoers_perms.png">
    <br>
    <em>Llave <code>id_rsa</code></em>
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