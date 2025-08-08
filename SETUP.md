# Configuración Rápida - Digimon OTP App

## Pasos para ejecutar la aplicación

### 1. Instalar Flutter
Si no tienes Flutter instalado:
```bash
# macOS
brew install --cask flutter

# O descarga desde: https://flutter.dev/docs/get-started/install
```

### 2. Configurar Firebase

#### 2.1 Crear proyecto Firebase
1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Crea un nuevo proyecto llamado "digimon-otp-app"
3. Habilita "Remote Config" en el panel izquierdo

#### 2.2 Configurar Remote Config
En Firebase Console > Remote Config, agregar estos parámetros:
- `key_request`: `8ab8305c9e074ea1283abded33064415`
- `key_response`: `44724c66b53e3eae3445ffc941ccabf3`
- `username`: `SoftToken-Strat`
- `password`: `db2aee8dac1fb3ad1fa6ba3dbd7622e0`

#### 2.3 Descargar archivos de configuración
1. **Android**: Descarga `google-services.json` y colócalo en `android/app/`
2. **iOS**: Descarga `GoogleService-Info.plist` y colócalo en `ios/Runner/`

### 3. Ejecutar la aplicación
```bash
cd digimonapp
flutter pub get
flutter run
```

## API Endpoints Configurados
- Base URL: `http://34.160.137.130/v1`
- GET `/softtoken` - Obtener clave encriptada
- POST `/digimon` - Obtener Digimon con OTP

## Funcionalidad Principal
1. Al abrir la app, automáticamente:
   - Obtiene la clave encriptada del servidor
   - La descifra usando las claves de Firebase
   - Genera OTP cada 30 segundos
   - Consume `/digimon` cada 30 segundos con OTP válido

2. La UI muestra:
   - Campo para cambiar nickname
   - OTP actual con contador
   - Información completa del Digimon obtenido

## Notas Importantes
- La aplicación necesita conexión a internet
- El descifrado funciona nativamente en Android/iOS
- El cifrado de encryptedKey usa implementación nativa completa
- Los Firebase Remote Config values son necesarios para funcionar

## Solución de Problemas
- **Error de Firebase**: Verificar que `google-services.json` e `GoogleService-Info.plist` están en los lugares correctos
- **Error de API**: La IP `34.160.137.130` debe estar accesible
- **Error de OTP**: Verificar que las claves de Firebase Remote Config sean correctas