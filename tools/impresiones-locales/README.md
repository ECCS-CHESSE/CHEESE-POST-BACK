# Agente de impresoras de Windows

Se ejecuta en la PC de la sucursal, con el usuario que tiene instaladas las impresoras. No se ejecuta en el contenedor ni en el back de la nube. Requiere Windows PowerShell y Node.js 22 o posterior. No utiliza paquetes npm ni QZ Tray.

## Iniciar

Desde PowerShell, en esta carpeta:

```powershell
# Desarrollo
.\iniciar.ps1

# Ambiente publicado: sustituir por el origen HTTPS real del FRONT (sin ruta ni barra final)
.\iniciar.ps1 -Origen 'https://tu-punto-de-venta.example.com'
```

Si la política de PowerShell impide iniciar el script, ejecutar directamente:

```powershell
$env:IMPRESORAS_ORIGENES = 'https://tu-punto-de-venta.example.com'
node .\agente.cjs
```

Mantener el proceso en ejecución. Abrir Configuración > Impresoras en el front. Permitir el acceso a la red/equipo local si Chrome o Edge lo solicitan. El sitio publicado debe utilizar HTTPS. No hace falta abrir el puerto en el firewall para otras computadoras: el agente escucha exclusivamente en 127.0.0.1:17891.

El origen debe coincidir exactamente con el del navegador. Se pueden permitir varios separándolos por comas en IMPRESORAS_ORIGENES. No usar comodines. Las solicitudes sin un origen autorizado se rechazan, incluidas visitas directas a la URL del agente.

## Comportamiento

- GET /printers consulta Win32_Printer y devuelve nombres y estado sin conexión reportado por Windows. Incluye impresoras virtuales y compartidas instaladas; el usuario debe elegir las térmicas correspondientes.
- GET /configuration devuelve la asignación guardada, o valores vacíos la primera vez.
- POST /configuration valida que ambas impresoras sigan instaladas antes de guardar.
- La asignación se guarda en %LOCALAPPDATA%\CheesePizza\impresoras.json y permanece al reiniciar el agente. Es por usuario de Windows/equipo, compartida por los navegadores autorizados de ese usuario.
- Se pueden asignar ambos destinos a una misma impresora si se necesita. Una impresora marcada sin conexión se puede guardar para usarla al reconectarla.
- El ID de PC sigue disponible en la pantalla existente /controlventas/config; este módulo administra exclusivamente impresoras.

Esta entrega lista y guarda impresoras. Todavía no envía trabajos ni imprime tickets. El siguiente paso es implementar el envío ESC/POS por destino y probarlo con las térmicas reales; Windows no garantiza el estado físico de la impresora.

## Validación

```powershell
node --test .\agente.test.cjs
```

Las pruebas usan un catálogo simulado y un archivo temporal. Para comprobar Windows real, iniciar el agente en la sucursal, actualizar la lista, guardar dos selecciones, recargar y verificar que se conservan.

Referencias: [Win32_Printer](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-printer), [acceso local desde Chrome](https://developer.chrome.com/blog/local-network-access).
