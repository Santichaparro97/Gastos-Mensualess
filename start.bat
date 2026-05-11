@echo off
cd /d "%~dp0"
echo Iniciando Convivio en http://localhost:8765
echo Cerra esta ventana para apagar el servidor.
echo.
where py >nul 2>&1
if %errorlevel%==0 (
  start "" http://localhost:8765/index.html
  py -m http.server 8765
  goto :eof
)
where python >nul 2>&1
if %errorlevel%==0 (
  start "" http://localhost:8765/index.html
  python -m http.server 8765
  goto :eof
)
echo [ERROR] No se encontro Python en el sistema.
echo Opciones:
echo   1) Instala Python desde https://python.org (marca "Add to PATH")
echo   2) Subi la carpeta a GitHub Pages (ver README.md)
pause
