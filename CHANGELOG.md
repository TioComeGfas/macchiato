# Changelog

## Sin publicar

### Añadido

- Migración de Caffeine 1.1.4 a Swift: icono en la barra de menús, activación con duración, preferencias, AppleScript y notificaciones distribuidas.
- Inicio con la sesión mediante `SMAppService`.

### Cambios respecto de Caffeine

- Ya no pide el permiso de Accesibilidad.
- Se quitan «Help & Feedback» y sus enlaces a IntelliScape.
- El bloqueo de suspensión se libera mientras otro usuario de macOS usa la pantalla.
- Las notificaciones usan el identificador de Macchiato y llevan la duración en `object`.
