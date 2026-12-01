# ClaimAR · Frontend (Flutter)

App móvil de ClaimAR. El enfoque del proyecto y sus fases están en el
[README principal](../README.md).

## Ejecutar

```bash
flutter pub get
flutter emulators --launch Medium_Phone_API_37.0   # o el emulador que tengas
flutter run                                        # o: flutter run -d chrome
```

Por ahora todo funciona con datos simulados (`lib/shared/data/mock_repository.dart`).
Usuarios de prueba: `inspector@claimar.app`, `ajustador@claimar.app`,
`supervisor@claimar.app`, `admin@claimar.app` (contraseña `demo123`).
