# Undertale en Español — lanzador para Xbox / Microsoft Store

Este mod lanza **Undertale 1.1 (versión Microsoft Store / Xbox)** usando un `data.win` traducido al español. El lanzador reemplaza la copia temporal de `data.win` que crea el juego al iniciarse, para que cargue el texto traducido.

> Este repositorio **no incluye** el archivo `data.win` traducido. Debes generarlo tú con el parche del proyecto [Undertale Spanish](https://www.undertale-spanish.com/index.html) a partir de tu copia legítima del juego.

## Requisitos

- Windows 10 u 11.
- Undertale instalado desde **Microsoft Store / Xbox** (paquete `8-4Ltd.Undertale-Windows10`). No aplica a la versión de Steam.
- PowerShell 5.1 (viene incluido en Windows; no hay que instalar nada).
- El `data.win` traducido obtenido con el parche indicado arriba.
- Cerrar Undertale antes de ejecutar el lanzador.

## Preparación

1. Obtén el parche en <https://www.undertale-spanish.com/index.html> y aplica el procedimiento del sitio para conseguir tu `data.win` traducido.
2. Copia ese `data.win` en la **carpeta raíz de este mod**, junto a `Iniciar-UTES.bat` y `Iniciar-UTES.ps1`:

   ```text
   UndertaleEnEspañolXbox\
   ├── Iniciar-UTES.bat
   ├── Iniciar-UTES.ps1
   ├── data.win          <-- el archivo traducido va aquí
   └── (archivos .lnk antiguos, ya no se usan)
   ```

3. Si el juego está abierto, ciérralo.

## Uso

Haz doble clic en **`Iniciar-UTES.bat`**.

El proceso es:

1. Comprueba que `data.win` esté en la raíz.
2. Busca la aplicación UNDERTALE entre las apps instaladas y la lanza con la app de Microsoft/Xbox.
3. Antes de lanzarla, elimina `%LOCALAPPDATA%\Temp\IXP000.TMP` (y `%TEMP%\IXP000.TMP` si aplica) para evitar restos de ejecuciones anteriores.
4. Espera a que aparezca una carpeta `IXP###.TMP` nueva en Temp (hasta 120 s).
5. Espera a que `data.win` dentro de esa carpeta no esté bloqueado (hasta 30 s).
6. Copia el `data.win` traducido encima del del juego y verifica que el tamaño coincida (hasta 30 s de reintentos).
7. Muestra `Listo`. Si la partida sigue en inglés, ciérrala y ábrela de nuevo: el juego lee `data.win` al iniciar.

### Parámetro opcional

El `.bat` reenvía los argumentos al script, por ejemplo:

```bat
Iniciar-UTES.bat -Force
```

`-Force` solo evita el aviso cuando se detectan varias carpetas `IXP###.TMP` a la vez; en ese caso se usa la más reciente.

## Archivos

| Archivo | Función |
| --- | --- |
| `Iniciar-UTES.bat` | Envoltorio para doble clic; ejecuta el `.ps1` con `ExecutionPolicy Bypass` y muestra errores. |
| `Iniciar-UTES.ps1` | Lógica completa: limpieza, lanzamiento, detección, espera y copia. |
| `data.win` | Archivo traducido. No incluido; debe generarse con el parche y colocarse en la raíz. |
| `UNDERTALE.lnk`, `IXP000.TMP - Acceso directo.lnk` | Accesos directos antiguos. Si aún están, **ya no se usan**: pueden ignorarse o borrarse. |

## Comprobaciones y tiempos de espera

- Error si falta `data.win` en la raíz.
- Error si no se puede eliminar la carpeta IXP anterior.
- Error si no aparece ninguna carpeta IXP en 120 s.
- Error si `data.win` sigue bloqueado después de 30 s.
- Error si la copia no se completa en 30 s.
- Cualquier fallo muestra `ERROR: ...` y termina con código 1; el `.bat` avisa con `Termino con errores (codigo 1)`.

**No se crea copia de seguridad** (`data.win.orig`): el archivo temporal del juego se sobrescribe directamente. Para volver al inglés, cierra el juego y elimina `%LOCALAPPDATA%\Temp\IXP000.TMP`; la próxima vez el juego recreará su archivo original.

## Solución de problemas

| Mensaje | Causa / solución |
| --- | --- |
| `No se encontro el data.win traducido` | Copia el `data.win` del parche en la raíz del mod. |
| `No se pudo eliminar ... IXP000.TMP` | Cierra Undertale y vuelve a intentarlo; otro proceso está usando la carpeta. |
| `No se detecto ninguna carpeta IXP*.TMP nueva` | Comprueba que Undertale esté instalado desde Microsoft Store/Xbox y que la app se abra al ejecutar el lanzador. |
| `data.win nunca quedo disponible` / `No se pudo reemplazar` | Cierra el juego y vuelve a ejecutar el `.bat`. |
| El juego sigue en inglés | Cierra la partida y vuelve a abrirla; el idioma se carga al iniciar. |

## Nota

Este proyecto solo automatiza el reemplazo del archivo temporal. No incluye archivos del juego ni modifica la instalación de Undertale. Usa el parche oficial con una copia legítima del juego.
