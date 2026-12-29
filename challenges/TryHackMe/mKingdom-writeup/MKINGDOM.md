<div align="center">
    <img src="./assets/mkingdom_icon.png" width="400" height="400">
</div>

<div align="center">

# mKingdom <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**CWE-798: Use of Hard-coded Credentials**, **Remote Code Execution (RCE)**, **nsecure Credential Storage / Security through Obscurity**, **CWE-522: Insufficiently Protected Credentials**, **CWE-656: Reliance on Security Through Obscurity**, **Hosts File Poisoning**, **Local DNS Hijacking**, **CWE-350: Reliance on Reverse DNS Resolution for a Security-Critical Action**, **CWE-494: Download of Code Without Integrity Check**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con www-data y toad](#shell-con-www-data-y-toad)
- [Shell con mario](#shell-con-mario)
- [Shell con root - escalada de privilegios](#shell-con-root---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- -sS --open --min-rate 5000 -Pn -n -v -oG target.log 10.114.160.64
```

```log
# Nmap 7.95 scan initiated Wed Dec 23 11:12:17 2026 as: nmap -p- -sS --open --min-rate 5000 -Pn -n -v -oG target.log 10.114.160.64
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.160.64 ()	Status: Up
Host: 10.114.160.64 ()	Ports: 85/open/tcp//mit-ml-dev///
# Nmap done at Wed Dec 23 11:12:33 2026 -- 1 IP address (1 host up) scanned in 15.89 seconds
```

```shell
nmap -p- -sS --open --min-rate 5000 -Pn -n -v -oG target.log 10.114.160.64
```

```log
# Nmap 7.95 scan initiated Wed Dec 23 11:12:17 2026 as: nmap -p- -sS --open --min-rate 5000 -Pn -n -v -oG target.log 10.114.160.64
# Ports scanned: TCP(65535;1-65535) UDP(0;) SCTP(0;) PROTOCOLS(0;)
Host: 10.114.160.64 ()	Status: Up
Host: 10.114.160.64 ()	Ports: 85/open/tcp//mit-ml-dev///
# Nmap done at Wed Dec 23 11:12:33 2026 -- 1 IP address (1 host up) scanned in 15.89 seconds
```

<br>

### Investigando servicio web

Ya que el escaneo con `nmap` muestra un solo puerto abierto, el `85/HTTP`, entramos y parece que se están burlando de nostros, si hacemos un escaneo con `ffuf` por rutas alternativas encontraremos la ruta `/app`, la cuál tendrá un botón que nos llevará a la verdadera página de inicio "Toad's Website"

<div align="center">
    <img src="./assets/mock_homepage.png">
    <br>
    <em>Página de burla (Bowser)</em>
    <br><br>
    <img src="./assets/app_route.png">
    <br>
    <em>Ruta <code>/app/</code></em>
    <br><br>
    <img src="./assets/toad_website.png">
    <br>
    <em>Toda's website - Homepage</em>
</div>

<br><br>

Si vamos hasta abajo en la "Toad's Website" veremos un enlace donde podemos loguearnos, luego un formulario de entrada, tras buscar un poco en internet por "credenciales por defecto" (_default credencials_) para concrete 5 - 8.5.2, encontré que el usuario por defecto es **admin** así que lo tomé y empecé a probar contraseñas, la contraseña es **password**. Una vez hayamos ingresado podemos optar por el vector de ataque registrado bajo **CVE-2020-24986**

> [!NOTE]
>
> El CMS que está usando este servidor es **Concrete 5 - 8.5.2**
>
> Puedes leer la reproducción de la vulnerabilidad en este [reporte de HackerOne](https://hackerone.com/reports/768322)
>
> He dejado la alternativa de leer la reproducción de la vulnerabilidad para respetar el mérito de la persona que ha descubierto esta vulnerabilidad, se agradece por su esfuerzo

<div align="center">
    <img src="./assets/login_footer.png">
    <br>
    <em>Login en el footer</em>
    <br><br>
    <img src="./assets/login_form.png">
    <br>
    <em>Formulario de Log In</em>
    <br><br>
    <img src="./assets/cms_dashboard.png">
    <br>
    <em>Dashboard Concrete</em>
    <br><br>
    <img src="./assets/allowed_file_types.png">
    <br>
    <em>Dashboard Concrete</em>
    <br><br>
    <img src="./assets/add_php.png">
    <br>
    <em>Agregando extensión <code>.php</code></em>
</div>

<br><br>

### Shell con www-data y toad

Ahora que hemos configurado los permisos de subir archivos `.php` al servidor configuramos nuestro payload tal como lo indica el PoC de HackerOne, subimos el archivo y configuramos nuestro puerto a la escucha con `nc` (netcat), cuando esté configurado podemos hacer click en el enlace donde está cargado el archivo y obtendremos una Shell Reverse; nos dirigimos a la ruta `/var/www/html/app/castle/application/config` y encontraremos el archivo `database.php` y encontraremos las credenciales del usuario **toad**; cambiamos de usuario y hacemos desplazamiento lateral al usuario **toad**

> [!IMPORTANT]
> La Shell de `msfvenom` no es para nada buena, mejor usen la que está en `/usr/share/webshells/php/php-reverse-shell.php` en sistemas Parrot-OS o Kali-Linux
> De lo contrario pueden ir a [Github - PentestMonkey](https://github.com/pentestmonkey/php-reverse-shell/blob/master/php-reverse-shell.php)
>
> Además pueden sanitizar la Shell haciendo los siguientes pasos:

<br>

1. `python3 -c 'import pty; pty.spawn("/bin/bash")'`
2. Ctrl + z
3. En nuestra Shell (_máquina atacante_): `stty raw -echo; fg`
4. Cuando retomen el proceso en `fg`: `export TERM=xterm; export SHELL=/bin/bash`
5. Pueden ajustar la medida de su Shell a esta conexión

<br>

Con los pasos anteriores tendran una Shell bastante limpia y fácil de manejar

<div align="center">
    <img src="./assets/shell_generation.png">
    <br>
    <em>Generación de shell con <code>msfvenom</code></em>
    <br><br>
    <img src="./assets/shell_reverse.png">
    <br>
    <em>Shell Reverse</em>
    <br><br>
    <img src="./assets/toad_user.png">
    <br>
    <em>Moviendo a usuario <strong>toad</strong></em>
</div>

<br><br>

### Shell con mario

Ya estando dentro (y tras buscar un largo rato) decido usar **pspy64** para inspeccionar procesos que se puedan estar lanzando en períodos cortos de tiempo y encontramos que se está llamado con `curl` a un script en el servicio web, pero de forma externa, sin embargo esto no sirve de mucho por el momento, así que si listamos las variables de entorno para el usuario **toad** veremos una variable bastante curiosa llamada `PWD_token` con un código en **base64**, así que lo decodificamos y tiene un string bastante extraño, sin embargo al decir "PWD" lo probamos como contraseña para el usuario **mario** y funcionará, podemos seguir haciendo movimiento lateral hacia el usuario **mario**; en el directorio del usuario **mario** veremos el primer flag 'user.txt' al cual no tenemos permisos de lectura, pero muchas veces solo funciona para `cat` si usamos `strings` lo podremos leer

<div align="center">
    <img src="./assets/pspy_process.png">
    <br>
    <em>Listando procesos con <code>pspy</code></em>
    <br><br>
    <img src="./assets/mario_creds.png">
    <br>
    <em>Credenciales de usuario <strong>mario</strong></em>
    <br><br>
    <img src="./assets/first_flag.png">
    <br>
    <em>Flag 'user.txt'</em>
</div>

<br><br>

### Shell con root - escalada de privilegios

Una vez más, tras una larga búsqueda por el sistema, encuentro que tenemos permisos de escritura en el archivo `/etc/hosts`. Lo cual nos viene de maravilla, ¿Recuerdan que anteriormente con `pspy64` habíamos descubierto que hay un proceso que está haciendo `/bin/sh -c mKingdom.thm:85/app/castle/application/counter.sh | bash >> /var/log/up.log`? es el momento de explotar esto, el flujo sería el siguiente: 

En nuestra máquina atacante debemos generar los directorios con el script `./app/castle/application/counter.sh` y en ese script debemos meter código malicioso, en este caso una Shell Reverse, cuando el `pipe` llame a `bash` nos tendría que entregar la Shell ya que se está ejecutando como **root**.

Una vez haga la solicitud, ponemos el puerto correspondiente a la escucha y nos dará la shell como **root**, podremos obtener el flag 'root.txt' de la misma forma que obtuvimos el flag 'user.txt'

<div align="center">
    <img src="./assets/etc_hosts_perms.png">
    <br>
    <em>Permisos del archivo <code>/etc/hosts</code></em>
    <br><br>
    <img src="./assets/host_config.png">
    <br>
    <em>Recibiendo solicitud al script malicioso <code>counter.sh</code></em>
    <br><br>
    <img src="./assets/etc_hosts_config.png">
    <br>
    <em>Cambiando la resolución del host</em>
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