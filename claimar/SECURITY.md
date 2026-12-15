# ClaimAR — Política de seguridad y privacidad

## 1. Alcance

ClaimAR maneja información restringida: datos personales, ubicación, evidencias fotográficas de siniestros vehiculares y secretos de aplicación. Este documento resume los controles de seguridad y privacidad aplicados al repositorio y a los despliegues.

## 2. Reglas obligatorias (de .cerebro y CLAIMAR_ARCHITECTURE.md)

- No exponer secretos, tokens, fotos, ubicaciones o datos reales en prompts, logs, commits, tests, capturas o servicios externos.
- Usar datos sintéticos en pruebas y demos. Nunca enviar datos reales a herramientas IA externas, notebooks públicos, Telegram ni entornos de prueba.
- No guardar tokens en SharedPreferences, secretos en APK o Git, ni PII en logs.
- Excluir archivos sensibles de backups personales; proteger capturas de pantalla selectivamente.
- Biometría es desbloqueo local, no autorización del servidor.
- Root/Play Integrity son señales, no controles únicos.
- No desactivar TLS, validación, autorización, cifrado o pruebas para solucionar errores.
- Usar criptografía mantenida (AES-GCM o equivalente), claves protegidas y privilegios mínimos.
- RLS no sustituye autorización; probar aislamiento de tenant.
- No enviar PII por FCM o Telegram. FCM solo aviso genérico; consultar detalle autenticado.

## 3. Cifrado y claves

- TLS 1.2+ en tránsito.
- Cifrado autenticado AES-GCM o equivalente mantenido en reposo.
- Gestión y rotación de claves. Claves externas para PII selectiva.
- Backups cifrados. Segregación de ambientes (development, testing, staging, production).
- Auditoría de accesos y cambios.

## 4. Identidad y autorización

- Contraseñas gestionadas por IdP. Si excepcionalmente se gestionan directamente, usar hash adaptativo mantenido (Argon2id).
- OIDC PKCE con navegador del sistema, tokens de acceso breves, rotación de refresh tokens y revocación.
- Validar firma, issuer, audience y expiración de tokens.
- MFA para personal privilegiado antes del piloto.
- Autorización por rol, organización, propietario, asignación y estado. Nunca confiar en permisos del cliente.
- No construir OAuth propio.

## 5. Evidencias digitales

- PostgreSQL para metadatos, Object Storage privado para fotos.
- No Base64 en BD, buckets públicos, nombres personales en claves ni URLs firmadas en logs.
- Claves opacas: `organizations/<uuid>/claims/<uuid>/originals/<uuid>.jpg`.
- Validar archivos en cuarentena, calcular hash servidor (SHA-256), proteger versión original, reconciliar fallos y generar derivados separados.
- No eliminar copia local sin confirmación durable. No sobrescribir evidencia original ni revisión humana.
- Hash demuestra integridad desde su cálculo, no autenticidad de la escena. No prometer cadena de custodia legal sin validación especializada.

## 6. Amenazas modeladas

Acceso horizontal, aislamiento tenant, URLs filtradas, cargas maliciosas, replay, pérdida de dispositivo, abuso de IA, secretos expuestos, dependencias vulnerables y operadores privilegiados.

## 7. Normativa aplicable (Ecuador)

Evaluar LOPDP y normativa aplicable: responsables/encargados, base jurídica, aviso, derechos, registro de tratamientos, evaluación de impacto cuando corresponda, transferencias internacionales, proveedores, retención, eliminación, conservación legal e incidentes. Validar con asesoría competente antes de datos reales. No fijar plazos legales sin revisión.

## 8. Reportes de seguridad

Contactar al equipo responsable antes de publicar cualquier vulnerabilidad. No exponer detalles de vulnerabilidades en issues públicos ni commits.
