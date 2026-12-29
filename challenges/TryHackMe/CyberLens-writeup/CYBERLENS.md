<div align="center">
    <img src="./assets/cyberlens_icon.png" width="600" height="400">
</div>

<div align="center">

# Cyberlens <!-- omit in toc -->
<!-- Fácil-#228B06 | Media-#BFA907 | Difícil-#A62100 -->
![TryHackMe](https://img.shields.io/badge/Plataforma-TryHackMe-A20606)
![Fácil](https://img.shields.io/badge/Dificultad-Fácil-228B06)

</div>

<br>

<div align="center">

| | |
|---|---|
| **Tags** | [**Command Injection**, **CVE-2018-1335**, **Bypass User Account Control - T1548.002 MITRE ATT&CK**] |

</div>

## Índice  <!-- omit in toc -->

- [Escaneos](#escaneos)
- [Investigando servicio web](#investigando-servicio-web)
- [Shell con cyberlens](#shell-con-cyberlens)
- [Shell con system - Escalada de privilegios](#shell-con-system---escalada-de-privilegios)


### Escaneos

```shell
nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log 10.113.169.252
```

```log
# Nmap 7.95 scan initiated Wed Dec 16 13:11:13 2026 as: nmap -p- --open -sS --min-rate 5000 -Pn -n -oG target.log 10.113.169.252
Host: 10.113.169.252 ()	Status: Up
Host: 10.113.169.252 ()	Ports: 80/open/tcp//http///, 135/open/tcp//msrpc///, 139/open/tcp//netbios-ssn///, 445/open/tcp//microsoft-ds///, 3389/open/tcp//ms-wbt-server///, 5985/open/tcp//wsman///, 7680/open/tcp//pando-pub///, 47001/open/tcp//winrm///, 49664/open/tcp/////, 49665/open/tcp/////, 49666/open/tcp/////, 49667/open/tcp/////, 49668/open/tcp/////, 49670/open/tcp/////, 49671/open/tcp/////, 61777/open/tcp/////
# Nmap done at Wed Dec 16 13:11:31 2026 -- 1 IP address (1 host up) scanned in 18.26 seconds
```

```shell
nmap -p80,135,139,445,3389,5985,7680,47001,49664,49665,49666,49667,49668,49670,49671,61777 -sV -sC -oN openPorts.log 10.113.169.252
```

Puedes ver [aquí](./assets/openPorts.log) el escaneo completo

<br><br>

### Investigando servicio web

Tras el escaneo con `nmap` podemos notar que hay varios puertos con el servicio `HTTP` corriendo, además de `RPC`, `RPD` y `SMB`. El primero y más común es el puerto `80` que alberga un servidor Apache, por otra parte tenemos el puerto `61777` el cuál está alojando el servicio `Apache Tika 1.17`, lo podemos ver en una de sus rutas al descubierto `/version`.

En principio nos enfocamos en el puerto `80`, si miramos su código fuente encontraremos el script que gestiona el "**Image Extractor**" que a su vez llama al puerto `61777`. Esta versión del servicio tiene una vulnerabilidad conocida de **Command Injection** en la línea de comandos (_Command line_) del servidor que lo ejecuta, [CVE-2018-1335](https://nvd.nist.gov/vuln/detail/cve-2018-1335), existen múltiples exploits para esta vulnerabilidad. 

<div align="center">
    <img src="./assets/http_homepage.png">
    <br>
    <em>Página de inicio - Homepage</em>
    <br><br>
    <img src="./assets/http_tika.png">
    <br>
    <em>Apache Tika 1.17</em>
    <br><br>
    <img src="./assets/homepage_script.png">
    <br>
    <em>Script en la página de inicio</em>
</div>

<br><br>

### Shell con cyberlens

Tras ejecutar [este exploit](./assets/exploit.py) recibimos una Shell Reverse con el usuario **cyberlens**, estaremos en el directorio `C:\Windows\system32`, nos trasladamos hasta `C:\Users\Cyberlens\Desktop` y obtendremos el flag 'user.txt'

> [!TIP]
> Puedes usar este [exploit](./assets/exploit.py)
>
> Obtén tu payload para la Shell Reverse en [https://www.revshells.com/](https://www.revshells.com/)

<div align="center">
    <img src="./assets/rev_shell.png">
    <br>
    <em>Shell Reverse</em>
    <br><br>
    <img src="./assets/flag_user.png">
    <br>
    <em>Primer flag 'user.txt'</em>
</div>

<br><br>

En el mismo directorio del usuario, precisamente en el directorio `\Documents\Management` encontraremos un archivo llamado `CyberLens-Management.txt`, si lo leemos encontraremos las credenciales para entrar por el puerto 3389 (RDP). En este caso usaré la herramienta `xfreerdp3`, entramos por el servicio RDP. En este punto la mejor forma de obtener buenos resultados es usando herramientas externas, por esto descargaremos [WinPEAS](https://github.com/peass-ng/PEASS-ng/) (la versión x64 estará bien), y lo ejecutaremos desde la PowerShell, abro un Simple Server de Python3 y transfiero el ejecutable `.exe`.

> [!NOTE]
> Nota: `xfreerdp3` muestra la GUI de Windows, mi máquina atacante es un Parrot-OS
> 
> Si usas **WinPEAS**, recuerda habilitar un servidor local (`python3 -m http.server PORT`)

> [!TIP]
> En la Powershell podemos hacer `curl` y será un alias a `Invoke-WebRequest`

<br>

<div align="center">
    <img src="./assets/rdp_service.png">
    <br>
    <em>Acceso por Servicio `RDP`</em>
    <br><br>
    <img src="./assets/winpeas_transfer_1.png">
    <br>
    <em>Solicitud de descarga de WinPEAS</em>
    <br><br>
    <img src="./assets/winpeas_transfer_2.png">
    <br>
    <em>Descargando WinPEAS</em>
</div>

<br><br>

### Shell con system - Escalada de privilegios

Ejecutamos **WinPEAS** (preferiblemente que escriba un archivo en lugar de mirarlo en stream) y podemos ver que los registros `AlwaysInstallElevated` están activados (_enabled_), así que podremos utilizar este vector de ataque para escalar privilegios, hay muchas formas de atacar esta vulnerabilidad en este caso usaré la siguiente técnica de Shell Reverse como usuario **system** [https://juggernaut-sec.com/alwaysinstallelevated/](https://juggernaut-sec.com/alwaysinstallelevated/), podemos usar el payload que proponen, pasarlo de la máquina atacante a la máquina objetivo, poner el puerto correspondiente a la escucha y ejecutar el `.msi`, recibiremos una Shell Reverse y podemos ir a `C:\Users\Administrator\Desktop`

Foto: winpeas_exec; registers_enabled; msfvenom_payload; msfvenom_payload_2; root_flag

<div align="center">
    <img src="./assets/winpeas_exec.png">
    <br>
    <em>Ejecución de WinPEAS</em>
    <br><br>
    <img src="./assets/registers_enabled.png">
    <br>
    <em>Registros habilitados</em>
    <br><br>
    <img src="./assets/msfvenom_payload.png">
    <br>
    <em>Payload con <code>msfvenom</code></em>
    <br><br>
    <img src="./assets/msfvenom_payload_2.png">
    <br>
    <em>Ejecución del archivo <code>.msi</code></em>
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