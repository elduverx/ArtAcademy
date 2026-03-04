import LocalAuthentication
import SwiftUI

@Observable
class AuthManager {
    var isAuthenticated = false
    var authError: String?
    
    func authenticate() {
        let context = LAContext()
        var error: NSError?
        
        // Comprobar si la biometría está disponible
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Accede a tu academia de arte de forma segura."
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        self.isAuthenticated = true
                    } else {
                        self.authError = authenticationError?.localizedDescription ?? "Error al autenticar"
                    }
                }
            }
        } else {
            // Si no hay biometría, permitimos entrar (en un MVP real aquí pedirías PIN)
            self.isAuthenticated = true 
        }
    }
    
    func logout() {
        isAuthenticated = false
        authError = nil
    }
}
