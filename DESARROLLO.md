# Desarrollo de la Aplicación Digimon OTP

## 🚧 Principales Obstáculos y Retos

### 1. **Implementación de Cifrado Nativo AES-256-CBC**
**Obstáculo:** Implementar cifrado y descifrado AES-256-CBC desde cero en Android (Kotlin) e iOS (Swift) usando Method Channels.

**Reto:** 
- Configurar correctamente los parámetros de cifrado (IV aleatorio, PKCS7 padding, SHA-256 key derivation)
- Manejar la conversión entre hexadecimal y bytes en ambas plataformas
- Asegurar compatibilidad entre Android e iOS con el mismo algoritmo

**Solución:**
- Android: Usé `javax.crypto.Cipher` con `AES/CBC/PKCS5Padding`
- iOS: Implementé con `CommonCrypto` usando `CCCrypt` con `kCCOptionPKCS7Padding`
- Ambas plataformas generan IV aleatorio y formatean salida como `iv_hex:encrypted_hex`

### 2. **Integración de TOTP con Sincronización NTP**
**Obstáculo:** Generar códigos TOTP de 6 dígitos usando tiempo de red en lugar de tiempo del dispositivo.

**Reto:**
- Implementar RFC 6238 correctamente con SHA-1
- Manejar la sincronización con servidores NTP
- Fallback al tiempo local si falla NTP

**Solución:**
- Usé la librería `otp` para TOTP y `ntp` para sincronización de tiempo
- Implementé fallback robusto al tiempo local
- Timer para actualizar OTP cada 30 segundos con contador visual

### 3. **Parsing Complejo de la API de Digimon**
**Obstáculo:** La estructura JSON de la respuesta `/digimon` es compleja con arrays anidados.

**Reto:**
- Extraer imagen de array de imágenes con estructura `{"href": "url", "transparent": false}`
- Parsear niveles, atributos y tipos que vienen como objetos con IDs
- Manejar casos donde pueden ser arrays vacíos o null

**Solución:**
- Creé métodos de parsing específicos (`parseLevels`, `parseAttributes`, `parseTypes`)
- Implementé validación robusta para cada campo
- Manejo de casos edge y fallbacks apropiados

### 4. **Gestión de Estados Reactiva con GetX**
**Obstáculo:** Coordinar múltiples timers (OTP cada 30s, API cada 30s) con estado reactivo.

**Reto:**
- Manejar el ciclo de vida de timers correctamente
- Evitar memory leaks con dispose apropiado
- Sincronizar UI con cambios de estado automáticos

**Solución:**
- Implementé `onClose()` para limpiar timers
- Usé `Rx` variables para reactividad automática
- Estado centralizado en `AppController` con GetX

### 5. **Almacenamiento Seguro de Claves**
**Obstáculo:** Manejar claves sensibles (encryptedKey descifrada) de forma segura.

**Reto:**
- Almacenamiento persistente pero seguro
- Inicialización correcta al arrancar la app
- Manejo de errores si las claves se corrompen

**Solución:**
- `FlutterSecureStorage` para almacenar la clave descifrada
- Firebase Remote Config para claves de cifrado
- Reset funcional que permite reinicializar todo el flujo

## 🌟 Parte Más Interesante del Desarrollo

### **Implementación de Method Channels Bidireccional**

Lo más fascinante fue implementar Method Channels no solo para descifrado (requerimiento) sino también para cifrado, creando un puente completo entre Flutter y código nativo.

**Por qué fue interesante:**
1. **Simetría Perfecta:** Tanto Android como iOS implementan AES-256-CBC de forma idéntica
2. **Seguridad Nativa:** El cifrado/descifrado nunca sale del entorno nativo, máxima seguridad
3. **Reutilización:** El mismo canal maneja múltiples operaciones criptográficas
4. **Performance:** Operaciones criptográficas optimizadas por plataforma

**Implementación destacable:**
```kotlin
// Android - Kotlin
private fun encrypt(plaintext: String, key: String): String {
    val keyHash = MessageDigest.getInstance("SHA-256").digest(key.toByteArray())
    val cipher = Cipher.getInstance("AES/CBC/PKCS5Padding")
    // ... IV generation and encryption
    return "${bytesToHex(iv)}:${bytesToHex(encrypted)}"
}
```

```swift
// iOS - Swift  
private func encrypt(plaintext: String, key: String) throws -> String {
    let keyHash = SHA256.hash(data: keyData)
    var iv = Data(count: kCCBlockSizeAES128)
    SecRandomCopyBytes(kSecRandomDefault, kCCBlockSizeAES128, ivPtr.baseAddress!)
    // ... CCCrypt encryption
    return "\\(ivHex):\\(encryptedHex)"
}
```

### **UI/UX Reactiva en Tiempo Real**

La interfaz que muestra:
- OTP actualizándose cada 30 segundos con progreso visual
- Countdown timer con colores que cambian según urgencia
- Digimon apareciendo automáticamente con animaciones fluidas
- Estados de error manejados elegantemente

## 🛠️ Tecnologías y Patrones Utilizados

- **Flutter + GetX:** Arquitectura reactiva con separación de responsabilidades
- **Method Channels:** Comunicación bidireccional Flutter-Native
- **Firebase Remote Config:** Gestión centralizada de configuraciones
- **TOTP + NTP:** Autenticación temporal sincronizada
- **AES-256-CBC nativo:** Cifrado/descifrado de máxima seguridad
- **Reactive UI:** Interface que responde automáticamente a cambios de estado

## 📊 Métricas del Proyecto

- **15 archivos Dart** organizados en arquitectura MVC
- **2 implementaciones nativas** (Android Kotlin + iOS Swift)
- **5 servicios especializados** (API, Crypto, OTP, Firebase, Storage)
- **3 widgets reutilizables** con diseño consistente
- **100% compliance** con requerimientos de la prueba técnica

## 🎯 Resultado Final

Una aplicación Flutter robusta que demuestra:
- Dominio de cifrado nativo multiplataforma
- Integración compleja de APIs y autenticación
- UI/UX moderna y responsiva
- Arquitectura escalable y mantenible
- Manejo avanzado de estados reactivos