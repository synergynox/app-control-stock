# Tareas

Lista **única** de tareas pendientes de la App Control Stock. Los demás documentos enlazan aquí con `(T-xx)`. Las reglas para mantenerla están en [CLAUDE.md](../CLAUDE.md#mantenimiento-de-tareas): cada tema resuelto se **borra** de aquí y, si era una decisión, pasa a [decisiones.md](decisiones.md).

**Estado:** ⬜ Pendiente · 🟡 En curso · ⛔ Bloqueada.

**Responsable:**
- **Negocio:** dirección de Synergy. Decide y da los datos.
- **Desarrollo:** quien construye la app y los flujos.
- **Administración:** introduce los datos y valida la app.

## Resumen

| Bloque | Pendientes |
|---|---|
| [A. Decisiones y datos de negocio](#a-decisiones-y-datos-de-negocio) | 4 |
| [Fase 0 · Preparación](#fase-0--preparación) | 2 |
| [Fase 3 · Recuento](#fase-3--recuento) | 1 |
| [Fase 5 · Automatización](#fase-5--automatización) | 2 |

Las fases se describen en [plan-lanzamiento.md](plan-lanzamiento.md).

---

## A. Decisiones y datos de negocio

| ID | Tarea | Responsable | Depende de | Bloquea | Estado |
|---|---|---|---|---|---|
| T-06 | Rellenar `StockMinimo` en los artículos que necesiten aviso | Administración | | | ⬜ |
| T-07 | Calidad del stock histórico: ¿el primer recuento sirve de punto de partida, con una regularización inicial al 1111? | Negocio | | | ⬜ |
| T-11 | ¿Cómo llegan hoy los proveedores de Contasimple a la lista PROVEEDORES (a mano, importación…)? | Negocio | | T-09 | ⬜ |
| T-17 | Comunicar a todos los que editan ENTRADAS ALMACEN (también desde App Taller) la norma de D-19: no borrar filas ni cambiar el CODIGO; los errores se corrigen con una fila nueva que compense, con nota en EXTRA DESCRIPCION | Negocio | | | ⬜ |

## Fase 0 · Preparación

| ID | Tarea | Responsable | Depende de | Bloquea | Estado |
|---|---|---|---|---|---|
| T-02 | Qué artículos son planchas o macizos (Jumec, torno, chapero), con su forma y medidas. **Hecho (30/11/2026):** material, forma y medidas cargados en 404 artículos con `scripts/08-Cargar-Formas.ps1` (D-21, D-22). **Falta:** la limpieza de LUGAR, MEDIDA y GRUPO. Revisar también los datos de [estructura-tablas.md](estructura-tablas.md#valores-en-uso-21112026): LUGAR mezcla ubicaciones con estados (`descatalogado`, `CANCELADO`) y el 73 % está vacío; MEDIDA repite unidades (`kg`/`kgs`, `m`/`MTS`…); GRUPO tiene `CONSUMIBLE HABITUAL` y `CONSUMIBLES HABITUAL` PROVEEDORES tiene 23 CIF repetidos (proveedores duplicados, ver [estructura-tablas.md](estructura-tablas.md#proveedores)). | Desarrollo + Negocio | | | ⬜ |
| T-18 | Crear a mano los índices de ALBARAN y N_x00ba_FACTURA (Nº FACTURA) en ENTRADAS ALMACEN: Configuración de la lista > Columnas indizadas > Crear índice. Comprobar con scripts/02-Indices.ps1. Sin ellos el buscador general no encuentra albaranes ni facturas (D-26) | Negocio (SharePoint) | | | ⬜ |

## Fase 3 · Recuento

| ID | Tarea | Responsable | Depende de | Bloquea | Estado |
|---|---|---|---|---|---|
| T-13 | La regularización tiene que usar un stock al día: comprobar que `FechaStock` es posterior a la última fila del artículo, o recalcular desde la app antes de regularizar | Desarrollo | | | ⬜ |

## Fase 5 · Automatización

| ID | Tarea | Responsable | Depende de | Bloquea | Estado |
|---|---|---|---|---|---|
| T-09 | Estudiar la API de Contasimple: ¿da las líneas de cada factura? Idea: leer las facturas y crear borradores en ENTRADAS ALMACEN. Sin Premium, con un script programado fuera de Power Automate (D-12) | Desarrollo | T-11 | | ⬜ |
| T-10 | Prueba de lectura automática de los PDF de facturas (carpeta de OneDrive → script → filas en estado «pendiente de revisar»). AI Builder es Premium (D-12) | Desarrollo | | | ⬜ |
