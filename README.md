# Wiksayuq Yanapay - Versión 1.2.1

Aplicación Flutter de orientación durante el embarazo, desarrollada por GRUPO SLZ. Incluye el código fuente y los recursos Android/web.

## Compilar en Windows

Se ha trabajado con Flutter 3.47.2 y Dart 3.13.2. Instala Flutter, Android SDK y Java compatible con el proyecto (Java 17).

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`.
También puedes ejecutar `compilar_android.cmd`. La configuración actual utiliza firma de depuración para el APK release; configura una clave propia antes de distribuir en una tienda.

## Funciones

- Registro de gestante: nombre, DNI, FUR, establecimiento y celular peruano de MI DR. El centro inicial editable es CS Chilca; no hay teléfono predeterminado.
- Bienvenida en tres pasos, tema morado, nuevo icono y calendarios en español de Perú.
- MI EMBARAZO: semana estimada desde la FUR y barra animada con referencia de 40 semanas.
- Ocho alertas ilustradas, láminas ampliables y pie al final del contenido. Videos educativos reúne los cinco MP4 disponibles, con miniaturas, buscador y reproductor con controles superpuestos.
- Consulta: selección, preguntas y resultado en pantallas sucesivas. Reiniciar limpia la prueba y vuelve al inicio. Las alertas permiten seleccionar un contacto en la pantalla roja y abrir el marcador.
- Perfil: foto desde galería, edición de MI DR. y resumen de controles. MIS CONTROLES registra nombre, fecha y centro. Los controles pendientes del día aparecen en ALERTAS con contador; cumplirlos los marca en verde.
- Contactar: contactos editables, llamadas mediante el marcador y mapa con coordenadas editables. Google Maps abre la ruta al destino. WhatsApp utiliza MI DR. y permite preparar mensajes desde Consulta.
- Quince consejos informativos con iconos. Menú con créditos y términos de uso.

## Datos y límites

La app orienta; no realiza diagnósticos ni sustituye atención profesional. Consulta no es una escala clínica validada. Los criterios y fuentes están en `FUENTES_CONSULTA.md` y `FUENTES.md`.

El perfil, foto, controles, contactos y coordenadas se guardan localmente mediante shared_preferences. Las respuestas de Consulta son temporales. Las alertas de controles funcionan dentro de la app y no son notificaciones programadas con la aplicación cerrada ni reservas de citas.

Los mapas descargan teselas de OpenStreetMap; su uso debe respetar la política del proveedor. WhatsApp, el marcador y Google Maps son servicios externos. Los mensajes y las llamadas requieren la confirmación del usuario.

## Estructura y comprobaciones

- `lib/`: pantallas, componentes y reglas.
- `assets/`: imágenes, videos, miniaturas e iconos.
- `android/`, `web/`: proyectos de plataforma.
- `test/`: pruebas de lógica e interfaz para los flujos actuales.

Las pruebas de reproducción utilizan una plataforma simulada. Comprueba la decodificación, galería, llamadas, WhatsApp, ubicación e icono en un dispositivo Android real. El PDF breve de uso está incluido en `docs/`.
