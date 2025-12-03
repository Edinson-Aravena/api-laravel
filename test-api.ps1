# Script para probar la API de Tareas
# Ejecutar: .\test-api.ps1

$BASE_URL = "http://localhost:8000/api"

Write-Host "=== Probando API de Tareas ===" -ForegroundColor Green
Write-Host ""

# Función para hacer peticiones
function Test-Endpoint {
    param(
        [string]$Method,
        [string]$Endpoint,
        [string]$Body = $null,
        [string]$Description
    )
    
    Write-Host "Test: $Description" -ForegroundColor Cyan
    Write-Host "  $Method $Endpoint" -ForegroundColor Gray
    
    try {
        $headers = @{
            "Content-Type" = "application/json"
            "Accept" = "application/json"
        }
        
        if ($Body) {
            $response = Invoke-RestMethod -Uri "$BASE_URL$Endpoint" -Method $Method -Headers $headers -Body $Body -ErrorAction Stop
        } else {
            $response = Invoke-RestMethod -Uri "$BASE_URL$Endpoint" -Method $Method -Headers $headers -ErrorAction Stop
        }
        
        Write-Host "  Exito" -ForegroundColor Green
        $response | ConvertTo-Json -Depth 5
        Write-Host ""
        return $response
    }
    catch {
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        return $null
    }
}

# Verificar que la API esté corriendo
Write-Host "Verificando que la API este disponible..." -ForegroundColor Yellow
try {
    $null = Invoke-WebRequest -Uri "http://localhost:8000" -TimeoutSec 5 -ErrorAction Stop
    Write-Host "API esta corriendo" -ForegroundColor Green
    Write-Host ""
}
catch {
    Write-Host "ERROR: La API no esta corriendo en http://localhost:8000" -ForegroundColor Red
    Write-Host "Ejecuta primero: docker-compose up -d" -ForegroundColor Yellow
    exit 1
}

# 1. Listar todas las tareas
Write-Host "1. Obtener todas las tareas" -ForegroundColor Magenta
$allTasks = Test-Endpoint -Method "GET" -Endpoint "/tasks" -Description "Listar todas las tareas"

# 2. Crear una nueva tarea
Write-Host "2. Crear una nueva tarea" -ForegroundColor Magenta
$newTaskBody = @{
    title = "Tarea de prueba desde PowerShell"
    description = "Esta tarea fue creada con un script de PowerShell"
    is_completed = $false
} | ConvertTo-Json

$newTask = Test-Endpoint -Method "POST" -Endpoint "/tasks" -Body $newTaskBody -Description "Crear nueva tarea"
if ($newTask -and $newTask.data) {
    $taskId = $newTask.data.id
} else {
    $taskId = $null
}

# 3. Obtener la tarea recién creada
if ($taskId) {
    Write-Host "3. Obtener tarea por ID" -ForegroundColor Magenta
    Test-Endpoint -Method "GET" -Endpoint "/tasks/$taskId" -Description "Obtener tarea #$taskId"
}

# 4. Actualizar la tarea
if ($taskId) {
    Write-Host "4. Actualizar tarea" -ForegroundColor Magenta
    $updateTaskBody = @{
        title = "Tarea actualizada"
        description = "La descripción también fue actualizada"
        is_completed = $true
    } | ConvertTo-Json
    
    Test-Endpoint -Method "PUT" -Endpoint "/tasks/$taskId" -Body $updateTaskBody -Description "Actualizar tarea #$taskId"
}

# 5. Verificar la actualización
if ($taskId) {
    Write-Host "5. Verificar actualización" -ForegroundColor Magenta
    Test-Endpoint -Method "GET" -Endpoint "/tasks/$taskId" -Description "Verificar que la tarea fue actualizada"
}

# 6. Eliminar la tarea
if ($taskId) {
    Write-Host "6. Eliminar tarea" -ForegroundColor Magenta
    Test-Endpoint -Method "DELETE" -Endpoint "/tasks/$taskId" -Description "Eliminar tarea #$taskId"
}

# 7. Verificar que fue eliminada (debe dar 404)
if ($taskId) {
    Write-Host "7. Verificar eliminación (debe dar error 404)" -ForegroundColor Magenta
    Test-Endpoint -Method "GET" -Endpoint "/tasks/$taskId" -Description "Verificar que la tarea fue eliminada"
}

# 8. Test de validación (debe fallar)
Write-Host "8. Test de validación (debe fallar sin título)" -ForegroundColor Magenta
$invalidTaskBody = @{
    description = "Tarea sin título"
    is_completed = $false
} | ConvertTo-Json

Test-Endpoint -Method "POST" -Endpoint "/tasks" -Body $invalidTaskBody -Description "Intentar crear tarea sin título"

# Resumen final
Write-Host ""
Write-Host "=== Tests Completados ===" -ForegroundColor Green
Write-Host ""
Write-Host "Endpoints probados:" -ForegroundColor Yellow
Write-Host "  GET    /api/tasks        - Listar todas" -ForegroundColor White
Write-Host "  POST   /api/tasks        - Crear nueva" -ForegroundColor White
Write-Host "  GET    /api/tasks/{id}   - Obtener por ID" -ForegroundColor White
Write-Host "  PUT    /api/tasks/{id}   - Actualizar" -ForegroundColor White
Write-Host "  DELETE /api/tasks/{id}   - Eliminar" -ForegroundColor White
Write-Host ""
Write-Host "Para ver todas las tareas actuales:" -ForegroundColor Cyan
Write-Host "  Invoke-RestMethod -Uri 'http://localhost:8000/api/tasks'" -ForegroundColor Gray
Write-Host ""
Write-Host "O abre en tu navegador:" -ForegroundColor Cyan
Write-Host "  http://localhost:8000/api/tasks" -ForegroundColor Gray
