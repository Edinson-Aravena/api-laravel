# 🚀 Inicio Rápido - Paso a Paso

**Para personas SIN experiencia en PHP, Laravel o Docker**

Sigue estos pasos exactamente como están escritos.

---

## ✅ Paso 1: Verificar Requisitos

### Instalar Docker Desktop

1. Ve a: https://www.docker.com/products/docker-desktop
2. Descarga la versión para Windows
3. Instala Docker Desktop
4. **IMPORTANTE**: Abre Docker Desktop y espera a que el ícono esté verde

Para verificar que funciona, abre PowerShell y ejecuta:
```powershell
docker --version
```

Deberías ver algo como: `Docker version 24.x.x`

---

## ✅ Paso 2: Preparar el Proyecto

### 2.1. Abrir PowerShell en la carpeta del proyecto

1. Abre el Explorador de Windows
2. Ve a: `J:\transformacion\api-laravel`
3. En la barra de direcciones, escribe `powershell` y presiona Enter

### 2.2. Copiar archivo de configuración

```powershell
Copy-Item .env.example .env
```

---

## ✅ Paso 3: Iniciar Docker (Primera vez)

Este paso puede tardar 5-10 minutos la primera vez.

```powershell
docker-compose up -d --build
```

**¿Qué hace esto?**
- Descarga las imágenes necesarias (PHP, MySQL, Nginx)
- Construye tu aplicación
- Inicia 3 contenedores (app, base de datos, phpmyadmin)

Verás mucho texto en pantalla. Es normal. Espera a que termine.

---

## ✅ Paso 4: Esperar a que MySQL esté listo

Espera 15 segundos para que MySQL termine de iniciar:

```powershell
Start-Sleep -Seconds 15
```

---

## ✅ Paso 5: Instalar Dependencias

```powershell
docker-compose exec app composer install
```

**¿Qué hace esto?**
- Instala todas las librerías que Laravel necesita

---

## ✅ Paso 6: Generar Clave de Seguridad

```powershell
docker-compose exec app php artisan key:generate
```

**¿Qué hace esto?**
- Crea una clave secreta para encriptar datos

---

## ✅ Paso 7: Crear las Tablas en la Base de Datos

```powershell
docker-compose exec app php artisan migrate
```

**¿Qué hace esto?**
- Crea la tabla `tasks` en MySQL
- Crea las tablas del sistema de Laravel

Deberías ver: `Migration completed successfully`

---

## ✅ Paso 8: Agregar Datos de Ejemplo (Opcional)

```powershell
docker-compose exec app php artisan db:seed
```

**¿Qué hace esto?**
- Crea 15 tareas de ejemplo
- Crea un usuario de prueba

---

## ✅ Paso 9: Verificar que Todo Funciona

Abre tu navegador y ve a:

### API de Tareas
```
http://localhost:8000/api/tasks
```

Deberías ver un JSON con las tareas.

### PHPMyAdmin (para ver la base de datos)
```
http://localhost:8080
```

**Credenciales:**
- Servidor: `db`
- Usuario: `laravel`
- Contraseña: `secret`

---

## ✅ Paso 10: Probar la API

Ejecuta el script de pruebas:

```powershell
.\test-api.ps1
```

Verás cómo se crean, actualizan y eliminan tareas automáticamente.

---

## 🎉 ¡Listo! Tu API está funcionando

### URLs Importantes:
- **API**: http://localhost:8000/api/tasks
- **PHPMyAdmin**: http://localhost:8080

### Próximos Pasos:

1. **Instalar Postman** (para probar la API manualmente):
   - Ve a: https://www.postman.com/downloads/
   - Descarga e instala
   - Importa el archivo `postman_collection.json`

2. **Ejecutar Tests Automatizados**:
   ```powershell
   docker-compose exec app php artisan test
   ```

3. **Ver los logs en tiempo real**:
   ```powershell
   docker-compose logs -f app
   ```
   (Presiona Ctrl+C para salir)

---

## 📚 ¿Qué Archivo Leer Ahora?

Dependiendo de tu objetivo:

| Si quieres... | Lee este archivo |
|---------------|------------------|
| Usar la API | `README.md` |
| Entender el código | `EXPLICACION_CODIGO.md` |
| Resolver problemas | `TROUBLESHOOTING.md` |
| Ver ejemplos de código | `EXPLICACION_CODIGO.md` |
| Usar el script de ayuda | Ejecuta `.\start.ps1` |

---

## ⚠️ Problemas Comunes

### "Puerto ya en uso"
Si el puerto 8000 u 8080 ya está ocupado:
1. Detén Docker: `docker-compose down`
2. Edita `docker-compose.yml`
3. Cambia `8000:80` por `9000:80`
4. Vuelve a iniciar: `docker-compose up -d`

### "Cannot connect to Docker daemon"
1. Asegúrate de que Docker Desktop esté corriendo
2. Verifica que el ícono de Docker esté verde
3. Intenta de nuevo

### "Base de datos no conecta"
Espera 20 segundos más y vuelve a intentar:
```powershell
Start-Sleep -Seconds 20
docker-compose exec app php artisan migrate
```

---

## 🛑 Para Detener Todo

Cuando termines de trabajar:

```powershell
docker-compose down
```

Para volver a iniciar después:

```powershell
docker-compose up -d
```

---

## 🆘 Si Nada Funciona

Reinicia todo desde cero:

```powershell
# Detener y eliminar todo
docker-compose down -v

# Volver a empezar desde el Paso 3
docker-compose up -d --build
Start-Sleep -Seconds 15
docker-compose exec app composer install
docker-compose exec app php artisan key:generate
docker-compose exec app php artisan migrate
docker-compose exec app php artisan db:seed
```

---

## 📞 Necesitas Ayuda?

1. Lee `TROUBLESHOOTING.md`
2. Busca el error en Google
3. Pregunta en el foro de Laravel: https://laracasts.com/discuss

---

## 🎓 Para Aprender

Si quieres aprender a programar en Laravel:

1. **Curso gratuito**: https://laracasts.com/series/laravel-from-scratch
2. **Documentación oficial**: https://laravel.com/docs
3. **Tutorial interactivo**: https://www.codecademy.com/learn/learn-php

---

**¡Felicitaciones! Has completado el setup de una API profesional con Laravel.**
