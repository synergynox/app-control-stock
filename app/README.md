# App Control Stock (Power Apps)

Código de la app de lienzo **App Control Stock**. Formato tableta (pantalla ancha) para el navegador del PC (D-8). Solo controles clásicos. Las pantallas se construyen por fases ([plan-lanzamiento.md](../docs/plan-lanzamiento.md)). Hechas: fórmulas, `scrStock`, `scrArticulo`, `scrBuscar`, `scrArticuloEdit`, `scrEntrada`, `scrSalida`, `scrAlbaranes`, `scrProveedorNuevo`, `scrMovimiento` y `scrRecuento`.

| Fichero | Qué es | Fase |
|---|---|---|
| `App.Formulas.fx` / `App.Formulas.es.fx` | Fórmulas con nombre: colores, `nfEsAdmin` (permisos, D-5), valores fijos (`nfIdStockSynergy`, Jobs `1111` y `6969`, margen 40 %) y `nfLugaresOcultos`. La versión `.es` la genera `Generar-Formulas.ps1`, que también cambia el punto decimal por coma | 1 |
| `scrStock.pa.yaml` | Inicio (CU-01): carga los artículos en `colArticulos` (4 bloques por el primer carácter del código, una vez por sesión), con stock, aviso, valor y equivalencia kg ↔ medida (D-4). Filtros por concepto o código, lugar y grupo, «Solo con aviso» y «Ver descatalogados». Resumen por lugar; clic en un lugar filtra la lista | 1 |
| `scrArticulo.pa.yaml` | Ficha (CU-02): stock, datos, calculadora kg ↔ medida (con la medida del artículo o, en los genéricos, la que se escriba, D-22), pestañas Compras (sin STOCK synergy, filtro por proveedor) y Salidas, y botón «Recalcular» (flujo `StockRecalcular`). Lee los movimientos en `colArtMovs` (los 2.000 más recientes). Alta y edición: fase 2 | 1 y 2 |
| `scrBuscar.pa.yaml` | Buscar movimientos (CU-07): al entrar, los 2.000 últimos movimientos creados (D-31); General (nº exacto de albarán, factura o Job, y artículos al escribir; D-26; usa los índices de ALBARAN y Nº FACTURA), por proveedor en un rango de fechas (sin STOCK synergy, que supera el umbral de SharePoint) o por Job (material con coste y venta). Lee en `colBusMovs`; se entra con «Buscar movimientos» de `scrStock` | 1 |
| `scrArticuloEdit.pa.yaml` | Alta y edición de artículos (CU-03), solo administración: código nuevo comprobado en SharePoint y que no se cambia (D-3), concepto, medida, lugar y grupo con sugerencias de los valores existentes, stock mínimo, material, forma y medidas (D-21, D-22). Se entra con «+ Nuevo artículo» (`scrStock`) o «Editar» (`scrArticulo`) | 2 |
| `scrEntrada.pa.yaml` | Entrada (CU-04), solo administración: cabecera (fecha, proveedor sin STOCK synergy, albarán y/o factura) y líneas en `colEntLineas` (artículo, cantidad, precio con el último propuesto, dto., margen 40 %, destino almacén o Job con trabajador). Job no ABIERTO: aviso y confirmación (D-6). Guarda una fila por línea; el stock lo recalcula el flujo. Se entra con «+ Entrada» de `scrStock` | 2 |
| `scrSalida.pa.yaml` | Salida (CU-05), solo administración, como un parte: fecha, Job (botón 6969) y trabajador; líneas en `colSalLineas` con artículo, cantidad, último precio neto (editable; obligatorio si no hay compras), margen y extra. Chapas y macizos: medida de la pieza → kg. Avisos con confirmación: Job no ABIERTO (una vez por Job) y stock después ≤ 0 o ≤ mínimo (D-1, D-6). Guarda con STOCK synergy (D-13). Se entra con «− Salida» de `scrStock` o «Sacar» de la ficha | 2 |
| `scrAlbaranes.pa.yaml` | Albaranes pendientes (CU-06, D-10), solo administración: proveedor y fecha desde (12 meses por defecto), albaranes sin factura agrupados en `colAlbMovs`, se marcan (`colAlbSel`), se corrige el precio si hace falta y se escribe el nº de factura una vez. Se entra con «Albaranes» de `scrStock` | 2 |
| `scrProveedorNuevo.pa.yaml` | Alta de proveedor (D-24): CIF obligatorio (en `Title`), nombre y descuento por defecto (%), con los parecidos para no duplicar. Desde el «+» de `scrEntrada` y `scrAlbaranes`; vuelve con el proveedor elegido | 2 |
| `scrMovimiento.pa.yaml` | Editar un movimiento guardado (D-25): todo menos el artículo, sin borrar. Desde el lápiz de `scrArticulo`, `scrBuscar` y `scrAlbaranes` (solo administración) | 2 |
| `scrRecuento.pa.yaml` | Recuento (CU-08, CU-09, D-33): filtro por lugar, grupo y stock (≠ 0, solo 0 o todos), PDF para contar (flujo `StockPDF`, todos), columna Contado y Regularizar (administración): recalcula los contados con `StockRecalcular`, enseña el resumen y crea las filas al Job 1111. Lo contado se guarda en `colRecContado`. Se entra con «Recuento e impresión» de `scrStock` | 3 |

## Montaje en Power Apps Studio

1. **App nueva:** Crear > Aplicación de lienzo en blanco, formato **Tableta**. Nombre: `App Control Stock`.
2. **Datos:** SharePoint > sitio CONTROLTRABAJOSTALLER > `ARTICULOS ALMACEN`, `ENTRADAS ALMACEN`, `PROYECTOS`, `PROVEEDORES`, `PRECIOS HORAS`, `MATERIALES` y `ADMIN ALMACEN`.
   **Flujos:** panel Power Automate > Agregar flujo > `StockRecalcular` y `StockPDF` ([pdf/flujo-StockPDF.md](../pdf/flujo-StockPDF.md)), además de ([guía, sección 4](../stock/flujo-StockTotales.md)). Sin él, el botón «Recalcular» de `scrArticulo` sale en rojo.
3. **Configuración > General > Límite de filas de datos:** `2000`.
4. **Fórmulas:** App > propiedad **Formulas**: pega `App.Formulas.es.fx` (Studio en español) o `App.Formulas.fx` (en inglés).
5. **Pantallas:** copia cada `.pa.yaml` y pégalo en la vista de árbol (clic derecho sobre la lista de pantallas > **Pegar**). Pega todas antes de revisar errores, porque se llaman entre sí.
6. **App > StartScreen:** `=scrStock`. Borra `Screen1`.
7. Guarda y publica.

## Colecciones

| Colección | Dónde se carga | Qué tiene |
|---|---|---|
| `colArticulos` | `scrStock`, botón Recargar (al entrar, si está vacía) | Todos los artículos con las columnas de ARTICULOS ALMACEN que usa la app, más `Lugar`, `Grupo`, `Stock`, `Rho`, `Aviso` (0, 1 naranja, 2 rojo), `Valor`, `Oculto`, `PesoUnidad` y `Equivalencia`. La usan también `scrArticulo` y las pantallas de entrada y salida |
| `colMateriales` | Igual | MATERIALES: `ID`, `Title`, `PesoEspecifico` |
| `colTrabajadores` | `scrEntrada`, `scrSalida` y `scrMovimiento`, al entrar (una vez) | PRECIOS HORAS: `ID` y `NOMBRE` de los que tienen `PARTES TRABAJO` = True y `BAJA` = False (D-30) |
| `colSalCompras` | `scrSalida`, al elegir artículo | Compras del artículo de los últimos 12 meses, para el precio medio (D-30) |
| `colArtMovs` | `scrArticulo`, al entrar y tras «Recalcular» | Movimientos del artículo (filtro por `CODIGO.Value`, delegable). Sin orden en la consulta, porque ordenar en ENTRADAS ALMACEN supera el umbral de 5.000: `galArtMovs` ordena por fecha. Máximo 2.000 movimientos; si hay más, avisa |
| `colBusMovs` | `scrBuscar`, botón Buscar | Movimientos del proveedor (con rango de fechas) o del Job. Máximo 2.000; si hay más, avisa |

Si un bloque de carga llega a 2.000 artículos, la app avisa: hay que partir ese bloque en `btnStoCargar`.

## Convenciones (heredadas de App Taller)

- Las columnas se escriben con el nombre interno; Studio las muestra con el visible. Si un nombre interno empieza por `_`, Studio no lo reconoce y se usa el visible.
- En los `.pa.yaml`, una fórmula que contenga `: ` (por ejemplo `{Value: …}` o `"Total: "`) va en bloque `|-`; en una sola línea, YAML la confunde con una clave.
- Los ficheros `.pa.yaml` usan siempre la sintaxis inglesa (`,`). Las fórmulas que se escriben a mano en un Studio en español usan `;` y `;;`, y los decimales llevan coma.
- Números con formato es-ES (coma decimal). Al leer una casilla: `Value(Substitute(txt.Text, ".", ","), "es-ES")`, para que el punto valga como coma (D-29).
- `<>` no es delegable en SharePoint: va en un `Filter` exterior.
- Filtrar por el Id de un lookup (`CODIGO.Id = …`) **no** es delegable (aviso amarillo): se filtra por su valor, `CODIGO.Value = varArticulo.CODIGO`, como `'JOB NUMBER'.Value` en App Taller.
- No se usan las columnas calculadas (`SALIDA COSTE`, `coste SY`): el coste se calcula con `CANTIDAD × PRECIO × (1 − DESCUENTO)`.
- De PRECIOS HORAS solo se muestra `NOMBRE`; nunca columnas de coste ni datos personales.
- Si cambias algo en Studio, copia el código de la pantalla (clic derecho > **Ver código**) y actualiza aquí el fichero.
