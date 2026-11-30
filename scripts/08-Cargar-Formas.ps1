#Requires -Version 7.2
<#
.SYNOPSIS
    Carga en ARTICULOS ALMACEN el material, la forma y las medidas de chapas y macizos desde la hoja
    revisada archivos/formas-articulos.csv (la prepara 07-Preparar-Formas.ps1). D-4, D-21, T-02.

.DESCRIPTION
    Cada fila de la hoja (es-ES, separada por «;») con CODIGO, Material, Forma, Medida1 y Medida2:
      - Se carga si tiene Material (de MATERIALES) y Forma (CHAPA, CILINDRO o RECTANGULO), con
        Medida1 > 0 (y Medida2 > 0 si es RECTANGULO). En CHAPA y CILINDRO, Medida2 se deja vacía.
      - Con Medida1 vacía es un artículo genérico (retales, «macizo inox redondo»): se cargan material
        y forma, y la medida se escribe en la calculadora de la app (D-22).
      - Si Material, Forma y Medidas están las cuatro vacías, la fila se ignora (no borra nada).
      - Si está a medias, no se carga y sale en la lista de «incompletas».
    La columna Revisar no se lee: es solo para quien revisa.
    Solo escribe los artículos en que cambia algo, en lotes y con SystemUpdate (sin versiones nuevas).
    No toca CODIGO, CONCEPTO ni el stock.

    Con -Destino Prueba (por defecto) escribe en ARTICULOS ALMACEN PRUEBA (solo están los 20 artículos
    de muestra); con -Destino Real, en ARTICULOS ALMACEN. Sin -Confirmar solo muestra lo que haría.
    La hoja puede estar guardada por Excel en UTF-8 o en ANSI (Windows-1252).

.EXAMPLE
    ./08-Cargar-Formas.ps1 -Destino Real                 # simulación
    ./08-Cargar-Formas.ps1 -Destino Real -Confirmar
#>
param(
    [ValidateSet('Prueba', 'Real')] [string] $Destino = 'Prueba',
    [string] $Archivo = (Join-Path $PSScriptRoot '..\archivos\formas-articulos.csv'),
    [switch] $Confirmar
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Conectar.ps1"

$Lista = if ($Destino -eq 'Prueba') { 'ARTICULOS ALMACEN PRUEBA' } else { 'ARTICULOS ALMACEN' }
$ListaMat = if ($Destino -eq 'Prueba') { 'MATERIALES PRUEBA' } else { 'MATERIALES' }
$es = [Globalization.CultureInfo]::GetCultureInfo('es-ES')
$Formas = 'CHAPA', 'CILINDRO', 'RECTANGULO'

# --- Hoja: UTF-8 si es válido, si no Windows-1252 (Excel «CSV delimitado por comas») -------------
if (-not (Test-Path $Archivo)) { throw "No existe $Archivo. Lánzalo antes: ./07-Preparar-Formas.ps1" }
$bytes = [IO.File]::ReadAllBytes($Archivo)
try { $texto = [Text.UTF8Encoding]::new($false, $true).GetString($bytes) }
catch { $texto = [Text.Encoding]::GetEncoding(1252).GetString($bytes) }
$texto = $texto.TrimStart([char]0xFEFF)
$hoja = @($texto | ConvertFrom-Csv -Delimiter ';')
foreach ($col in 'CODIGO', 'Material', 'Forma', 'Medida1', 'Medida2') {
    if ($hoja.Count -and -not ($hoja[0].PSObject.Properties.Name -contains $col)) { throw "Falta la columna $col en la hoja." }
}
Write-Host "Hoja: $($hoja.Count) filas ($Archivo)" -ForegroundColor DarkGray

function Num([string]$s) {
    $s = "$s".Trim(); if (-not $s) { return $null }
    $n = 0.0
    if ([double]::TryParse($s, [Globalization.NumberStyles]::Float, $es, [ref]$n)) { return $n }
    return [double]::NaN
}

# --- Materiales y artículos de destino ----------------------------------------------------------
$matId = @{}
Get-PnPListItem -List $ListaMat -Fields Title | ForEach-Object { $matId["$($_['Title'])".Trim().ToLower()] = $_.Id }
$artDestino = @{}
Get-PnPListItem -List $Lista -PageSize 2000 -Fields CODIGO, Material, Forma, Medida1, Medida2 |
    ForEach-Object { $artDestino["$($_['CODIGO'])".Trim()] = $_ }
Write-Host "$Lista`: $($artDestino.Count) artículos" -ForegroundColor DarkGray

# --- Revisar filas ------------------------------------------------------------------------------
$cambios = [Collections.Generic.List[object]]::new()
$incompletas = [Collections.Generic.List[object]]::new()
$noEsta = 0; $igual = 0; $vacias = 0
foreach ($f in $hoja) {
    $codigo = "$($f.CODIGO)".Trim()
    $mat = "$($f.Material)".Trim(); $forma = "$($f.Forma)".Trim().ToUpper()
    $m1 = Num $f.Medida1; $m2 = Num $f.Medida2
    if (-not $mat -and -not $forma -and $null -eq $m1 -and $null -eq $m2) { $vacias++; continue }

    $err = [Collections.Generic.List[string]]::new()
    if (-not $mat) { $err.Add('falta material') } elseif (-not $matId.ContainsKey($mat.ToLower())) { $err.Add("material «$mat» no está en $ListaMat") }
    if (-not $forma) { $err.Add('falta forma') } elseif ($forma -notin $Formas) { $err.Add("forma «$forma» no válida") }
    # Medida1 vacía = artículo genérico (retales, «macizo inox redondo»…): la medida se escribe en la app.
    if ($null -ne $m1 -and ([double]::IsNaN($m1) -or $m1 -le 0)) { $err.Add('Medida1 no válida') }
    if ($forma -eq 'RECTANGULO' -and $null -ne $m1 -and ($null -eq $m2 -or [double]::IsNaN($m2) -or $m2 -le 0)) { $err.Add('Medida2 no válida') }
    if ($null -eq $m1) { $m2 = $null }
    if ($err.Count) { $incompletas.Add([pscustomobject]@{ CODIGO = $codigo; Motivo = $err -join '; ' }); continue }
    if (-not $artDestino.ContainsKey($codigo)) { $noEsta++; continue }

    if ($forma -ne 'RECTANGULO') { $m2 = $null }
    $d = $artDestino[$codigo]
    $idMat = $matId[$mat.ToLower()]
    $iguales = ($d['Material'] -and $d['Material'].LookupId -eq $idMat) -and ("$($d['Forma'])" -eq $forma) -and
               ($d['Medida1'] -eq $m1) -and ($d['Medida2'] -eq $m2)
    if ($iguales) { $igual++; continue }
    $cambios.Add([pscustomobject]@{ Id = $d.Id; CODIGO = $codigo; Material = $mat; IdMat = $idMat; Forma = $forma; Medida1 = $m1; Medida2 = $m2 })
}

$cambios | Select-Object -First 25 | Format-Table CODIGO, Material, Forma, Medida1, Medida2 -AutoSize | Out-Host
if ($cambios.Count -gt 25) { Write-Host "  … y $($cambios.Count - 25) más" -ForegroundColor DarkGray }
if ($incompletas.Count) {
    Write-Host "`nIncompletas (no se cargan):" -ForegroundColor Yellow
    $incompletas | Format-Table -AutoSize | Out-Host
}
Write-Host ("`n{0} se cargan, {1} ya estaban igual, {2} incompletas, {3} vacías, {4} no están en {5}" -f $cambios.Count, $igual, $incompletas.Count, $vacias, $noEsta, $Lista) -ForegroundColor Cyan

if (-not $Confirmar) {
    Write-Host "Simulación: no se ha escrito nada. Para aplicar: añade -Confirmar" -ForegroundColor Yellow
    return
}
if ($cambios.Count -eq 0) { return }

# --- Escribir en lotes --------------------------------------------------------------------------
$tam = 100
for ($i = 0; $i -lt $cambios.Count; $i += $tam) {
    $lote = New-PnPBatch
    foreach ($c in $cambios[$i..([math]::Min($i + $tam, $cambios.Count) - 1)]) {
        $v = @{ Material = $c.IdMat; Forma = $c.Forma; Medida1 = $c.Medida1; Medida2 = $c.Medida2 }
        Set-PnPListItem -List $Lista -Identity $c.Id -Values $v -UpdateType SystemUpdate -Batch $lote | Out-Null
    }
    Invoke-PnPBatch -Batch $lote
    Write-Host ("  Escritos {0} de {1}" -f ([math]::Min($i + $tam, $cambios.Count)), $cambios.Count) -ForegroundColor DarkGray
}
Write-Host "`nHecho: $($cambios.Count) artículos actualizados en $Lista." -ForegroundColor Green
