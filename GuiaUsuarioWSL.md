# Manual del Usuario: Asistente de Instalación de WSL 2 y Ubuntu

¡Bienvenido! Esta guía te explicará de forma muy sencilla y clara qué hace el instalador automático, cómo funciona paso a paso y qué debes esperar cuando lo ejecutes en tu ordenador. No necesitas tener conocimientos técnicos ni de programación; todo está explicado con palabras sencillas.

---

## ❓ ¿Qué es este script y para qué sirve?

Este script es un **asistente automático** (creado *by Fermin32*) que prepara tu ordenador con Windows para que puedas usar **Linux** (específicamente la distribución **Ubuntu**) dentro de él, sin necesidad de borrar tu sistema ni hacer particiones.

En lugar de tener que abrir menús complejos de Windows, buscar programas ocultos, escribir comandos extraños o configurar cosas manualmente, este asistente **lo hace todo por ti de forma automática con un solo clic**.

---

## 🚦 ¿Cómo se usa? (Paso a Paso del Proceso)

Cuando hagas doble clic sobre el archivo **`instalacionWSL.bat`**, esto es lo que ocurrirá:

### 1. El arranque y la solicitud de Permisos 🔑
Lo primero que verás es una pequeña ventana de Windows que te preguntará si permites que esta aplicación realice cambios en el dispositivo. 
* **¿Por qué?** Es completamente normal. El asistente necesita activar características internas de Windows para que Linux pueda funcionar, y para ello se requieren permisos de Administrador. Solo debes pulsar en **"Sí"**.

### 2. La ventana del Asistente 🎨
A continuación se abrirá una ventana visual muy intuitiva con:
* Un título azul llamativo en la parte superior.
* Un cuadro negro en el centro con letras verdes (nuestra **consola de estado**), que te irá informando de cada paso en tiempo real.
* Dos botones abajo: **"Iniciar Instalación"** y **"Cerrar"**.

---

## ⚙️ ¿Qué hace el botón "Iniciar Instalación"?

Al hacer clic en este botón, aparecerá un aviso pidiéndote que **no toques ninguna tecla durante el proceso**. Esto es importante porque el asistente automatizará algunas acciones por ti. A partir de ahí, el script realiza 5 pasos internos:

### 🧱 Paso 1: "Desbloquear las puertas" de Windows (Habilitar características)
Windows, por defecto, viene con la opción de ejecutar Linux desactivada por seguridad. 
* **El script:** Activa de forma invisible dos opciones de Windows llamadas *Subsistema de Windows para Linux* y *Plataforma de Máquina Virtual*. Es el equivalente a preparar el terreno.

### 🐧 Paso 2: Instalar el "Motor" de Linux (WSL 2)
Una vez desbloqueado el terreno, hace falta el motor que dará vida a Linux.
* **El script:** Descarga e instala la última tecnología de Microsoft para esto (WSL 2). De esta forma, el sistema funcionará de forma ultra-rápida y fluida en tu equipo.

### 📊 Paso 3: Comprobación del sistema
* **El script:** Realiza un autodiagnóstico rápido para verificar que todo lo anterior se ha instalado correctamente y que el motor está listo para funcionar a pleno rendimiento.

### 🛍️ Paso 4: Instalar Ubuntu de forma inteligente (La magia del script)
Aquí es donde ocurre la parte más avanzada de forma automática:
1. Se abrirá una ventana negra externa de comandos.
2. El script buscará y descargará **Ubuntu** (la versión de Linux) desde la tienda oficial.
3. > [!TIP]
   > **El truco de magia:** El instalador simula que pulsas la tecla **ENTER** de forma totalmente automática para que tú no tengas que tocar nada.
4. Además, se asegura de instalarlo exactamente en **tu usuario habitual**, para que cuando entres a tu ordenador lo tengas listo en tu perfil y no en una cuenta oculta de administrador.

### 🏁 Paso 5: ¡Listo! El aviso final
Una vez termina, la barra de progreso se detendrá y verás una ventana flotante con el mensaje de finalización.
* > [!IMPORTANT]
  > **El paso más importante:** El aviso te informará de que **es obligatorio reiniciar el ordenador**. Windows necesita reiniciarse por completo para poder activar los motores de virtualización que acabamos de instalar.

---

## 📋 Preguntas Frecuentes y Dudas (FAQ)

### ¿Cuánto tiempo tarda el proceso?
Suele tardar entre **2 y 5 minutos** dependiendo de la velocidad de tu conexión a internet y de tu ordenador. Mientras la barra de progreso se mueva, el script sigue trabajando.

### ¿Dónde puedo ver si hubo algún error?
Todo lo que hace el script se guarda en un archivo de texto de registro en tu ordenador: `C:\temp\InstalacionWSL_Log.txt`. Si algo falla, un técnico o tú mismo podéis abrir ese archivo para ver exactamente qué ocurrió paso a paso.

### ¿Qué hago después de reiniciar el ordenador?
Una vez que el ordenador se encienda de nuevo:
1. Ve al menú Inicio de Windows.
2. Escribe **"Ubuntu"**.
3. Haz clic en el icono naranja de Ubuntu.
4. La primera vez se abrirá una ventana negra que tardará un minuto en configurarse y te pedirá que elijas un **nombre de usuario** y una **contraseña** (apúntala bien, la necesitarás para instalar cosas dentro de Linux).
5. ¡Y listo! Ya tendrás un terminal de Linux completo funcionando dentro de tu Windows.

---
*Manual redactado de forma sencilla para facilitar la adopción de herramientas de desarrollo por parte de cualquier usuario.*
