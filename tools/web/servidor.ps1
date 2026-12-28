# Sirve el juego exportado para web solo en este equipo y lo abre en el navegador.
# Funciona con el PowerShell que trae Windows. No instala nada ni sale a Internet.
param([int]$Puerto = 8060, [switch]$SinNavegador)
$raiz = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "juego")) + [IO.Path]::DirectorySeparatorChar
$tipos = @{ ".html" = "text/html; charset=utf-8"; ".js" = "text/javascript"; ".wasm" = "application/wasm"; ".png" = "image/png" }
$servidor = New-Object Net.HttpListener
$servidor.Prefixes.Add("http://localhost:$Puerto/")
try { $servidor.Start() } catch { Write-Host "No se puede abrir el puerto $Puerto. Si el juego ya esta abierto en otra ventana, usa esa."; exit 1 }
$direccion = "http://localhost:$Puerto/index.html"
Write-Host "Juego abierto en $direccion"
Write-Host "Deja esta ventana abierta mientras juegas. Cierrala para terminar."
if (-not $SinNavegador) { Start-Process $direccion }
while ($servidor.IsListening) {
    $contexto = $servidor.GetContext()
    $respuesta = $contexto.Response
    try {
        $nombre = [Uri]::UnescapeDataString($contexto.Request.Url.AbsolutePath).TrimStart("/")
        if ($nombre -eq "") { $nombre = "index.html" }
        $archivo = [IO.Path]::GetFullPath((Join-Path $raiz $nombre))
        if ($archivo.StartsWith($raiz) -and [IO.File]::Exists($archivo)) {
            $tipo = $tipos[[IO.Path]::GetExtension($archivo).ToLower()]
            if (-not $tipo) { $tipo = "application/octet-stream" }
            $respuesta.ContentType = $tipo
            $respuesta.Headers.Add("Cache-Control", "no-cache")
            $origen = [IO.File]::OpenRead($archivo)
            try {
                $respuesta.ContentLength64 = $origen.Length
                if ($contexto.Request.HttpMethod -ne "HEAD") { $origen.CopyTo($respuesta.OutputStream) }
            } finally { $origen.Close() }
        } else { $respuesta.StatusCode = 404 }
    } catch { Write-Host "Peticion interrumpida." }
    finally { try { $respuesta.Close() } catch { } }
}
