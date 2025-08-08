# Digimon OTP App

Aplicación Flutter desarrollada para prueba técnica que implementa autenticación OTP y visualización de Digimon.

## Características

- **Gestión de claves con Firebase Remote Config**: Almacena y obtiene claves de cifrado y credenciales de autenticación
- **Cifrado nativo**: Implementa AES-256-CBC usando Method Channels para Android e iOS
- **Generación de OTP**: TOTP de 6 dígitos con sincronización NTP
- **Consumo de APIs**: Obtiene Digimon cada 30 segundos usando OTP válido
- **UI/UX moderna**: Interfaz creativa usando Flutter con GetX

## Arquitectura

```
lib/
├── controllers/          # Lógica de negocio con GetX
├── models/              # Modelos de datos
├── services/            # Servicios de API, Firebase, crypto
├── views/               # Pantallas de la aplicación
├── widgets/             # Componentes reutilizables
└── utils/               # Utilidades generales
```

## Configuración

### 1. Prerequisites
- Flutter SDK (>= 3.0.0)
- Android Studio / Xcode
- Firebase project configurado

### 2. Firebase Setup
1. Crear proyecto en Firebase Console
2. Agregar `google-services.json` en `android/app/`
3. Agregar `GoogleService-Info.plist` en `ios/Runner/`
4. Configurar Remote Config con las claves requeridas:
   - `key_request`: 8ab8305c9e074ea1283abded33064415
   - `key_response`: 44724c66b53e3eae3445ffc941ccabf3
   - `username`: SoftToken-Strat
   - `password`: db2aee8dac1fb3ad1fa6ba3dbd7622e0

### 3. API Configuration
La aplicación está configurada para usar la API en `http://34.160.137.130/v1` según las especificaciones de Postman proporcionadas.

### 4. Instalación
```bash
flutter pub get
flutter run
```

## Especificaciones Técnicas

### Cifrado/Descifrado
- **Algoritmo**: AES-256-CBC
- **Codificación**: Hexadecimal
- **Formato**: `iv_hex:encrypted_hex`
- **Clave**: SHA-256 de Key Response
- **Padding**: PKCS7

### OTP (TOTP)
- **Longitud**: 6 dígitos
- **Intervalo**: 30 segundos
- **Hash**: SHA-1
- **Tiempo**: Sincronizado con servidor NTP

### Endpoints
- `GET /v1/softtoken`: Obtiene encryptedKey cifrada
  - Response: `{"Success": true, "Response": "iv_hex:encrypted_hex"}`
- `POST /v1/digimon`: Obtiene Digimon aleatorio
  - Parámetros: `nickname`, `otp`, `encryptedKey`
  - Response: `{"Success": true, "Response": {...digimon_data...}}`

## Funcionalidades

1. **Inicialización**: Obtiene y desencripta la clave del servidor
2. **Generación OTP**: Crea códigos TOTP cada 30 segundos
3. **Visualización**: Muestra información completa del Digimon
4. **Gestión de estado**: Usa GetX para estado reactivo
5. **Almacenamiento**: Guarda datos sensibles de forma segura

## Estructura de Datos - Digimon

```json
{
  "name": "Agumon",
  "image": "https://digimon.shadowsmith.com/img/agumon.jpg",
  "levels": ["Rookie"],
  "attributes": ["Vaccine"],
  "types": ["Reptile"]
}
```

## Testing

Para probar la aplicación:
1. Configurar Firebase correctamente
2. Verificar conectividad con APIs
3. Comprobar generación de OTP
4. Validar flujo completo de obtención de Digimon

## Notas de Implementación

- El descifrado se realiza nativamente en cada plataforma (Android/iOS)
- El cifrado para encryptedKey usa implementación nativa completa
- La sincronización de tiempo usa servidores NTP
- El almacenamiento local es seguro usando Flutter Secure Storage
- La UI es completamente responsiva y accesible
- API configurada para `http://34.160.137.130/v1` según especificaciones Postman

## Principales Obstáculos y Retos del Desarrollo

### 🚧 Obstáculos Técnicos Superados:

1. **Cifrado Nativo AES-256-CBC**: Implementar desde cero en Android/iOS con Method Channels
2. **TOTP con NTP**: Sincronización temporal precisa con servidores de tiempo
3. **Parsing Complejo**: Estructura JSON anidada de la API de Digimon 
4. **Gestión de Estados**: Múltiples timers sincronizados con UI reactiva
5. **Almacenamiento Seguro**: Manejo de claves sensibles con Flutter Secure Storage

### 🌟 Parte Más Interesante:

La **implementación bidireccional de Method Channels** para cifrado/descifrado nativo fue lo más fascinante. Crear un puente completo entre Flutter y código nativo con operaciones criptográficas simétricas en Android (Kotlin) e iOS (Swift), asegurando máxima seguridad y performance nativa.

*Ver archivo `DESARROLLO.md` para detalles completos de retos y soluciones implementadas.*
