# Decisiones

Registro de las decisiones de diseño de la App Control Stock y de los puntos que siguen abiertos. Cuando se tome una decisión nueva, añádela aquí con la fecha.

## Decisiones tomadas

| # | Fecha | Decisión | Motivo |
|---|---|---|---|
| D-1 | 2026-11-21 | Aviso «queda poco» con una columna nueva `StockMinimo` por artículo: avisa si stock ≤ mínimo o stock ≤ 0. El stock puede quedar negativo | Pedido por negocio. Es más fiable que un 10 % automático. Los retales no se controlan |
| D-2 | 2026-11-21 | Regularización: si se cuenta menos, fila de **salida** al Job `1111`; si se cuenta más, fila de **entrada** con Job `1111`. Las dos con proveedor `STOCK synergy` y el último precio de compra | Pedido por negocio |
| D-3 | 2026-11-21 | El código de un artículo nuevo lo escribe administración; la app solo comprueba que no exista. Los códigos no se cambian y los antiguos se mantienen | Pedido por negocio |
| D-4 | 2026-11-21 | Kilos ↔ medida: el artículo guarda material, forma y medidas fijas (`Medida1`, `Medida2`), y la lista nueva `MATERIALES` guarda el peso específico. La app convierte en los dos sentidos | Las facturas vienen en kg; el taller da medidas y se cuenta sin pesar |
| D-5 | 2026-11-21 | Permisos con la lista nueva `ADMIN ALMACEN` (un correo por fila), como `ENCARGADOS TALLER` en App Taller. El resto de cuentas solo consulta e imprime | Se cambian las personas sin tocar la app |
| D-6 | 2026-11-21 | Avisa si el Job no está en `ABIERTO` (cualquier otro estado), y deja guardar tras confirmar | Pedido por negocio: puede que el Job ya esté facturado |
| D-7 | 2026-11-21 | El margen propuesto es siempre 40 % (`Campo1` = 0,40), editable en la fila | Pedido por negocio |
| D-8 | 2026-11-21 | La app se usa en PC (pantalla ancha) | Pedido por negocio |
| D-9 | 2026-11-21 | La búsqueda de precios muestra el historial de compras del artículo por proveedor: fecha, proveedor, precio, descuento y neto | Pedido por negocio: comparar proveedores |
| D-10 | 2026-11-21 | El nº de factura se asigna en una pantalla de albaranes pendientes: se elige el proveedor, se marcan los albaranes y se escribe el nº una vez | Menos trabajo que fila a fila |
| D-11 | 2026-11-21 | El PDF del recuento se filtra por lugar y grupo y tiene la opción «solo stock ≠ 0» | Pedido por negocio |
| D-12 | 2026-11-21 | La lectura automática de PDF de facturas y la integración con Contasimple quedan para después del lanzamiento (T-09, T-10). No se usan conectores Premium: se estudiará un script programado fuera de Power Automate | AI Builder y el conector HTTP son Premium. Primero, la app manual |
| D-13 | 2026-11-21 | La salida desde stock lleva proveedor `STOCK synergy` y el último precio de compra neto (sin contar las filas de STOCK synergy). Una compra directa a un Job es una sola fila con entrada y salida | Así se trabaja hoy |
| D-14 | 2026-11-21 | El material de uso de la empresa va al Job `6969` (gastos del taller) | Así se trabaja hoy |
| D-15 | 2026-11-21 | El stock y el último precio no se calculan en la app. Los guarda en ARTICULOS ALMACEN un flujo estándar que se dispara con cada fila de ENTRADAS ALMACEN, más un recálculo nocturno | ENTRADAS ALMACEN tiene más de 32.000 filas y `Sum` no se delega. Es el mismo patrón que D-17 de App Taller |
| D-16 | 2026-11-21 | El PDF se genera como en presupuestos: la app monta el HTML y un flujo lo convierte a PDF con OneDrive «Convertir archivo» | Es estándar y ya está probado (D-39 de `prueba-presupuesto`) |
| D-17 | 2026-11-21 | Repo propio (`APP CONTROL STOCK`, GitHub `synergynox/app-control-stock`) con el mismo método que `prueba-presupuesto` y `APP TALLER` | Proyecto independiente |
| D-18 | 2026-11-22 | El artículo `0000` («CONCEPTO 2», 5.200 movimientos) cuenta para el stock como cualquier otro artículo | Viene del traspaso de los artículos a SharePoint. Lo confirma negocio |
| D-19 | 2026-11-22 | No hay flujo nocturno de stock (cambia D-15). En ENTRADAS ALMACEN **no se borran filas ni se cambia el CODIGO**: los errores se corrigen con una fila nueva que compense, con nota en EXTRA DESCRIPCION. Recálculo completo con un script PnP desde el PC a final de año y antes de cada recuento. La ficha del artículo tiene un botón «Recalcular» | El nocturno con 4.544 artículos serían unas 68.000 acciones por noche, y Microsoft 365 permite unas 6.000 al día. Sin borrados ni cambios de código, el flujo de cada movimiento basta: cualquier movimiento nuevo del artículo vuelve a sumar todas sus filas |
| D-20 | 2026-11-25 | En la lista de stock (CU-01), **rojo** solo si el stock es negativo, **naranja** si stock ≤ `StockMinimo`, **gris** si es 0 sin mínimo y normal en el resto. «Solo con aviso» muestra rojos y naranjas. Los avisos al registrar una salida (CU-05) siguen siendo stock ≤ 0 o ≤ mínimo (D-1) | Con la regla de D-1, 2.611 de 4.029 artículos salían en rojo, casi todos de compra directa a Job, que siempre quedan a 0: el aviso no servía |
| D-21 | 2026-11-30 | Formas de chapas y macizos: `CHAPA` (Medida1 = espesor, kg/m²), `CILINDRO` (Medida1 = diámetro, kg/m) y `RECTANGULO` (Medida1 × Medida2, kg/m), o vacía. Se escriben las medidas, no el volumen: la app calcula el volumen y lo multiplica por el peso específico. Los pesos específicos de MATERIALES son los de la tabla de negocio (Inox 8,0, Hierro 7,874…). Cambia las formas de D-4 | Lo pide negocio: son las formas que usan. Con las medidas el dato se comprueba de un vistazo y no hay que calcular el volumen a mano. Cuadrado = rectángulo con lados iguales; no se controla tubo ni hexágono en kg |
| D-22 | 2026-11-30 | Artículos **genéricos** de chapa o macizo (retales, «macizo inox 316 redondo», varias medidas en un artículo): se guardan material y forma **sin medidas**, y la medida se escribe en la calculadora de la ficha. En los demás, la calculadora trae la medida del artículo y se puede cambiar. Gomas, hexagonales y pletina de retales no se convierten. MATERIALES añade cobre, plomo, contrachapados, celotex, intumex, nylon, nilatrón, PVC, teflón, metacrilato, PEEK y vesconite (contrachapados y celotex venían en kg/m³: 0,6, 0,44 y 0,032 kg/dm³) | Lo pide negocio: en esos artículos la medida cambia en cada pieza |
| D-23 | 2026-12-01 | Las pruebas de escritura de la fase 2 se hacen en las listas reales con artículos de prueba: código que empieza por `PRUEBA` y concepto `PRUEBA APP`. Al terminar se borran sus movimientos de ENTRADAS ALMACEN y el artículo. No contradice D-19: esa norma protege los movimientos de los artículos reales | ENTRADAS ALMACEN no tiene copia de prueba y la comparte App Taller; los flujos StockTotales ya escriben en la lista real |

## Puntos abiertos

Están en [tareas.md](tareas.md#a-decisiones-y-datos-de-negocio).
