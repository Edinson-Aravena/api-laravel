# Script de ayuda para gestionar la API Laravel
# Para ejecutar: .\start.ps1

Write-Host "=== API Laravel - Gestor de Tareas ===" -ForegroundColor Green
Write-Host ""

# Verificar si Docker está instalado
if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: Docker no está instalado" -ForegroundColor Red
    Write-Host "Descarga Docker Desktop de: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    exit 1
}

# Verificar si Docker está corriendo
$dockerStatus = docker info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Docker no está corriendo" -ForegroundColor Red
    Write-Host "Inicia Docker Desktop y vuelve a intentar" -ForegroundColor Yellow
    exit 1
}

# Menú de opciones
function Show-Menu {
    Write-Host ""
    Write-Host "¿Qué deseas hacer?" -ForegroundColor Cyan
    Write-Host "1. Iniciar proyecto por primera vez (Setup completo)" -ForegroundColor White
    Write-Host "2. Iniciar contenedores" -ForegroundColor White
    Write-Host "3. Detener contenedores" -ForegroundColor White
    Write-Host "4. Ver logs en tiempo real" -ForegroundColor White
    Write-Host "5. Ejecutar tests" -ForegroundColor White
    Write-Host "6. Crear migración de base de datos" -ForegroundColor White
    Write-Host "7. Acceder a la consola del contenedor" -ForegroundColor White
    Write-Host "8. Limpiar y reiniciar todo" -ForegroundColor White
    Write-Host "9. Ver estado de contenedores" -ForegroundColor White
    Write-Host "0. Salir" -ForegroundColor White
    Write-Host ""
}

function Start-FirstTime {
    Write-Host "Iniciando setup completo..." -ForegroundColor Yellow
    
    # Verificar .env
    if (!(Test-Path ".env")) {
        Write-Host "Copiando archivo .env..." -ForegroundColor Cyan
        Copy-Item ".env.example" ".env"
    }
    
    # Construir contenedores
    Write-Host "Construyendo contenedores (esto puede tardar varios minutos)..." -ForegroundColor Cyan
    docker-compose up -d --build
    
    # Esperar a que MySQL esté listo
    Write-Host "Esperando a que MySQL esté listo..." -ForegroundColor Cyan
    Start-Sleep -Seconds 10
    
    # Instalar dependencias
    Write-Host "Instalando dependencias..." -ForegroundColor Cyan
    docker-compose exec app composer install
    
    # Generar key
    Write-Host "Generando clave de aplicación..." -ForegroundColor Cyan
    docker-compose exec app php artisan key:generate
    
    # Ejecutar migraciones
    Write-Host "Creando tablas en la base de datos..." -ForegroundColor Cyan
    docker-compose exec app php artisan migrate
    
    Write-Host ""
    Write-Host "¡Setup completo!" -ForegroundColor Green
    Write-Host "API disponible en: http://localhost:8000/api/tasks" -ForegroundColor Yellow
    Write-Host "PHPMyAdmin en: http://localhost:8080" -ForegroundColor Yellow
}

function Start-Containers {
    Write-Host "Iniciando contenedores..." -ForegroundColor Yellow
    docker-compose up -d
    Write-Host "Contenedores iniciados!" -ForegroundColor Green
}

function Stop-Containers {
    Write-Host "Deteniendo contenedores..." -ForegroundColor Yellow
    docker-compose down
    Write-Host "Contenedores detenidos!" -ForegroundColor Green
}

function Show-Logs {
    Write-Host "Mostrando logs (Ctrl+C para salir)..." -ForegroundColor Yellow
    docker-compose logs -f app
}

function Run-Tests {
    Write-Host "Ejecutando tests..." -ForegroundColor Yellow
    docker-compose exec app php artisan test
}

function Create-Migration {
    Write-Host "Ejecutando migraciones..." -ForegroundColor Yellow
    docker-compose exec app php artisan migrate
    Write-Host "Migraciones completadas!" -ForegroundColor Green
}

function Access-Console {
    Write-Host "Accediendo al contenedor (escribe 'exit' para salir)..." -ForegroundColor Yellow
    docker-compose exec app bash
}

function Clean-Restart {
    Write-Host "Limpiando y reiniciando..." -ForegroundColor Yellow
    docker-compose down -v
    docker-compose up -d --build
    Start-Sleep -Seconds 10
    docker-compose exec app composer install
    docker-compose exec app php artisan migrate
    Write-Host "Reinicio completo!" -ForegroundColor Green
}

function Show-Status {
    Write-Host "Estado de contenedores:" -ForegroundColor Yellow
    docker-compose ps
}

# Bucle principal
do {
    Show-Menu
    $choice = Read-Host "Selecciona una opción"
    
    switch ($choice) {
        '1' { Start-FirstTime }
        '2' { Start-Containers }
        '3' { Stop-Containers }
        '4' { Show-Logs }
        '5' { Run-Tests }
        '6' { Create-Migration }
        '7' { Access-Console }
        '8' { Clean-Restart }
        '9' { Show-Status }
        '0' { 
            Write-Host "Hasta luego!" -ForegroundColor Green
            exit 
        }
        default { 
            Write-Host "Opción inválida" -ForegroundColor Red 
        }
    }
    
    if ($choice -ne '0') {
        Write-Host ""
        Write-Host "Presiona Enter para continuar..." -ForegroundColor Gray
        Read-Host
    }
    
} while ($choice -ne '0')
