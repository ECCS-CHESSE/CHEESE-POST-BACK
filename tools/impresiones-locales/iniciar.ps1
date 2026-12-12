param([string]$Origen = 'http://localhost:4200')
$env:IMPRESORAS_ORIGENES = $Origen
node (Join-Path $PSScriptRoot 'agente.cjs')
