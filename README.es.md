# Macchiato

[English](README.md) · **Español**

Utilidad de barra de menús que impide que el Mac se suspenda, atenúe la pantalla o inicie el salvapantallas. Es la migración a Swift de [Caffeine](https://github.com/TioComeGfas/caffeine).

## Uso

La ventana principal se parece a Ajustes del Sistema y sigue el diseño de tu versión de macOS. Muestra el estado y el tiempo restante, permite encender, apagar o elegir una duración, y contiene la configuración: duración por defecto, inicio con la sesión, activación al abrir y si la ventana se muestra al abrir. La sección «Acerca de» enlaza a este repositorio. Al cerrarla, la app sigue en la barra de menús:

- **Clic** en la taza: activa o desactiva. Taza vacía = el Mac puede suspenderse. Con café, no se suspende; la carga baja con el tiempo restante y el rayo indica que es indefinido.
- **Clic derecho, ⌘-clic o ⌃-clic:** acciones rápidas: «Activate for», abrir la ventana y salir.
- **Doble clic rápido**, o volver a abrir la app: ventana principal.

No necesita el permiso de Accesibilidad. No impide la suspensión al cerrar la tapa ni al elegir Suspender.

## Automatización

```applescript
tell application "Macchiato"
    turn on            -- indefinidamente
    turn on for 3600   -- segundos
    get active
    turn off
end tell
```

macOS pide el permiso de Automatización la primera vez. La app también publica las notificaciones distribuidas `cl.tiocomegfas.app.macchiato.activation` (con los segundos en `object`, `-1` si es indefinida) y `cl.tiocomegfas.app.macchiato.deactivation`.

## Desarrollo

Funciona en macOS 14 o posterior. Para compilarla se necesita Xcode 27.3. No tiene dependencias externas. Cómo compilar, probar, traducir y proponer cambios está en [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia y créditos

Licencia [MIT](LICENSE). Basado en Caffeine, de Tomas Franzén (Lighthead Software) y Michael Jones (IntelliScape Computer Solutions), también con licencia MIT: ver [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Es un proyecto independiente, sin relación con ellos.
