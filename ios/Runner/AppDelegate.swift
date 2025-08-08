import UIKit
import Flutter
import CryptoKit
import CommonCrypto

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
        let cryptoChannel = FlutterMethodChannel(name: "crypto_channel", binaryMessenger: controller.binaryMessenger)
        
        cryptoChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "decrypt":
                guard let args = call.arguments as? Dictionary<String, Any>,
                      let data = args["data"] as? String,
                      let key = args["key"] as? String else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing arguments", details: nil))
                    return
                }
                
                do {
                    let decrypted = try self.decrypt(encryptedData: data, key: key)
                    result(decrypted)
                } catch {
                    result(FlutterError(code: "DECRYPT_ERROR", message: error.localizedDescription, details: nil))
                }
            case "encrypt":
                guard let args = call.arguments as? Dictionary<String, Any>,
                      let data = args["data"] as? String,
                      let key = args["key"] as? String else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing arguments", details: nil))
                    return
                }
                
                do {
                    let encrypted = try self.encrypt(plaintext: data, key: key)
                    result(encrypted)
                } catch {
                    result(FlutterError(code: "ENCRYPT_ERROR", message: error.localizedDescription, details: nil))
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    private func decrypt(encryptedData: String, key: String) throws -> String {
        // Handle both hex and base64 formats
        var ivData: Data?
        var encryptedDataBytes: Data?
        
        let parts = encryptedData.components(separatedBy: ":")
        guard parts.count == 2 else {
            throw NSError(domain: "CryptoError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid encrypted data format"])
        }
        
        // Try hex format first
        if let iv = Data(fromHexString: parts[0]),
           let encrypted = Data(fromHexString: parts[1]) {
            ivData = iv
            encryptedDataBytes = encrypted
        } else if let iv = Data(base64Encoded: parts[0]),
                  let encrypted = Data(base64Encoded: parts[1]) {
            // Try base64 format
            ivData = iv
            encryptedDataBytes = encrypted
        } else {
            throw NSError(domain: "CryptoError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid data format (neither hex nor base64)"])
        }
        
        guard let iv = ivData, let encrypted = encryptedDataBytes else {
            throw NSError(domain: "CryptoError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to parse encrypted data"])
        }
        
        let keyData = Data(key.utf8)
        let keyHash = SHA256.hash(data: keyData)
        let keyBytes = Data(keyHash)
        
        var decrypted = Data(count: encrypted.count + kCCBlockSizeAES128)
        var decryptedLength: size_t = 0
        let decryptedCount = decrypted.count
        
        let status = keyBytes.withUnsafeBytes { keyPtr in
            iv.withUnsafeBytes { ivPtr in
                encrypted.withUnsafeBytes { encryptedPtr in
                    decrypted.withUnsafeMutableBytes { decryptedPtr in
                        CCCrypt(CCOperation(kCCDecrypt),
                               CCAlgorithm(kCCAlgorithmAES),
                               CCOptions(kCCOptionPKCS7Padding),
                               keyPtr.baseAddress, keyBytes.count,
                               ivPtr.baseAddress,
                               encryptedPtr.baseAddress, encrypted.count,
                               decryptedPtr.baseAddress, decryptedCount,
                               &decryptedLength)
                    }
                }
            }
        }
        
        guard status == kCCSuccess else {
            throw NSError(domain: "CryptoError", code: 3, userInfo: [NSLocalizedDescriptionKey: "Decryption failed"])
        }
        
        decrypted.count = decryptedLength
        return String(data: decrypted, encoding: .utf8) ?? ""
    }
    
    private func encrypt(plaintext: String, key: String) throws -> String {
        let keyData = Data(key.utf8)
        let keyHash = SHA256.hash(data: keyData)
        let keyBytes = Data(keyHash)
        
        var iv = Data(count: kCCBlockSizeAES128)
        let result = iv.withUnsafeMutableBytes { ivPtr in
            SecRandomCopyBytes(kSecRandomDefault, kCCBlockSizeAES128, ivPtr.baseAddress!)
        }
        
        guard result == errSecSuccess else {
            throw NSError(domain: "CryptoError", code: 4, userInfo: [NSLocalizedDescriptionKey: "Failed to generate IV"])
        }
        
        let plaintextData = Data(plaintext.utf8)
        var encrypted = Data(count: plaintextData.count + kCCBlockSizeAES128)
        var encryptedLength: size_t = 0
        let encryptedCount = encrypted.count
        
        let status = keyBytes.withUnsafeBytes { keyPtr in
            iv.withUnsafeBytes { ivPtr in
                plaintextData.withUnsafeBytes { plaintextPtr in
                    encrypted.withUnsafeMutableBytes { encryptedPtr in
                        CCCrypt(CCOperation(kCCEncrypt),
                               CCAlgorithm(kCCAlgorithmAES),
                               CCOptions(kCCOptionPKCS7Padding),
                               keyPtr.baseAddress, keyBytes.count,
                               ivPtr.baseAddress,
                               plaintextPtr.baseAddress, plaintextData.count,
                               encryptedPtr.baseAddress, encryptedCount,
                               &encryptedLength)
                    }
                }
            }
        }
        
        guard status == kCCSuccess else {
            throw NSError(domain: "CryptoError", code: 5, userInfo: [NSLocalizedDescriptionKey: "Encryption failed"])
        }
        
        encrypted.count = encryptedLength
        
        let ivHex = iv.map { String(format: "%02x", $0) }.joined()
        let encryptedHex = encrypted.map { String(format: "%02x", $0) }.joined()
        
        return "\(ivHex):\(encryptedHex)"
    }
}

extension Data {
    init?(fromHexString string: String) {
        // Remove any whitespace or non-hex characters
        let cleanedString = string.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
        
        // Check if string has even length
        guard cleanedString.count % 2 == 0 else {
            return nil
        }
        
        let len = cleanedString.count / 2
        var data = Data(capacity: len)
        for i in 0..<len {
            let j = cleanedString.index(cleanedString.startIndex, offsetBy: i*2)
            let k = cleanedString.index(j, offsetBy: 2)
            let bytes = cleanedString[j..<k]
            if var num = UInt8(bytes, radix: 16) {
                data.append(&num, count: 1)
            } else {
                return nil
            }
        }
        self = data
    }
}
