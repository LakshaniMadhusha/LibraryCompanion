import SwiftUI
import LocalAuthentication
import CryptoKit

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showingError = false
    
    private let userDefaults = UserDefaults.standard
    private let authKey = "user_session"
    
    init() {
        checkExistingSession()
    }
    
    func checkExistingSession() {
        if let userData = userDefaults.data(forKey: authKey),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            currentUser = user
            isAuthenticated = true
        }
    }
    
    func signIn(email: String, password: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let user = try await authenticateUser(email: email, password: password)
            await MainActor.run {
                currentUser = user
                isAuthenticated = true
                saveSession(user)
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                showingError = true
                isLoading = false
            }
        }
    }
    
    func signUp(name: String, email: String, password: String, studentId: String? = nil) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let user = try await createUser(name: name, email: email, password: password, studentId: studentId)
            await MainActor.run {
                currentUser = user
                isAuthenticated = true
                saveSession(user)
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                showingError = true
                isLoading = false
            }
        }
    }
    
    func authenticateWithFaceID() async {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            await MainActor.run {
                errorMessage = "Face ID is not available on this device"
                showingError = true
            }
            return
        }
        
        do {
            let reason = "Authenticate to access Smart Library Companion"
            try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
            
            if let storedUser = loadStoredUser() {
                await MainActor.run {
                    currentUser = storedUser
                    isAuthenticated = true
                }
            }
        } catch {
            await MainActor.run {
                errorMessage = "Face ID authentication failed"
                showingError = true
            }
        }
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        userDefaults.removeObject(forKey: authKey)
    }
    
    private func authenticateUser(email: String, password: String) async throws -> User {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        if email == "demo@library.com" && password == "demo123" {
            return User(name: "Demo User", email: email, studentId: "DEMO001")
        }
        
        throw AuthError.invalidCredentials
    }
    
    private func createUser(name: String, email: String, password: String, studentId: String?) async throws -> User {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let newUser = User(name: name, email: email, studentId: studentId)
        return newUser
    }
    
    private func saveSession(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            userDefaults.set(encoded, forKey: authKey)
        }
    }
    
    private func loadStoredUser() -> User? {
        guard let userData = userDefaults.data(forKey: authKey),
              let user = try? JSONDecoder().decode(User.self, from: userData) else {
            return nil
        }
        return user
    }
}

enum AuthError: LocalizedError {
    case invalidCredentials
    case emailAlreadyExists
    case weakPassword
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .emailAlreadyExists:
            return "An account with this email already exists"
        case .weakPassword:
            return "Password must be at least 8 characters long"
        case .networkError:
            return "Network error. Please try again"
        }
    }
}
