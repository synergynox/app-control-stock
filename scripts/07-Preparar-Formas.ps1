#Requires -Version 7.2
<#
.SYNOPSIS
    SOLO LECTURA. Prepara la hoja de chapas y macizos (material, forma y medidas) para revisarla y
    cargarla después con 08-Cargar-Formas.ps1 (D-4, D-21, T-02).

.DESCRIPTION
    Lee ARTICULOS ALMACEN y elige los artículos en kg (MEDIDA kg o kgs) de los grupos MACIZOS, CHAPA,
    CHAPA JUMEC, CHAPA OTROS y PLETINAS, o con lugar JUMEC, TORNO o chaperos.
    Del CONCEPTO propone:
      Material  uno de MATERIALES (Inox, Hierro, Alu, Duplex…). Vacío si no se reconoce o no está en
                la tabla (nylon, nilatrón, plomo, goma…)
      Forma     CHAPA (plancha, chapa), CILINDRO (redondo, macizo o barra sin otra forma) o
                RECTANGULO (pletina, cuadrado)
      Medida1   espesor de la chapa, diámetro del cilindro o primer lado (mm)
      Medida2   segundo lado del rectángulo (mm)
    La columna Revisar dice qué falta o qué es dudoso; «OK» si está todo. Los artículos que ya tienen
    forma en SharePoint salen con sus valores actuales.

    Deja archivos/formas-articulos.csv (es-ES, «;», no se sube al repositorio). Se abre con Excel.
    Revísalo, corrige o borra lo que no sea chapa ni macizo, y cárgalo con 08-Cargar-Formas.ps1.

.EXAMPLE
    ./07-Preparar-Formas.ps1
    ./07-Preparar-Formas.ps1 -Sobrescribir     # rehace la hoja aunque ya exista (se pierde lo revisado)
#>
param([switch] $Sobrescribir)
$ErrorActionPreference = 'Stop'
$csvDestino = Join-Path $PSScriptRoot '..' 'archivos' 'formas-articulos.csv'
if ((Test-Path $csvDestino) -and -not $Sobrescribir) { throw "Ya existe $csvDestino (puede estar revisada a mano). Para rehacerla: -Sobrescribir" }
. "$PSScriptRoot\Conectar.ps1"

$es = [Globalization.CultureInfo]::GetCultureInfo('es-ES')
$Salida = Join-Path $PSScriptRoot '..\archivos'
New-Item -ItemType Directory -Force $Salida | Out-Null

$materiales = @(Get-PnPListItem -List 'MATERIALES' -Fields Title | ForEach-Object { "$($_['Title'])" })
$porId = @{}; Get-PnPListItem -List 'MATERIALES' -Fields Title | ForEach-Object { $porId[$_.Id] = "$($_['Title'])" }
Write-Host "MATERIALES: $($materiales -join ', ')" -ForegroundColor DarkGray

$grupos = 'MACIZOS', 'CHAPA', 'CHAPA JUMEC', 'CHAPA OTROS', 'PLETINAS'
$lugares = 'jumec', 'torno', 'chaperos'
$art = Get-PnPListItem -List 'ARTICULOS ALMACEN' -PageSize 2000 -Fields CODIGO, CONCEPTO, Campo1, LUGAR, MEDIDA, StockActual, Material, Forma, Medida1, Medida2
$cand = @($art | Where-Object {
    $m = "$($_['MEDIDA'])".Trim().ToLower()
    ($m -in 'kg', 'kgs') -and (("$($_['LUGAR'])".Trim() -in $grupos) -or ("$($_['Campo1'])".Trim().ToLower() -in $lugares))
})
Write-Host "Candidatos: $($cand.Count)" -ForegroundColor DarkGray

function Num([string]$s) { [double]::Parse(($s -replace ',', '.'), [Globalization.CultureInfo]::InvariantCulture) }
function Txt($n) { if ($null -eq $n) { '' } else { ([double]$n).ToString('0.##', $es) } }

# Material por el concepto. El orden importa (superduplex antes que duplex, bronce-aluminio antes que bronce).
function Get-Material([string]$c) {
    $reglas = [ordered]@{
        'SUPER ?DUPLEX'                  = 'Super duplex'
        'DUPLEX'                         = 'Duplex'
        'NITRONIC'                       = 'Nitronic 50'
        'INCONEL'                        = 'Inconel'
        'CU ?[/-]? ?NI'                  = 'CuNi'
        'BRONCE[ -]?ALUMINIO'            = 'Bronce aluminio'
        'B ?12\b'                        = 'Bronce B12'
        'B ?7\b'                         = 'Bronce B7'
        'LAT[OÓ]N'                       = 'Latón'
        'TITANIO'                        = 'Titanio'
        'ALUMINIO|ALUNINIO|\bALU\b'      = 'Alu'
        'NAVAL|AH ?36|\bA ?36\b'         = 'Naval "A"'
        'INOX|AINOX|A/INOX|\b31[46]L?\b|\b304L?\b' = 'Inox'
        'HIERRO|ACERO|GALVANIZ|\bF-?1\d{2}\b'      = 'Hierro'
        'DELRIN|\bPOM\b'                 = 'Delrin'
    }
    foreach ($k in $reglas.Keys) { if ($c -match $k) { return $reglas[$k] } }
    return ''
}

$filas = foreach ($a in $cand) {
    $c = "$($a['CONCEPTO'])".ToUpper() -replace '""', '"'
    $notas = [Collections.Generic.List[string]]::new()
    $actual = [bool]$a['Forma']
    if ($actual) {
        $mat = if ($a['Material']) { $porId[$a['Material'].LookupId] } else { '' }
        $forma = "$($a['Forma'])"; $m1 = $a['Medida1']; $m2 = $a['Medida2']
        $notas.Add('ya cargado')
    } else {
        $mat = Get-Material $c
        if (-not $mat) {
            if ($c -match 'BRONCE') { $notas.Add('bronce: ¿B12 o B7?') }
            elseif ($c -match 'NYLON|NILATR|PLOMO|GOMA|TEFL|PVC|POLIET|CAUCHO') { $notas.Add('material no está en MATERIALES') }
            else { $notas.Add('falta material') }
        }
        $forma = ''; $m1 = $null; $m2 = $null
        if ($c -match 'HEXAG') { $notas.Add('hexagonal: no se convierte') }
        elseif ($c -match 'PLETINA|RECTANG') {
            $forma = 'RECTANGULO'
            if ($c -match '(\d+(?:[.,]\d+)?)\s*X\s*(\d+(?:[.,]\d+)?)') { $m1 = Num $Matches[1]; $m2 = Num $Matches[2] }
        }
        elseif ($c -match 'CUADRAD') {
            $forma = 'RECTANGULO'
            if ($c -match '(\d+(?:[.,]\d+)?)\s*(?:X\s*(\d+(?:[.,]\d+)?)\s*)?(?:MM|M/M)') { $m1 = Num $Matches[1]; $m2 = if ($Matches[2]) { Num $Matches[2] } else { $m1 } }
        }
        elseif ($c -match 'PLANCHA|CHAPA') {
            $forma = 'CHAPA'
            if ($c -match '\d+(?:[.,]\d+)?\s*X\s*\d+(?:[.,]\d+)?\s*X\s*(\d+(?:[.,]\d+)?)') { $m1 = Num $Matches[1] }
            elseif ($c -match 'GROSOR\s*(?:DE\s*)?(\d+(?:[.,]\d+)?)') { $m1 = Num $Matches[1] }
            elseif ($c -match '(\d+(?:[.,]\d+)?)\s*(?:MM|M/M)') { $m1 = Num $Matches[1] }
        }
        elseif ($c -match 'REDOND|MACIZO|BARRA|Ø') {
            $forma = 'CILINDRO'
            if ($c -match '\d+\s*Y\s*\d+') { $notas.Add('dos diámetros: elige uno o separa el artículo') }
            elseif ($c -match '(?:Ø|DIAM\w*\.?)\s*(\d+(?:[.,]\d+)?)') { $m1 = Num $Matches[1] }
            elseif ($c -match '(\d+(?:[.,]\d+)?)\s*(?:MM|M/M)') { $m1 = Num $Matches[1] }
        }
        if (-not $forma -and $notas -notcontains 'hexagonal: no se convierte') { $notas.Add('falta forma') }
        if ($forma -and -not $m1 -and -not ($notas | Where-Object { $_ -match 'diámetros' })) { $notas.Add('falta medida') }
        if ($forma -eq 'RECTANGULO' -and $m1 -and -not $m2) { $notas.Add('falta ancho') }
    }
    [pscustomobject]@{
        CODIGO   = "$($a['CODIGO'])".Trim()
        CONCEPTO = "$($a['CONCEPTO'])".Trim()
        LUGAR    = "$($a['Campo1'])".Trim()
        GRUPO    = "$($a['LUGAR'])".Trim()
        MEDIDA   = "$($a['MEDIDA'])".Trim()
        Stock    = Txt $a['StockActual']
        Material = $mat
        Forma    = $forma
        Medida1  = Txt $m1
        Medida2  = Txt $m2
        Revisar  = if ($notas.Count -eq 0) { 'OK' } else { $notas -join '; ' }
    }
}

$filas = $filas | Sort-Object GRUPO, CONCEPTO
$csv = Join-Path $Salida 'formas-articulos.csv'
$filas | Export-Csv $csv -Delimiter ';' -Encoding utf8BOM
$filas | Group-Object { if ($_.Revisar -eq 'OK') { 'OK' } else { 'Revisar' } } | ForEach-Object { Write-Host ("  {0,-8} {1}" -f $_.Name, $_.Count) }
$filas | Group-Object Forma | ForEach-Object { Write-Host ("  Forma {0,-12} {1}" -f $(if ($_.Name) { $_.Name } else { '(vacía)' }), $_.Count) }
Write-Host "Hoja guardada en $csv" -ForegroundColor Green
Write-Host "Materiales válidos: $($materiales -join ' · ')" -ForegroundColor DarkGray
Write-Host "Formas válidas: CHAPA, CILINDRO, RECTANGULO (o vacía para no convertir)" -ForegroundColor DarkGray
