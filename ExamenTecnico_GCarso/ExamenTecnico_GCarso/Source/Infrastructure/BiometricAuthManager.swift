//
//  BiometricAuthManager.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import LocalAuthentication

protocol BiometricAuthManagerProtocol {
    func authenticate() async -> Bool
    func canAuthenticate() -> Bool
}

final class BiometricAuthManager: BiometricAuthManagerProtocol {
    private let context = LAContext()
    
    func canAuthenticate() -> Bool {
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    func authenticate() async -> Bool {
        let reason = "Autenticación requerida para acceder a tus favoritos."
        
        do {
            let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
            return success
        } catch {
            return false
        }
    }
}
