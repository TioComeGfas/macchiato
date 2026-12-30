# Changelog

## Sin publicar

### Añadido

- Migración de Caffeine 1.1.4 a Swift: icono en la barra de menús, activación con duración, AppleScript y notificaciones distribuidas.
- Ventana principal para usar y configurar la app; el icono del Dock aparece mientras está abierta.
- La taza muestra la carga según el tiempo restante; la más fuerte indica una activación indefinida.
- Interfaz en inglés y español, según el idioma del Mac.
- Licencia MIT, guía de contribución y README en inglés.
- Ventana con el estilo de Ajustes del Sistema, hecha con componentes nativos que siguen el aspecto de cada versión de macOS.
- Duraciones ordenadas de la más larga a la más corta.
- Sección «Acerca de» con la versión, el código en GitHub, cómo contribuir y la licencia.
- Compatible con macOS 14 o posterior.
- Iconos nuevos para la app, la barra de menús y la ventana.
- Inicio con la sesión mediante `SMAppService`.

### Cambios respecto de Caffeine

- La app se llama Macchiato, también en AppleScript.
- El menú de la barra contiene sólo acciones rápidas.
- Ya no pide el permiso de Accesibilidad.
- Se quitan «Help & Feedback» y sus enlaces a IntelliScape.
- El bloqueo de suspensión se libera mientras otro usuario de macOS usa la pantalla.
- Las notificaciones usan el identificador de Macchiato y llevan la duración en `object`.
