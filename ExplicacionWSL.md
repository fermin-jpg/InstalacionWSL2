# Guía de Explicación Detallada: `instalacionWSL.bat`

Esta guía analiza en detalle y paso a paso el funcionamiento del script híbrido **`instalacionWSL.bat`** (desarrollado *by Fermin32*). Este script está diseñado para automatizar la instalación y configuración de **Windows Subsystem for Linux 2 (WSL 2)** y **Ubuntu** en entornos corporativos de Windows, garantizando una interfaz visual pulida, logs en tiempo real, elevación de privilegios y resolución de problemas comunes (como las rutas de red UNC y la instalación de apps de la Store en el perfil del usuario estándar).

---

## 🏗️ 1. Arquitectura del Script Híbrido (Batch + PowerShell)

El archivo `.bat` es en realidad un script **híbrido** (también llamado *polyglot*). Utiliza un truco sintáctico para que el intérprete de comandos de Windows (`cmd.exe`) y el motor de `PowerShell` ejecuten el mismo archivo sin arrojar errores de sintaxis.

### El Encabezado Híbrido (Líneas 1-29)

```batch
<# : 2>NUL
@echo off
...
exit /B
#>
```

* **Para CMD (Batch):**
  * `<# : 2>NUL` es interpretado por `cmd.exe` como un intento de redirección. El caracter `<` intenta redirigir la entrada de un archivo llamado `#`, pero la presencia de `: 2>NUL` redirige cualquier error (como "archivo no encontrado") a `NUL` (silencio absoluto). Por lo tanto, CMD ignora la línea de forma segura y continúa ejecutando.
  * Ejecuta los pasos de verificación de red, elevación a Administrador y finalmente lanza PowerShell.
  * Termina la ejecución con `exit /B` para que el intérprete de Batch nunca llegue a procesar el código de PowerShell que viene abajo.
* **Para PowerShell:**
  * `<#` y `#>` definen un bloque de comentarios multilínea. Por ende, PowerShell ignora por completo las primeras 29 líneas del script y salta directamente al código real de PowerShell a partir de la línea 30.

---

## 🔍 2. Desglose Paso a Paso del Script

### Fase A: Preparación y Elevación (Líneas 1-29 - Batch)

#### 🌐 Paso A.1: Detección y corrección de Rutas de Red UNC
```batch
set "CURRENT_PATH=%~f0"
if "!CURRENT_PATH:~0,2!"=="\\" (
    if not "%~1"=="--local" (
        copy /y "%~f0" "%temp%\instalacionWSL_local.bat" >nul
        "%temp%\instalacionWSL_local.bat" --local %*
        exit /b
    )
)
```
> [!IMPORTANT]
> **¿Por qué se hace esto?** 
> Si el script se lanza desde una ruta compartida de red (ej. `\\servidor\compartido\script.bat`), la elevación de privilegios de Windows (UAC) provoca que el nuevo proceso de Administrador pierda las credenciales de red del usuario. 
> **Solución:** Si detecta que empieza por `\\`, se copia a sí mismo temporalmente en `%temp%` (local) y se relanza desde ahí con el parámetro `--local`.

#### 🔑 Paso A.2: Elevación automática a Administrador (UAC Bypass)
```batch
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "cmd.exe", "/c ""%~f0"" %*", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B
)
```
* Comprueba si el usuario ya es Administrador ejecutando `net session`.
* Si no lo es (`%errorlevel% neq 0`), crea dinámicamente un archivo VBScript (`getadmin.vbs`) que utiliza la API de Windows (`ShellExecute` con el verbo `runas`) para relanzar el script pidiendo permisos de administrador.
* Una vez ejecutado, limpia el archivo temporal `.vbs` y sale.

#### 🚀 Paso A.3: Transición Limpia a PowerShell
```batch
powershell -WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -Command "& {param($p) [Console]::OutputEncoding = [System.Text.Encoding]::UTF8; Invoke-Expression (Get-Content -Path $p -Encoding UTF8 -Raw)}" "%~f0"
```
* Lanza PowerShell en modo **oculto** (`-WindowStyle Hidden`), ignorando perfiles de usuario (`-NoProfile`) y saltándose la restricción de firmas (`-ExecutionPolicy Bypass`).
* Carga el contenido de este mismo archivo en UTF-8 y lo ejecuta usando `Invoke-Expression`.

---

### Fase B: Configuración del Entorno y GUI (Líneas 34-138 - PowerShell)

#### 📝 Paso B.1: Inicialización del Log
```powershell
$logDir = "C:\temp"
$logFile = Join-Path $logDir "InstalacionWSL_Log.txt"
```
* Crea el directorio `C:\temp` si no existe.
* Define la función `Write-Log`, la cual tiene un doble propósito:
  1. Guardar la línea con timestamp (`yyyy-MM-dd HH:mm:ss`) en `C:\temp\InstalacionWSL_Log.txt`.
  2. Escribir esa misma línea en la consola visual del usuario (`$txtConsole`) y hacer autoscroll hacia abajo.

#### 🎨 Paso B.2: Construcción de la Interfaz Gráfica (GUI)
Utilizando Windows Forms (`System.Windows.Forms`), se construye una ventana premium y profesional:
* **Cabecera Azul Corporativo:** Un panel superior de 80px de alto con color `RGB(0, 120, 215)` y tipografía `Segoe UI` en negrita.
* **Consola Visual Oscura:** Un TextBox multilinea deshabilitado para escritura, con fondo gris oscuro `RGB(30, 30, 30)` y texto verde brillante (`LightGreen`) en tipografía `Consolas`, simulando un terminal real.
* **Barra de Progreso:** Estilo *Marquee* (barra de carga infinita) que se activa únicamente durante la instalación activa para indicar que el sistema está trabajando.
* **Interactividad:** Botón de "Iniciar Instalación" de estilo plano (*Flat*) y un botón de "Cerrar" para salir.

---

### Fase C: Motor de Instalación (Líneas 140-290 - PowerShell)

Al presionar **"Iniciar Instalación"**, se desencadena el siguiente flujo estructurado en 5 pasos clave dentro de un bloque seguro `try/catch`. 

Además, se ejecuta `[System.Windows.Forms.Application]::DoEvents()` de forma recurrente para evitar que la ventana de la aplicación se congele o muestre el mensaje "(No responde)" mientras se realizan las tareas pesadas.

---

### Paso 1: Habilitación de Características de Windows

```powershell
$wslFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -ErrorAction SilentlyContinue
if ($null -eq $wslFeature -or $wslFeature.State -ne 'Enabled') {
    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart ...
    Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart ...
}
```
* **¿Qué hace?** Comprueba si el subsistema de Windows para Linux (`Microsoft-Windows-Subsystem-Linux`) y la Plataforma de Máquina Virtual (`VirtualMachinePlatform`) están habilitados en el SO.
* **Acción:** Si no lo están, los habilita usando DISM por debajo de forma online y silenciosa, configurando `-NoRestart` para evitar que Windows fuerce un reinicio inmediato e interrumpa el script.

---

### Paso 2: Instalación de WSL 2 y Kernel de Linux

```powershell
$statusOut = Invoke-Expression "wsl --status 2>&1"
...
$wslProcess = Start-Process -FilePath "wsl.exe" -ArgumentList "--install","--no-distribution" -WindowStyle Hidden -PassThru
```
* **¿Qué hace?** Ejecuta `wsl --status` para ver si WSL ya está instalado en el sistema.
* **Acción:** Si no está instalado, ejecuta `wsl.exe --install --no-distribution`. Esto instala el núcleo/kernel oficial de WSL 2 de Microsoft sin descargar ninguna distribución de Linux todavía.
* **Versión por defecto:** Inmediatamente después, ejecuta `wsl.exe --set-default-version 2` de forma oculta para asegurar que cualquier máquina virtual de Linux que se cree de ahora en adelante utilice la arquitectura hipervisora **WSL 2** (que ofrece rendimiento de sistema de archivos real y compatibilidad completa de llamadas del sistema).

---

### Paso 3: Validación del Estado del Sistema

```powershell
$rawWsl = (wsl --version 2>&1) -join " " -replace "`0", ""
```
* **¿Qué hace?** Lee los metadatos de versión de WSL.
* **Detalle Técnico:** WSL a menudo devuelve salidas de texto en codificación UTF-16LE no estándar que corrompen la consola de PowerShell en forma de caracteres nulos (`\0`). El script limpia proactivamente estos caracteres nulos (`-replace "`0", ""`) y utiliza una expresión regular (`(?i)WSL[^\d]*([\d\.]+)`) para extraer limpiamente el número de versión instalado e informarlo en la consola visual.

---

### Paso 4: Instalación Des-elevada de Ubuntu (Técnica Avanzada)

> [!WARNING]
> **El problema clásico de Windows:** 
> El script corre con privilegios de Administrador (SYSTEM/Admin). Si instalamos una distribución de la Microsoft Store (como Ubuntu) en este contexto, **se instalará en la cuenta del Administrador**, y no en la cuenta del usuario estándar que está sentado frente al equipo.

#### La Solución Brillante de este Script:
El script utiliza una técnica de **des-elevación de privilegios** mediante `explorer.exe` y automatiza la confirmación de la herramienta `store` (el gestor corporativo).

* **Creación del BAT (`run_store.bat`):** Escribe un script `.bat` temporal en `C:\temp` que se ejecutará en el entorno del usuario.
* **Uso del Bypass de Explorer:**
   ```powershell
   Start-Process -FilePath "explorer.exe" -ArgumentList "`"$tmpStoreBat`""
   ```
   En Windows, `explorer.exe` siempre corre bajo el contexto del usuario logueado no-elevado. Al iniciar nuestro archivo `.bat` a través de `explorer.exe`, forzamos a Windows a **perder los privilegios de Administrador** para ese proceso específico. Así, Ubuntu se instala correctamente en el perfil del usuario estándar.
* **Simulación de la tecla ENTER:**
   El programa corporativo `store` requiere confirmación manual del usuario. Para automatizar esto, el script crea dinámicamente un código VBScript (`send_enter.vbs`):
   ```vbs
   Set WshShell = WScript.CreateObject("WScript.Shell")
   WScript.Sleep 5000
   WshShell.AppActivate "Instalador de Ubuntu"
   WshShell.SendKeys "{ENTER}"
   ```
   Este script en segundo plano espera 5 segundos, busca y enfoca la ventana llamada `"Instalador de Ubuntu"` y simula la pulsación física de la tecla **ENTER**, completando la instalación al 100% de forma autónoma.
* **Archivo de Bloqueo (`store_running.lock`):**
   PowerShell espera pacientemente a que finalice el script asíncrono vigilando la existencia de este archivo. Cuando el `.bat` termina, borra el archivo y PowerShell continúa automáticamente.

---

### Paso 5: Finalización y Aviso de Reinicio Obligatorio

```powershell
[System.Windows.Forms.MessageBox]::Show("El proceso de configuración de WSL 2 ha finalizado...", "Reinicio Requerido", ...)
```
* **¿Qué hace?** Muestra una ventana de diálogo nativa de Windows informando que la instalación ha concluido con éxito.
* **Importancia:** Informa con claridad que **es obligatorio reiniciar el equipo** para que Windows aplique la virtualización a nivel de CPU y el núcleo del sistema reconozca los módulos de WSL.

---

## 🛠️ 3. Resumen de Técnicas de Nivel Experto Utilizadas

| Técnica | Utilidad en este Script |
| :--- | :--- |
| **Wrapper Políglota** | Permite tener un único archivo ejecutable `.bat` portable que contiene código Batch y PowerShell robusto sin archivos externos adicionales. |
| **Bypass de Rutas UNC** | Previene que el script falle cuando se ejecuta desde carpetas compartidas en red (`\\`) copiándose de forma transparente al directorio local `%temp%`. |
| **Des-elevación por Explorer** | Soluciona el problema de permisos cruzados de Windows, permitiendo que un script Admin instale software en el espacio de usuario común. |
| **Simulación VBS de Teclado** | Automatiza diálogos interactivos de herramientas de terceros (`store`) inyectando pulsaciones de teclas sintéticas (`SendKeys`). |
| **DoEvents en WinForms** | Mantiene la interfaz de usuario reactiva, fluida y con barra de carga en movimiento constante mientras se ejecutan tareas pesadas del sistema en segundo plano. |
| **Políticas de Ejecución Bypass** | Modifica de manera segura la política de ejecución local del sistema a `Bypass` y la restaura estrictamente a su valor original al finalizar para mantener la seguridad corporativa intacta. |

---
*Documento explicativo creado para el proyecto de automatización de entornos de desarrollo.*
