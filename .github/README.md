# GitHub Actions Workflows

Este directorio contiene los workflows de CI/CD para el proyecto.

## Workflows Disponibles

### 1. CI/CD Pipeline (`ci-cd.yml`)

**Trigger**: Push a `master`/`main`/`develop` o Pull Request

**Jobs**:

#### Test
- Ejecuta en Ubuntu latest
- Configura MySQL 8.0 como servicio
- Instala PHP 8.2 y dependencias
- Ejecuta migraciones
- Ejecuta todos los tests con PHPUnit
- Genera reporte de cobertura

#### Build
- Solo se ejecuta después de que los tests pasen
- Solo en ramas `master`/`main`
- Construye imagen Docker
- La sube a Docker Hub
- Usa caché para optimizar builds

#### Deploy
- Solo se ejecuta después de build exitoso
- Solo en ramas `master`/`main`
- Se conecta al servidor vía SSH
- Ejecuta `docker-compose pull` y `docker-compose up`
- Ejecuta migraciones en producción
- Limpia cachés

### 2. Code Quality (`code-quality.yml`)

**Trigger**: Push a `master`/`main`/`develop` o Pull Request

**Jobs**:

#### PHPStan
- Análisis estático de código PHP
- Detecta posibles bugs
- Verifica tipos de datos

#### Laravel Pint
- Verifica estilo de código
- Asegura consistencia
- Sigue PSR-12

## Configurar Secrets

Para que los workflows funcionen, configura estos secrets en tu repositorio:

1. Ve a tu repositorio en GitHub
2. `Settings` → `Secrets and variables` → `Actions`
3. Crea los siguientes secrets:

| Secret | Descripción | Ejemplo |
|--------|-------------|---------|
| `DOCKER_USERNAME` | Usuario de Docker Hub | `miusuario` |
| `DOCKER_PASSWORD` | Token de Docker Hub | `dckr_pat_xxxxx` |
| `SERVER_HOST` | IP o dominio del servidor | `123.45.67.89` |
| `SERVER_USERNAME` | Usuario SSH | `ubuntu` |
| `SERVER_SSH_KEY` | Clave privada SSH | `-----BEGIN RSA...` |

### Cómo obtener Docker Hub Token

1. Ve a https://hub.docker.com/settings/security
2. Click en "New Access Token"
3. Dale un nombre descriptivo
4. Copia el token (solo se muestra una vez)

### Cómo generar SSH Key

```bash
# En tu máquina local
ssh-keygen -t rsa -b 4096 -C "github-actions"

# Copiar clave pública al servidor
ssh-copy-id usuario@tu-servidor.com

# Copiar clave privada (esto va en GITHUB_SSH_KEY)
cat ~/.ssh/id_rsa
```

## Flujo de CI/CD

```mermaid
graph LR
A[Git Push] --> B[GitHub Actions]
B --> C[Run Tests]
C -->|Pass| D[Build Docker Image]
C -->|Fail| E[Stop]
D --> F[Push to Docker Hub]
F --> G[Deploy to Server]
G --> H[Run Migrations]
H --> I[Clear Cache]
```

## Estado de los Workflows

Puedes ver el estado de los workflows en:
- La pestaña "Actions" de tu repositorio
- Los badges en el README (si los agregas)

## Ejemplo de Badge

Agrega esto a tu README.md:

```markdown
![CI/CD](https://github.com/tu-usuario/api-laravel/workflows/Laravel%20CI/CD%20Pipeline/badge.svg)
```

## Desactivar Workflows

Si quieres desactivar temporalmente un workflow:

1. Ve a Actions
2. Selecciona el workflow
3. Click en "..." → "Disable workflow"

## Logs

Para ver los logs de un workflow:

1. Ve a Actions
2. Click en el workflow run
3. Click en el job
4. Expande los pasos

## Debugging

Si un workflow falla:

1. Revisa los logs en la pestaña Actions
2. Verifica que los secrets estén configurados
3. Asegúrate de que el servidor sea accesible
4. Prueba los comandos localmente primero

## Costos

GitHub Actions es gratuito para repositorios públicos.

Para repositorios privados:
- 2,000 minutos/mes gratis
- $0.008 por minuto adicional

## Mejores Prácticas

1. **Usa caché**: Ya implementado para Composer y Docker
2. **Falla rápido**: Tests primero, luego build y deploy
3. **Secrets seguros**: Nunca los pongas en el código
4. **Logs limpios**: Usa `set +x` para ocultar comandos sensibles
5. **Rollback plan**: Ten un plan B si el deploy falla

## Workflows Adicionales (Futuro)

Ideas para expandir:

- **Security scan**: Escaneo de vulnerabilidades
- **Dependency updates**: Actualizar dependencias automáticamente
- **Performance tests**: Tests de carga
- **Backup**: Backup automático de BD
- **Notifications**: Notificaciones a Slack/Discord

## Recursos

- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [Docker Hub](https://hub.docker.com/)
- [Laravel Deployment](https://laravel.com/docs/deployment)
