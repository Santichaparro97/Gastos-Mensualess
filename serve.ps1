# Servidor HTTP local para Convivio.
# Sirve los archivos de esta carpeta en http://localhost:8765
# No requiere instalar nada — solo PowerShell (incluido en Windows).

$port = 8765
$root = $PSScriptRoot
$prefix = "http://localhost:$port/"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)

try {
  $listener.Start()
} catch {
  Write-Host ""
  Write-Host "[ERROR] No se pudo iniciar el servidor en el puerto $port." -ForegroundColor Red
  Write-Host "Probablemente otro programa lo este usando. Cerralo y volve a intentar."
  Write-Host ""
  Read-Host "Presiona Enter para cerrar"
  exit 1
}

Write-Host ""
Write-Host "  Convivio corriendo en: $prefix" -ForegroundColor Green
Write-Host "  Cerra esta ventana cuando termines."
Write-Host ""

# Abrir el navegador automaticamente
Start-Process $prefix

$mimeTypes = @{
  ".html" = "text/html; charset=utf-8"
  ".htm"  = "text/html; charset=utf-8"
  ".css"  = "text/css; charset=utf-8"
  ".js"   = "application/javascript; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".png"  = "image/png"
  ".jpg"  = "image/jpeg"
  ".jpeg" = "image/jpeg"
  ".svg"  = "image/svg+xml"
  ".ico"  = "image/x-icon"
  ".txt"  = "text/plain; charset=utf-8"
}

while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    $res = $ctx.Response

    $path = $req.Url.LocalPath
    if ($path -eq "/" -or $path -eq "") { $path = "/index.html" }

    $filePath = Join-Path $root ($path.TrimStart("/") -replace "/", "\")

    if (Test-Path $filePath -PathType Leaf) {
      $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
      $ctype = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { "application/octet-stream" }
      $bytes = [System.IO.File]::ReadAllBytes($filePath)
      $res.ContentType = $ctype
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $res.StatusCode = 404
      $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
      $res.OutputStream.Write($msg, 0, $msg.Length)
    }
    $res.OutputStream.Close()
  } catch {
    # Ignorar errores transitorios y seguir escuchando
  }
}
