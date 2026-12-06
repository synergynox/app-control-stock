# Flujo `StockPDF`

Convierte a PDF el listado del recuento que monta la app (CU-08, D-16), lo guarda en el OneDrive de **workshop@synergynox.com** y devuelve un enlace para abrirlo e imprimirlo. Es el mismo patrón que `PresupuestoPDF` de `prueba-presupuesto`, que funciona en producción.

- **Dónde:** dentro de la solución **App Control Stock**, junto a los flujos `StockTotales…`.
- **Cuenta:** créalo con la sesión iniciada como **workshop@synergynox.com**. Las conexiones de OneDrive serán de esa cuenta, aunque lo ejecute otra persona desde la app.
- **Nombre:** `StockPDF`, sin espacios ni guiones, porque la app lo llama por ese nombre.
- Solo usa el conector estándar **OneDrive for Business**: no necesita licencia Premium.

## Antes de empezar

En el OneDrive de workshop, crea la carpeta `Recuentos PDF` y, dentro, la subcarpeta `temp`.

## Pasos

1. En la solución: **+ Nuevo > Automatización > Flujo de nube > Instantáneo**. Nombre `StockPDF`, desencadenador **Cuando Power Apps llama a un flujo (V2)**.
2. En el desencadenador, añade dos entradas de tipo **Texto**, en este orden:
   - `Clave` (por ejemplo `Recuento_TORNO`)
   - `Html`
3. **OneDrive for Business > Crear archivo**. Renómbralo `Crear HTML temporal`.
   - Ruta de la carpeta: `/Recuentos PDF/temp`
   - Nombre de archivo, por **fx**: `concat(triggerBody()['text'], '-', guid(), '.html')`
   - Contenido del archivo: **rayo** > **Html** del desencadenador

   > En **Nombre de archivo** solo debe ir la expresión. Si se añade también la ficha **Html**, el nombre del archivo es todo el HTML y OneDrive lo rechaza («The provided workflow action input is not valid»).
   >
   > En el desencadenador V2, la primera entrada de texto es `triggerBody()['text']` y la segunda `triggerBody()['text_1']`.
4. **OneDrive for Business > Convertir archivo**. Renómbralo `Convertir a PDF`.
   - Archivo: **rayo** > **Id** de `Crear HTML temporal`
   - Tipo de destino: `PDF`
5. **OneDrive for Business > Crear archivo**. Renómbralo `Guardar PDF`.
   - Ruta de la carpeta: `/Recuentos PDF`
   - Nombre de archivo, por **fx**: `concat(triggerBody()['text'], '_', formatDateTime(convertFromUtc(utcNow(), 'Romance Standard Time'), 'yyyyMMdd-HHmm'), '.pdf')`
   - Contenido del archivo: **rayo** > **Contenido del archivo** de `Convertir a PDF`
6. **OneDrive for Business > Eliminar archivo**. Renómbralo `Borrar HTML temporal`.
   - Archivo: **rayo** > **Id** de `Crear HTML temporal`
7. **OneDrive for Business > Crear vínculo para compartir por ruta de acceso**. Renómbralo `Enlace al PDF`.
   - Ruta de acceso del archivo: **rayo** > **Ruta de acceso** de `Guardar PDF`
   - Tipo de vínculo: `Ver`
   - Ámbito del vínculo: `Organización` (así lo abre cualquiera de la empresa con su cuenta)

   > Hay dos acciones casi iguales: **Crear vínculo para compartir** (pide el **Id**) y **… por ruta de acceso** (pide la **ruta**). Si a la de ruta se le pasa el Id (`b!…`), falla con «File or folder not found» (NotFound), aunque el PDF ya se haya guardado.
8. **Responder a una aplicación o flujo de Power Apps**. Añade una salida de tipo **Texto**:
   - Nombre: `enlace`
   - Valor: **rayo** > **Web URL** de `Enlace al PDF`
9. **Guardar** y **Publicar**.

Renombra cada acción en cuanto la añadas, con el nombre exacto y sin tildes, como en los flujos `StockTotales…`.

## Añadirlo a la app

En Power Apps Studio: panel **Power Automate** (icono de la izquierda) > **+ Agregar flujo** > `StockPDF`. El botón **PDF para contar** de `scrRecuento` lo llama así:

```
StockPDF.Run(<clave>, lblRecHtml.Text)
```

y abre el enlace que devuelve con `Launch`.

## Qué contiene el PDF

- Encabezado: «Recuento de almacén», fecha, filtros (lugar, grupo y stock: ≠ 0, solo 0 o todos) y número de artículos, con huecos para «Contado por» y «Firma».
- Tabla: código, concepto, medida, stock del sistema, equivalencia en m² o metros (chapas y macizos, D-4) y la columna **Contado** en blanco. La cabecera de la tabla se repite en cada página.

## Limitaciones de la conversión con OneDrive

Las mismas que en presupuestos (D-39 de `prueba-presupuesto`): maqueta con tablas y CSS en `<style>`, sin flexbox ni grid, sin fondos de color y sin numeración de páginas. Sí repite la cabecera de la tabla (`thead`) en cada página.

## Notas

- Cada impresión crea un PDF nuevo con fecha y hora en el nombre (`Recuento_TORNO_20261205-1030.pdf`): queda el historial de los recuentos.
- Si el flujo falla antes del paso 6, puede quedar algún `.html` en `temp`: se puede borrar a mano.
