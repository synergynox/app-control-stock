# Modelo de datos

Columnas que lee y escribe la app, columnas y listas nuevas, y fórmulas. La estructura de las listas existentes está en [estructura-tablas.md](estructura-tablas.md).

> **Cuidado con ARTICULOS ALMACEN:** LUGAR es `Campo1` y GRUPO es `LUGAR`. Los lookups de ENTRADAS ALMACEN (`CODIGO`, `PROVEEDOR`, `TRABAJADOR`) tienen el mismo nombre interno que el visible.

## Listas

| Lista | Uso en la app | Escribe |
|---|---|---|
| ARTICULOS ALMACEN | Catálogo, stock guardado y datos de planchas y macizos | App (alta y edición) y flujo StockTotales (stock y precio) |
| ENTRADAS ALMACEN | Movimientos de entrada y salida | App (filas nuevas, nº de factura y precio) |
| PROYECTOS | Elegir el Job y comprobar `ESTADO0` | No |
| PROVEEDORES | Elegir el proveedor y proponer su descuento | App: solo alta con nombre y `% DESCUENTO POR DEFECTO` en %, 10 = 10 % (D-24) |
| PRECIOS HORAS | Elegir el trabajador: `NOMBRE`, solo de los que tienen `PARTES TRABAJO` = True y `BAJA` = False (D-30) | No |
| MATERIALES (nueva) | Peso específico por material | Negocio, a mano |
| ADMIN ALMACEN (nueva) | Permisos | Negocio, a mano |

## Columnas nuevas en ARTICULOS ALMACEN

Se añaden; no se toca ninguna columna existente. Las crea `scripts/03-Columnas-Listas.ps1`. Existen en las copias de prueba `ARTICULOS ALMACEN PRUEBA`, `MATERIALES PRUEBA` y `ADMIN ALMACEN PRUEBA` (21/11/2026) y en las listas reales (25/11/2026).

| Visible | Interno | Tipo | Escribe | Uso |
|---|---|---|---|---|
| Stock actual | `StockActual` | Number (3 decimales) | Flujo | Σ entrada − Σ salida (D-15) |
| Último precio | `UltimoPrecio` | Number (4 decimales) | Flujo | Precio neto de la última compra real |
| Último proveedor | `UltimoProveedor` | Text (255) | Flujo | Proveedor de esa compra |
| Fecha stock | `FechaStock` | DateTime | Flujo | Cuándo se recalculó |
| Stock mínimo | `StockMinimo` | Number | Administración | Umbral del aviso (D-1). Vacío = sin aviso de mínimo |
| Material | `Material` | Lookup → MATERIALES | Administración | Solo chapas y macizos |
| Forma | `Forma` | Choice | Administración | `CHAPA`, `CILINDRO`, `RECTANGULO` o vacía (D-21). Vacía = no se convierte kg ↔ medida |
| Espesor / Ø / lado (mm) | `Medida1` | Number | Administración | Espesor de la chapa, diámetro del cilindro o primer lado del rectángulo |
| Ancho (mm) | `Medida2` | Number | Administración | Segundo lado del rectángulo. En chapa y cilindro no se usa |

Cargados el 30/11/2026 con `scripts/08-Cargar-Formas.ps1`: 404 artículos (374 con medidas y 30 genéricos sin medidas, D-22). Gomas, hexagonales y pletina de retales (25) quedan sin forma.

## Lista nueva MATERIALES

| Visible | Interno | Tipo | Ejemplo |
|---|---|---|---|
| Título | `Title` | Text | `Inox`, `Hierro`, `Alu`, `Latón`, `Bronce B12`… |
| Peso específico | `PesoEspecifico` | Number (3 decimales) | kg/dm³ (= g/cm³). Cargados el 30/11/2026 con la tabla de negocio: Delrin 1,42 · Inox 8,0 · Titanio 4,51 · Alu 2,7 · Hierro 7,874 · Bronce B12 8,8 · Duplex 7,8 · Super duplex 7,8 · CuNi 8,9 · Bronce B7 8,7 · Bronce aluminio 7,7 · Nitronic 50 7,88 · Inconel 8,19 · Latón 8,46 · Naval "A" 7,85 · Cobre 8,96 · Plomo 11,34 · Contrachapado madera 0,6 · Contrachapado poplar 0,44 · Celotex 0,032 · Intumex 1,0 · Nylon 1,14 · Nilatron 1,6 · PVC 1,4 · Teflon PTFE 2,2 · Metacrilato 1,19 · PEEK 1,3 · Vesconite 1,3 |

## Lista nueva ADMIN ALMACEN

| Visible | Interno | Tipo | Uso |
|---|---|---|---|
| Título | `Title` | Text (255) | Correo en minúsculas. Una fila por cuenta de administración |

La leen todos; la editan solo negocio. Los correos no van al repositorio.

## Qué escribe la app en ENTRADAS ALMACEN

| Columna | Interno | Entrada a almacén | Entrada directa a Job | Salida desde stock | Regularización |
|---|---|---|---|---|---|
| FECHA | `FECHA` | Fecha del albarán o factura | ídem | Fecha del parte | Fecha del recuento |
| CODIGO | `CODIGO` (lookup) | Artículo | Artículo | Artículo | Artículo |
| CANTIDAD ENTRADA | `CANTIDAD` | Cantidad | Cantidad | — | Si se contó de más |
| CANTIDAD SALIDA | `CANTIDADSALIDA` | — | = entrada | Cantidad | Si se contó de menos |
| PRECIO | `PRECIO` | Precio de compra | Precio de compra | Precio medio de 12 meses o último (D-30) | Último precio |
| DESCUENTO | `DESCUENTO` | Del documento | ídem | 0 (el último precio ya es neto) | 0 |
| ALBARAN | `ALBARAN` | Si hay | Si hay | — | — |
| Nº FACTURA | `N_x00ba_FACTURA` | Si hay | Si hay | — | — |
| PROVEEDOR | `PROVEEDOR` (lookup) | Proveedor real | Proveedor real | `STOCK synergy` | `STOCK synergy` |
| JOB NUMBER | `PROYECTO` | — | Job | Job | `1111` |
| TRABAJADOR | `TRABAJADOR` (lookup) | — | Si se sabe | Quien lo saca | — |
| MARGEN | `Campo1` | 0,40 | 0,40 | 0,40 | 0,40 |
| EXTRA DESCRIPCION | `EXTRADESCRIPCION` | Opcional | Opcional | Opcional | «Regularización recuento dd/mm/aaaa» |

Las columnas calculadas (`ENTRADA COSTE`, `coste SY`, `SALIDA COSTE`) no se escriben. La app tampoco las lee: el coste se calcula con la fórmula, como en App Taller.

## Fórmulas

### Stock

```
StockActual = Σ CANTIDAD − Σ CANTIDADSALIDA   (todas las filas del artículo; vacío = 0)
```

### Último precio de compra (D-13)

Es la fila del artículo más reciente (por `FECHA` y, si hay empate, por `ID`) que cumple dos condiciones: `CANTIDAD > 0` y proveedor distinto de `STOCK synergy`.

```
UltimoPrecio = PRECIO × (1 − DESCUENTO)
```

Si no hay ninguna compra, queda vacío y la app pide escribir el precio.

### Coste y venta de una fila

```
Coste entrada = CANTIDAD × PRECIO × (1 − DESCUENTO)
Coste salida  = CANTIDADSALIDA × PRECIO × (1 − DESCUENTO)
Venta salida  = Coste salida × (1 + Campo1)
```

### Avisos

```
Job no abierto  = PROYECTOS.ESTADO0 del Job <> "ABIERTO"                 (D-6)
Stock agotado   = StockActual (después del movimiento) <= 0              (D-1)
Stock bajo      = StockMinimo no vacío y StockActual <= StockMinimo      (D-1)
```

### Kilos ↔ medida (D-4, D-21)

`ρ` = `MATERIALES.PesoEspecifico` en kg/dm³. Las medidas `Medida1` y `Medida2` van en mm.

| Forma | Peso por unidad de medida | Unidad |
|---|---|---|
| CHAPA | `Medida1 × ρ` | kg/m² |
| CILINDRO | `π/4 × Medida1² × ρ / 1000` | kg/m |
| RECTANGULO | `Medida1 × Medida2 × ρ / 1000` | kg/m |

```
Medida equivalente del stock = StockActual (kg) / peso por unidad   → m² o metros
Kg de una salida por medida  = largo (m) × ancho (m) × peso por m²  (chapa)
                             = largo (m) × peso por m               (resto)
```

Ejemplos: chapa de hierro de 5 mm → 5 × 7,874 = 39,37 kg/m², y un trozo de 1 × 0,5 m pesa 19,69 kg. Cilindro de inox de Ø50 → π/4 × 50² × 8,0 / 1000 = 15,71 kg/m.

## Rendimiento y delegación

- ENTRADAS ALMACEN tiene más de 32.000 filas y `Sum` no se delega en SharePoint. Por eso el stock se lee de `StockActual` (D-15).
- El historial de un artículo y las búsquedas por proveedor o por Job filtran por el **valor del lookup** (`CODIGO.Value`, `PROVEEDOR.Value`, `PROYECTO.Value`), que es delegable. Por el Id (`CODIGO.Id = …`) **no** delega en Power Apps: solo mira las 2.000 filas más antiguas. En Power Automate sí se filtra por `CODIGOId`. `CODIGO`, `PROVEEDOR` y `PROYECTO` están indexadas (21/11/2026). Si un filtro devuelve más de 2.000 filas, se limita por rango de fechas.
- ARTICULOS ALMACEN tiene **4.544 artículos** (21/11/2026), más del límite de 2.000 filas. No se carga entero en una colección: se busca con filtros delegables sobre `CODIGO` y `CONCEPTO`, que están indexadas, o se carga por bloques de ID como `colHistorico` en App Taller. Los artículos con LUGAR `descatalogado` o `CANCELADO` se pueden dejar fuera de las búsquedas por defecto.
- PROVEEDORES (855) y PRECIOS HORAS (161) caben en una colección.
- ENTRADAS ALMACEN rechaza (umbral de 5.000) cualquier consulta que no se pueda resolver con un índice que deje menos de 5.000 filas: por STOCK synergy (más de 13.000 filas), solo por fechas (`FECHA` no está indexada) u ordenando en la consulta. Por eso la búsqueda por proveedor no incluye STOCK synergy y las consultas no ordenan: se ordena en la galería (30/11/2026).
