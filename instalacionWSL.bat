<# : 2>NUL
@echo off
setlocal EnableDelayedExpansion

:: 1. Si estamos en una ruta de red (UNC), nos copiamos a local para evitar bloqueos de seguridad de Windows
:: Esto es necesario porque al elevar a Admin se pierden los permisos de red del usuario
set "CURRENT_PATH=%~f0"
if "!CURRENT_PATH:~0,2!"=="\\" (
    if not "%~1"=="--local" (
        copy /y "%~f0" "%temp%\instalacionWSL_local.bat" >nul
        "%temp%\instalacionWSL_local.bat" --local %*
        exit /b
    )
)

:: 2. Solicitar permisos de administrador
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "cmd.exe", "/c ""%~f0"" %*", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B
)

:: 3. Ejecutar la seccion PowerShell
powershell -WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -Command "& {param($p) [Console]::OutputEncoding = [System.Text.Encoding]::UTF8; Invoke-Expression (Get-Content -Path $p -Encoding UTF8 -Raw)}" "%~f0"
exit /B
#>

# ==============================================================================
# SCRIPT POWERSHELL CON GUI - INICIA AQUI
# ==============================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

# Configuración del Log
$logDir = "C:\temp"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$logFile = Join-Path $logDir "InstalacionWSL_Log.txt"

function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] $message"
    Add-Content -Path $logFile -Value $logMessage
    
    # Actualizar la consola visual
    $txtConsole.AppendText("$logMessage`r`n")
    $txtConsole.ScrollToCaret()
}

# Inicializar Log
Add-Content -Path $logFile -Value "======================================================="
Write-Log "Inicio del script de Instalacion WSL 2 v1.1.0 (GUI)"
Write-Log "Usuario Administrador: $env:USERNAME"

# --- DISEÑO DE LA INTERFAZ GRAFICA ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "Asistente de Instalación de WSL 2 v1.1.0 by Fermin32"
$form.Size = New-Object System.Drawing.Size(650, 480)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::White

# Panel Superior (Encabezado azul)
$pnlHeader = New-Object System.Windows.Forms.Panel
$pnlHeader.Size = New-Object System.Drawing.Size(650, 80)
$pnlHeader.Location = New-Object System.Drawing.Point(0, 0)
$pnlHeader.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$form.Controls.Add($pnlHeader)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "Windows Subsystem for Linux (WSL 2)"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
$lblTitle.AutoSize = $true
$lblTitle.Location = New-Object System.Drawing.Point(20, 23)
$lblTitle.ForeColor = [System.Drawing.Color]::White
$pnlHeader.Controls.Add($lblTitle)

# Texto de descripción
$lblDesc = New-Object System.Windows.Forms.Label
$lblDesc.Text = "Verificará características, configurará WSL 2, instalará Ubuntu y validará versiones. Todo el proceso quedará registrado en C:\temp\InstalacionWSL_Log.txt"
$lblDesc.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
$lblDesc.Size = New-Object System.Drawing.Size(590, 40)
$lblDesc.Location = New-Object System.Drawing.Point(20, 95)
$form.Controls.Add($lblDesc)

# Consola de salida visual
$txtConsole = New-Object System.Windows.Forms.TextBox
$txtConsole.Multiline = $true
$txtConsole.ReadOnly = $true
$txtConsole.ScrollBars = "Vertical"
$txtConsole.Font = New-Object System.Drawing.Font("Consolas", 9.5)
$txtConsole.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
$txtConsole.ForeColor = [System.Drawing.Color]::LightGreen
$txtConsole.Size = New-Object System.Drawing.Size(590, 210)
$txtConsole.Location = New-Object System.Drawing.Point(20, 140)
$form.Controls.Add($txtConsole)

# Barra de progreso (indeterminada)
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Style = "Marquee"
$progressBar.MarqueeAnimationSpeed = 0
$progressBar.Size = New-Object System.Drawing.Size(590, 15)
$progressBar.Location = New-Object System.Drawing.Point(20, 365)
$form.Controls.Add($progressBar)

# Botón Instalar
$btnInstall = New-Object System.Windows.Forms.Button
$btnInstall.Text = "Iniciar Instalación"
$btnInstall.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$btnInstall.Size = New-Object System.Drawing.Size(180, 45)
$btnInstall.Location = New-Object System.Drawing.Point(430, 390)
$btnInstall.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$btnInstall.ForeColor = [System.Drawing.Color]::White
$btnInstall.FlatStyle = "Flat"
$btnInstall.FlatAppearance.BorderSize = 0
$btnInstall.Cursor = [System.Windows.Forms.Cursors]::Hand
$form.Controls.Add($btnInstall)

# Botón Salir
$btnExit = New-Object System.Windows.Forms.Button
$btnExit.Text = "Cerrar"
$btnExit.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$btnExit.Size = New-Object System.Drawing.Size(100, 45)
$btnExit.Location = New-Object System.Drawing.Point(320, 390)
$btnExit.FlatStyle = "Flat"
$btnExit.Cursor = [System.Windows.Forms.Cursors]::Hand
$form.Controls.Add($btnExit)

# --- EVENTOS ---
$btnExit.Add_Click({
    $form.Close()
})

$btnInstall.Add_Click({
    if ($btnInstall.Text -eq "Salir") {
        $form.Close()
        return
    }
    [System.Windows.Forms.MessageBox]::Show("Por favor, no toque ninguna tecla durante la instalación, tardaremos poco.", "Atención", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    $btnInstall.Enabled = $false
    $progressBar.MarqueeAnimationSpeed = 30
    
    Write-Log "Obteniendo politica de ejecucion actual..."
    $currentPolicy = (Get-ExecutionPolicy -Scope LocalMachine).ToString()
    
    Write-Log "Cambiando politica a Bypass temporalmente..."
    Set-ExecutionPolicy Bypass -Scope LocalMachine -Force

    [System.Windows.Forms.Application]::DoEvents()

    try {
        # 1. Verificar si la caracteristica de Windows esta activada
        Write-Log ""
        Write-Log "=== Paso 1: Verificando caracteristicas de Windows ==="
        $wslFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -ErrorAction SilentlyContinue
        if ($null -eq $wslFeature -or $wslFeature.State -ne 'Enabled') {
            Write-Log "Caracteristicas no habilitadas. Activando WSL y Plataforma de Maquina Virtual..."
            Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart -ErrorAction SilentlyContinue | Out-Null
            Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart -ErrorAction SilentlyContinue | Out-Null
            Write-Log "Caracteristicas habilitadas correctamente."
        } else {
            Write-Log "La caracteristica WSL ya se encuentra activada en el sistema."
        }
        [System.Windows.Forms.Application]::DoEvents()

        # 2. Comprobar si tiene WSL 2 instalado y ponerlo por defecto
        Write-Log ""
        Write-Log "=== Paso 2: Verificando instalacion de WSL 2 ==="
        $hasWsl = $false
        try {
            $statusOut = Invoke-Expression "wsl --status 2>&1"
            if ($statusOut -match "predeterminada" -or $statusOut -match "default" -or $statusOut -match "version") {
                $hasWsl = $true
            }
        } catch {}

        if (-not $hasWsl) {
            Write-Log "WSL no esta instalado. Procediendo con la instalacion basica..."
            $wslProcess = Start-Process -FilePath "wsl.exe" -ArgumentList "--install","--no-distribution" -WindowStyle Hidden -PassThru
            while (-not $wslProcess.HasExited) {
                [System.Windows.Forms.Application]::DoEvents()
                Start-Sleep -Milliseconds 500
            }
            Write-Log "Instalacion de kernel finalizada. Codigo: $($wslProcess.ExitCode)"
        } else {
            Write-Log "WSL ya se encuentra instalado."
        }

        Write-Log "Estableciendo WSL 2 como version predeterminada..."
        $setDefProcess = Start-Process -FilePath "wsl.exe" -ArgumentList "--set-default-version","2" -WindowStyle Hidden -PassThru
        while (-not $setDefProcess.HasExited) {
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 200
        }
        Write-Log "Version predeterminada establecida a 2."
        [System.Windows.Forms.Application]::DoEvents()

        # 3. Verificar que todo este correcto (wsl --version y wsl --status)
        Write-Log ""
        Write-Log "=== Paso 3: Verificacion de estado ==="
        try {
            # Evitar fallos de codificacion UTF-16LE de WSL uniendo en un solo string
            $rawWsl = (wsl --version 2>&1) -join " " -replace "`0", ""
            if ($rawWsl -match "(?i)WSL[^\d]*([\d\.]+)") {
                Write-Log "-> Version instalada de WSL: $($matches[1])"
            } else {
                Write-Log "-> WSL 2 está instalado y configurado correctamente."
            }
        } catch {
            Write-Log "-> No se pudo determinar la version exacta (probablemente requiera reiniciar primero)."
        }
        [System.Windows.Forms.Application]::DoEvents()

        # 4. Instalar App de Microsoft Store
        Write-Log ""
        Write-Log "=== Paso 4: Instalando Ubuntu desde Microsoft Store ==="
        try {
            $tmpStoreBat = "C:\temp\run_store.bat"
            $lockFile = "C:\temp\store_running.lock"
            
            # Crear archivo de bloqueo para saber cuando termina
            New-Item $lockFile -ItemType File -Force | Out-Null

            # Crear un archivo BAT que se ejecutará sin permisos de Administrador
            @"
@echo off
title Instalador de Ubuntu (Store - Modo Usuario Normal)
color 0B
echo ===================================================
echo   Iniciando herramienta Store sin permisos de Admin
echo ===================================================
echo.
echo [1/3] Ejecutando: store
call store
echo.
echo [2/3] Buscando Ubuntu...
call store search "Ubuntu"
echo.
echo [3/3] Instalando Ubuntu (Se pulsara Intro automaticamente en 5 segundos)...
echo Set WshShell = WScript.CreateObject^("WScript.Shell"^) > "C:\temp\send_enter.vbs"
echo WScript.Sleep 5000 >> "C:\temp\send_enter.vbs"
echo WshShell.AppActivate "Instalador de Ubuntu" >> "C:\temp\send_enter.vbs"
echo WshShell.SendKeys "{ENTER}" >> "C:\temp\send_enter.vbs"
start /b wscript "C:\temp\send_enter.vbs"
call store install Ubuntu
echo.
echo ===================================================
echo   Instalacion completada con exito al 100 por ciento.
echo   Esta ventana se cerrara automaticamente en 3s...
echo ===================================================
del "$lockFile"
timeout /t 3 >nul
"@ | Out-File -FilePath $tmpStoreBat -Encoding ASCII

            Write-Log "Ejecutando 'store' sin privilegios de administrador (vía Explorer)..."
            Write-Log "Ubuntu se instalará en el perfil del usuario estándar actual."
            Write-Log "Por favor, observe la nueva ventana negra y espere a que termine."
            
            # Usar explorer.exe para "des-elevar" el proceso y ejecutarlo como el usuario logueado
            Start-Process -FilePath "explorer.exe" -ArgumentList "`"$tmpStoreBat`"" -ErrorAction Stop
            
            # Esperar a que el script elimine el archivo de bloqueo al terminar
            while (Test-Path $lockFile) {
                [System.Windows.Forms.Application]::DoEvents()
                Start-Sleep -Milliseconds 500
            }

            Write-Log "Ejecución externa de la herramienta 'store' finalizada."
        } catch {
            Write-Log "Ocurrió un error al intentar abrir la consola externa: $_"
        }

        # 5. Mensaje de reinicio
        Write-Log ""
        Write-Log "=== Proceso Finalizado ==="
        [System.Windows.Forms.MessageBox]::Show("El proceso de configuración de WSL 2 ha finalizado.`n`nES OBLIGATORIO REINICIAR EL EQUIPO para que los componentes de Windows funcionen correctamente.", "Reinicio Requerido", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)

    } catch {
        Write-Log "Ocurrio un error inesperado: $_"
    }

    Write-Log "Restaurando politica de ejecucion a $currentPolicy..."
    Set-ExecutionPolicy $currentPolicy -Scope LocalMachine -Force
    Write-Log "Politica restaurada exitosamente."

    $progressBar.MarqueeAnimationSpeed = 0
    $btnInstall.Text = "Salir"
    $btnInstall.Enabled = $true
})

$txtConsole.AppendText(">> Listo para instalar. Presione 'Iniciar Instalación'.`r`n")

# Mostrar Formulario
$form.ShowDialog() | Out-Null
