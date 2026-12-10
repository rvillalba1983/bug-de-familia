# Vigilancia de Godot: mata procesos con mas de 2 horas de vida (decision
# del director, 9-dic-2026) y aplica el limite de 10 GB de ficheros de
# pruebas. Lo ejecuta una automatizacion cada 5 minutos, sin modelo.
# Solo se tocan procesos Godot de este juego; nada mas se mata nunca.
$limite = (Get-Date).AddHours(-2)
$procesos = Get-CimInstance Win32_Process | Where-Object {
	$_.Name -like 'Godot*' -and $_.CreationDate -lt $limite
}
foreach ($p in $procesos) {
	Write-Output "MATADO $($p.ProcessId) $($p.Name) iniciado $($p.CreationDate) (mas de 2 h)"
	Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
}
$raiz = Split-Path -Parent $PSScriptRoot
$python = "C:\Users\usuario\opencode_projects\python\python.exe"
if (Test-Path $python) {
	& $python (Join-Path $raiz "tools\limpiar_pruebas.py")
}
