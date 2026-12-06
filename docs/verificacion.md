# Verificación

Pruebas por fase. Si cambia una regla, actualiza sus pruebas. Las pruebas de escritura se hacen con artículos de prueba (código `PRUEBA…`, concepto `PRUEBA APP`) en las listas reales; al terminar se borran sus movimientos y el artículo (D-23).

## Fase 0 · Preparación

| ID | Prueba | Resultado esperado |
|---|---|---|
| V-0.1 | Ejecutar la carga inicial y comparar `StockActual` de 20 artículos con Σ `CANTIDAD` − Σ `CANTIDADSALIDA` sacado de un CSV exportado | Coinciden todos |
| V-0.2 | `UltimoPrecio` de 10 artículos con compras de varios proveedores y salidas de STOCK synergy | Es el neto de la última compra real |
| V-0.3 | Crear una fila de entrada de prueba | `StockActual` y `FechaStock` se actualizan en menos de 5 min |
| V-0.4 | Borrar la fila de prueba y lanzar `StockTotalesLote` | El stock vuelve al valor anterior |
| V-0.5 | Después de los cambios, abrir App Taller | Los totales de material de los Jobs no cambian |

## Fase 1 · Consulta

| ID | Prueba | Resultado esperado |
|---|---|---|
| V-1.1 | Filtrar por lugar `JUMEC` y por un grupo | Solo salen los artículos de ese lugar y grupo |
| V-1.2 | Artículo con stock negativo, otro ≤ mínimo, otro con stock 0 sin mínimo y otro positivo sin mínimo | Rojo, naranja, gris y normal (D-20) |
| V-1.3 | Chapa de hierro de 5 mm con 393,7 kg, y cilindro de inox de Ø50 con 157,1 kg | Equivalencias de 10 m² y 10 m (D-21) |
| V-1.8 | Ficha de un artículo genérico (`5005` macizo inox 316 redondo): escribir Ø 50 mm y 15,71 kg | La calculadora da 15,71 kg/m y 1.000 mm (D-27, D-22) |
| V-1.4 | Historial de un artículo, filtrado por proveedor | Solo compras de ese proveedor, sin STOCK synergy |
| V-1.5 | Entrar con una cuenta que no está en ADMIN ALMACEN | No hay botones de alta, entrada, salida, albaranes ni regularizar |
| V-1.6 | Buscar por el Job 6969 y por Astilleros de Mallorca (más de 3.000 filas) en los últimos 3 meses | Salen todas las filas, sin aviso de delegación ni de umbral. STOCK synergy no está en la lista de proveedores |
| V-1.7 | En la copia de prueba, cambiar a mano `StockActual` de un artículo y pulsar «Recalcular» en su ficha | Vuelve al valor correcto y `FechaStock` es la de ese momento |

## Fase 2 · Introducción

| ID | Prueba | Resultado esperado |
|---|---|---|
| V-2.1 | Alta de un artículo con un código existente (por ejemplo `8024`) | No deja guardar |
| V-2.1b | Alta de `PRUEBA1` (concepto `PRUEBA APP`, chapa de hierro de 5 mm), y después editar su stock mínimo | Se crea, sale en el stock con su equivalencia, y al editar el código no se puede cambiar |
| V-2.2 | Entrada a almacén de 100 unidades | El stock sube 100 |
| V-2.3 | Entrada directa a un Job de 100 unidades | Una fila con entrada y salida de 100; el stock no cambia |
| V-2.4 | Salida de 50 desde stock | Proveedor STOCK synergy, precio medio de 12 meses (o el último, si no hay compras), stock −50 (D-30) |
| V-2.5 | Salida a un Job CERRADO o PREFACTURADO | Aviso; guarda tras confirmar |
| V-2.6 | Salida que deja el stock en negativo | Aviso; guarda tras confirmar; stock negativo |
| V-2.7 | Salida de chapa por medida (1000 × 500 mm, 5 mm, hierro) | 19,69 kg (D-27) |
| V-2.8 | Asignar factura a dos albaranes de un proveedor | Todas sus filas tienen el nº de factura; los de otros proveedores no cambian |
| V-2.9 | Abrir un movimiento guardado | No hay botón de borrar y no se puede cambiar el artículo |
| V-2.10 | En una entrada, «+» junto al proveedor: escribir «suinbal» y un CIF existente (por ejemplo `B57668329`) | Salen los parecidos y el aviso del CIF; no deja crearlo sin CIF ni con un CIF o nombre que ya existen. Uno nuevo se crea y queda elegido en la entrada (D-24) |
| V-2.11 | Lápiz de un movimiento de prueba: cambiar la cantidad | Se guarda; al minuto el stock del artículo refleja el cambio. El artículo no se puede cambiar (D-25) |
| V-2.13 | En la ficha de una chapa con último precio, pieza 1000 × 500 mm | Sale el coste (kg × último precio) y la venta (× 1,40) (D-28) |
| V-2.14 | Botón Entrada y Salida en una fila del stock | Se abre la pantalla con ese artículo ya elegido (D-28) |
| V-2.15 | Escribir 2.5 en una cantidad o precio | Se guarda 2,5, no 25 (D-29) |
| V-2.16 | Salida: elegir 8024 | Precio por defecto = medio ponderado de 12 meses; debajo, «Última compra»; el cursor queda en la cantidad (D-30) |
| V-2.17 | Entrada o salida de cantidad −2 | Se guarda y el stock cambia en sentido contrario (D-30) |
| V-2.18 | Guardar una salida; después pulsar Volver con líneas sin guardar | Tras guardar la pantalla queda vacía; Volver avisa y la segunda vez descarta (D-30) |
| V-2.19 | Trabajador en una salida | Solo salen los que tienen partes de trabajo y no están de baja (D-30) |
| V-2.20 | En una salida, «Buscar en movimientos», buscar un Job y pulsar «Usar» en una fila | Vuelve a la salida con ese artículo elegido y las líneas anteriores siguen (D-30) |
| V-2.21 | Ficha de 8110: pestaña Todos y filtro por una palabra de la extra | Salen entradas y salidas por fecha con su extra; el filtro deja solo las que la contienen (D-30) |
| V-2.22 | Abrir «Buscar movimientos» | Salen los últimos movimientos creados, el más nuevo arriba (D-31); al filtrar por una palabra de la extra quedan solo los que la contienen |
| V-2.23 | En «Buscar movimientos», botones Entrada y Salida de una fila, y clic en su artículo | Se abre la entrada o la salida con ese artículo elegido, o su ficha (D-32) |
| V-2.12 | Buscar movimientos > General: un nº de albarán, un nº de factura y un Job | Salen sus filas, sin error de umbral. Al escribir parte de un concepto salen los artículos (D-26) |

## Fase 3 · Recuento

| ID | Prueba | Resultado esperado |
|---|---|---|
| V-3.1 | PDF del lugar TORNO, solo stock ≠ 0 | Solo esos artículos, con columna Contado y equivalencias |
| V-3.1b | Desplegable de stock en «Solo stock 0» y luego en «Todos» | Primero solo los artículos con stock 0; luego todos. El encabezado del PDF dice el filtro elegido |
| V-3.2 | Regularizar un artículo contado de menos y otro de más | Salida y entrada al Job 1111 con STOCK synergy; stock = contado |
| V-3.3 | Regularizar justo después de una salida, sin esperar al flujo | La app recalcula el artículo antes y la diferencia ya cuenta esa salida (D-33) |
