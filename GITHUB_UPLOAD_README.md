# Subida a GitHub (lista)

Esta carpeta contiene solo archivos recomendados para subir.

## No incluidos intencionalmente
- supabase.exe
- supabase_cli.tar.gz
- supabase/.temp/
- tokens y secretos

## Despliegue de funciones (despues de clonar)
1. Configurar token: `SUPABASE_ACCESS_TOKEN`
2. Ejecutar: `./deploy-sonar.ps1 -AccessToken "TU_TOKEN"`
3. Verificar secretos en Supabase:
   - SONAR_USER
   - SONAR_PASSWORD
   - SONAR_URL
   - SONAR_ACTION
   - SONAR_WEBHOOK_URL
   - SONAR_CANCEL_ACTION
   - SONAR_CANCEL_WEBHOOK_URL
