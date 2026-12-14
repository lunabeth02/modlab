# ModLab

App móvil de apoyo para un taller comunitario de modding (Project Zomboid y Blender).
Proyecto integrador, etapa 3: desarrollo de la aplicación.

- **Tecnología:** Flutter (Dart) + Firebase (Authentication y Cloud Firestore).
- **CRUD:** sesiones del taller (facilitador) y proyectos de la galería (participantes).
- **Seguridad:** reglas de Firestore en `firestore.rules`, validaciones en `lib/utils/validadores.dart` y pruebas en `test/`.

---

# Guía paso a paso (Windows)

Sigue los pasos en orden. Donde dice **📸 Captura**, toma una captura de pantalla (tecla `Windows + Shift + S`) y guárdala con el número indicado: las vas a pegar en el documento de la etapa 3.

## Parte A. Instalar las herramientas

### A1. Git para Windows
1. Descarga Git desde https://git-scm.com/download/win e instálalo con las opciones predeterminadas.
2. Abre **PowerShell** y escribe `git --version`.

📸 **Captura 1:** la versión de Git en PowerShell.

### A2. Android Studio y un emulador
1. Descarga Android Studio desde https://developer.android.com/studio e instálalo con las opciones predeterminadas.
2. Ábrelo y deja que termine el asistente inicial (descarga el Android SDK).
3. Ve a **More Actions > SDK Manager > SDK Tools** y marca **Android SDK Command-line Tools (latest)**. Pulsa **Apply**.
4. Ve a **More Actions > Virtual Device Manager > Create device**. Elige un teléfono (por ejemplo, Pixel 7) y una imagen del sistema **con el ícono de Google Play** (Firebase lo necesita). Termina el asistente y pulsa ▶ para encender el emulador.

📸 **Captura 2:** el SDK Manager con las herramientas instaladas.
📸 **Captura 3:** el emulador encendido.

### A3. Flutter
1. Descarga el archivo .zip de Flutter (versión *stable* para Windows) desde https://docs.flutter.dev/get-started/install/windows/mobile
2. Crea la carpeta `C:\Users\<tu usuario>\dev` y descomprime ahí el .zip, para que quede `C:\Users\<tu usuario>\dev\flutter`.
3. Agrega Flutter al PATH: busca en Windows "variables de entorno" > **Editar las variables de entorno de esta cuenta** > selecciona **Path** > **Editar** > **Nuevo** > escribe `%USERPROFILE%\dev\flutter\bin` > **Aceptar**.
4. Cierra y vuelve a abrir PowerShell. Ejecuta:
   ```powershell
   flutter doctor
   flutter doctor --android-licenses
   ```
   Acepta todas las licencias (escribe `y`). Vuelve a correr `flutter doctor` hasta que **Flutter** y **Android toolchain** salgan con ✓. Si sale una advertencia de Visual Studio o de Chrome no importa: no los necesitas para Android.

📸 **Captura 4:** el resultado de `flutter doctor`.

### A4. Herramientas de Firebase
1. Instala Node.js (versión LTS) desde https://nodejs.org
2. En PowerShell:
   ```powershell
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```
3. Si `flutterfire` no se reconoce, agrega `%LOCALAPPDATA%\Pub\Cache\bin` al Path (igual que en A3) y vuelve a abrir PowerShell.

📸 **Captura 5:** `firebase login` exitoso.

## Parte B. Crear el servicio en la nube (Firebase)

1. Entra a https://console.firebase.google.com con tu cuenta de Google y crea un proyecto llamado `modlab` (puedes desactivar Google Analytics).
2. **Authentication > Comenzar > Correo electrónico/contraseña > Habilitar > Guardar.**
3. **Firestore Database > Crear base de datos.** Elige una ubicación cercana y el **modo de producción**.
4. En Firestore, abre la pestaña **Reglas**, borra lo que hay, pega todo el contenido del archivo `firestore.rules` de este proyecto y pulsa **Publicar**.

📸 **Captura 6:** el proyecto creado en la consola de Firebase.
📸 **Captura 7:** Authentication con Correo/contraseña habilitado.
📸 **Captura 8:** las reglas publicadas.

## Parte C. Crear la app y conectar Firebase

1. En PowerShell, en la carpeta donde quieras guardar el proyecto (por ejemplo `Documents`):
   ```powershell
   flutter create --org mx.modlab --platforms android modlab
   cd modlab
   flutter pub add firebase_core firebase_auth cloud_firestore
   flutterfire configure
   ```
   En `flutterfire configure` elige tu proyecto `modlab` y solo la plataforma **android**. Esto crea `lib/firebase_options.dart`.
2. Copia en tu carpeta `modlab` el contenido del .zip que te di: las carpetas `lib` y `test`, y los archivos `firestore.rules` y `README.md`. Acepta **reemplazar** los archivos. No borres `lib/firebase_options.dart`.
3. Abre `android/app/src/main/AndroidManifest.xml` y agrega esta línea justo debajo de `<manifest ...>` (sin ella, el APK final no se conecta a internet):
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
4. Si al compilar aparece un error de **minSdk**, abre `android/app/build.gradle.kts` y cambia `minSdk = flutter.minSdkVersion` por `minSdk = 23`.

📸 **Captura 9:** `flutterfire configure` terminado.
📸 **Captura 10:** el proyecto abierto en Android Studio o VS Code mostrando la carpeta `lib`.

## Parte D. Ejecutar y probar el CRUD

1. Con el emulador encendido, ejecuta `flutter run`.
2. Pulsa **Regístrate** y crea una cuenta (por ejemplo, la tuya).
3. Para tener un facilitador: en Firebase Console > Firestore > colección `usuarios` > tu documento, cambia el campo `rol` de `participante` a `facilitador`. La app se actualiza sola.
4. Prueba el CRUD y toma capturas de cada operación:
   - **Sesiones (como facilitador):** crear una sesión (Agregar), verla en la lista (Recuperación), editarla con el menú ⋮ (Actualización) y borrarla (Borrado).
   - **Galería:** subir un proyecto, editarlo y borrarlo.
5. Abre Firestore en la consola y verifica que los datos aparecen ahí.

📸 **Capturas 11 a 16:** pantalla de inicio de sesión, inicio, crear sesión, lista de sesiones, galería con un proyecto, y los datos en Firestore.

## Parte E. Generar el APK

```powershell
flutter build apk --release
```
El archivo queda en `build\app\outputs\flutter-apk\app-release.apk`. Súbelo a Google Drive o OneDrive y copia el enlace para compartirlo.

📸 **Captura 17:** el mensaje "Built build\app\outputs\flutter-apk\app-release.apk".

## Parte F. Subir el código a GitHub

1. Crea una cuenta en https://github.com si no tienes y crea un repositorio nuevo llamado `modlab` (sin README).
2. En PowerShell, dentro de la carpeta `modlab`:
   ```powershell
   git init
   git add .
   git commit -m "ModLab: CRUD con Flutter y Firebase"
   git branch -M main
   git remote add origin https://github.com/<tu-usuario>/modlab.git
   git push -u origin main
   ```
   Nota: `lib/firebase_options.dart` contiene los identificadores de tu proyecto de Firebase. No son contraseñas: lo que protege los datos son las reglas de Firestore. Aun así, si prefieres, haz el repositorio privado y agrega a tu profesor como colaborador.

📸 **Captura 18:** el repositorio en GitHub.

## Parte G. Pruebas de seguridad

### G1. Pruebas estáticas (sin ejecutar la app)
1. **Análisis del código:**
   ```powershell
   flutter analyze
   ```
   📸 **Captura 19:** el resultado ("No issues found!" o la lista de avisos).
2. **MobSF (análisis estático del APK):**
   - Instala Docker Desktop desde https://www.docker.com/products/docker-desktop y ábrelo.
   - En PowerShell:
     ```powershell
     docker pull opensecurity/mobile-security-framework-mobsf:latest
     docker run -it --rm -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest
     ```
   - Abre http://localhost:8000 en el navegador. Usuario y contraseña: `mobsf` / `mobsf`.
   - Arrastra el archivo `app-release.apk`. Espera a que termine el análisis.
   - Revisa y captura: la **calificación de seguridad**, los **permisos**, el **análisis del Manifest**, el **análisis del código** y el **certificado de firma**. Descarga el reporte en PDF.

   📸 **Capturas 20 a 23:** calificación, permisos, Manifest y certificado.

### G2. Pruebas dinámicas (con la app funcionando)
1. **Pruebas automáticas:**
   ```powershell
   flutter test
   ```
   📸 **Captura 24:** "All tests passed!".
2. **Casos de prueba manuales** en el emulador (anota si pasó o no en la tabla del documento):
   - Iniciar sesión con contraseña incorrecta → debe mostrar "Correo o contraseña incorrectos".
   - Registrarse con contraseña de 5 caracteres → debe bloquearlo.
   - Con una cuenta de participante → no debe aparecer el botón "Nueva sesión".
   - Escribir `javascript:alert(1)` como enlace de Discord → debe rechazarlo.
   - Con una cuenta de participante, el menú de un proyecto ajeno no debe aparecer.
   - Cerrar sesión → debe volver a la pantalla de inicio de sesión.
3. **Simulador de reglas de Firebase:** en Firestore > **Reglas** > **Zona de pruebas de reglas** (Rules Playground):
   - Simula un `create` en `/sesiones/prueba` **sin autenticación** → debe salir **Denegado**.
   - Simula un `create` en `/sesiones/prueba` autenticado con el UID de un **participante** → **Denegado**.
   - Simula un `get` en `/sesiones/prueba` autenticado → **Permitido**.

   📸 **Capturas 25 a 27:** los resultados del simulador.

## Estructura del código

```
lib/
  main.dart                  Arranque, conexión a Firebase y control de sesión
  theme.dart                 Colores y estilo de la app
  models/                    Sesion, Proyecto, Perfil
  services/
    auth_service.dart        Registro, inicio y cierre de sesión
    firestore_service.dart   Operaciones CRUD en Firestore
  screens/                   Pantallas (login, inicio, sesiones, galería, perfil, formularios)
  utils/                     Validaciones y formato de fechas
test/widget_test.dart        Pruebas unitarias de las validaciones
firestore.rules              Reglas de seguridad del servidor
```
