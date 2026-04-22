import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var isSignUp = false
    @State private var showingFaceID = false
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.black, Color.blue.opacity(0.3)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    VStack(spacing: 30) {
                        Image(systemName: "books.vertical.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Smart Library")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Your intelligent reading companion")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.bottom, 50)
                    
                    if isSignUp {
                        SignUpView()
                    } else {
                        SignInView()
                    }
                    
                    HStack {
                        Text(isSignUp ? "Already have an account?" : "Don't have an account?")
                            .foregroundColor(.gray)
                        
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                isSignUp.toggle()
                            }
                        }) {
                            Text(isSignUp ? "Sign In" : "Sign Up")
                                .foregroundColor(.blue)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding(.top, 20)
                    
                    if !isSignUp {
                        FaceIDButton()
                            .padding(.top, 30)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 30)
            }
        }
        .navigationBarHidden(true)
        .alert("Error", isPresented: $authViewModel.showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(authViewModel.errorMessage ?? "An unknown error occurred")
        }
        .overlay {
            if authViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                    .frame(width: 100, height: 100)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(15)
            }
        }
    }
}

struct SignInView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showingPassword = false
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 15) {
                TextField("Email", text: $email)
                    .textFieldStyle(CustomTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                HStack {
                    if showingPassword {
                        TextField("Password", text: $password)
                    } else {
                        SecureField("Password", text: $password)
                    }
                    
                    Button(action: {
                        showingPassword.toggle()
                    }) {
                        Image(systemName: showingPassword ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .textFieldStyle(CustomTextFieldStyle())
            }
            
            Button(action: {
                Task {
                    await authViewModel.signIn(email: email, password: password)
                }
            }) {
                Text("Sign In")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
            }
            .disabled(email.isEmpty || password.isEmpty || authViewModel.isLoading)
            .opacity(email.isEmpty || password.isEmpty || authViewModel.isLoading ? 0.6 : 1)
            
            HStack {
                Spacer()
                Button("Forgot Password?") {
                    
                }
                .foregroundColor(.blue)
                .font(.caption)
            }
        }
    }
}

struct SignUpView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var studentId = ""
    @State private var showingPassword = false
    @State private var showingConfirmPassword = false
    
    private var isFormValid: Bool {
        !name.isEmpty && !email.isEmpty && !password.isEmpty && 
        password.count >= 8 && password == confirmPassword
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                TextField("Full Name", text: $name)
                    .textFieldStyle(CustomTextFieldStyle())
                
                TextField("Email", text: $email)
                    .textFieldStyle(CustomTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                TextField("Student ID (Optional)", text: $studentId)
                    .textFieldStyle(CustomTextFieldStyle())
                
                HStack {
                    if showingPassword {
                        TextField("Password", text: $password)
                    } else {
                        SecureField("Password", text: $password)
                    }
                    
                    Button(action: {
                        showingPassword.toggle()
                    }) {
                        Image(systemName: showingPassword ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .textFieldStyle(CustomTextFieldStyle())
                
                HStack {
                    if showingConfirmPassword {
                        TextField("Confirm Password", text: $confirmPassword)
                    } else {
                        SecureField("Confirm Password", text: $confirmPassword)
                    }
                    
                    Button(action: {
                        showingConfirmPassword.toggle()
                    }) {
                        Image(systemName: showingConfirmPassword ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .textFieldStyle(CustomTextFieldStyle())
                
                if password.count < 8 && !password.isEmpty {
                    HStack {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(.orange)
                            .font(.caption)
                        Text("Password must be at least 8 characters")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                
                if password != confirmPassword && !confirmPassword.isEmpty {
                    HStack {
                        Image(systemName: "xmark.circle")
                            .foregroundColor(.red)
                            .font(.caption)
                        Text("Passwords don't match")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Button(action: {
                Task {
                    await authViewModel.signUp(
                        name: name, 
                        email: email, 
                        password: password, 
                        studentId: studentId.isEmpty ? nil : studentId
                    )
                }
            }) {
                Text("Create Account")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
            }
            .disabled(!isFormValid || authViewModel.isLoading)
            .opacity(!isFormValid || authViewModel.isLoading ? 0.6 : 1)
        }
    }
}

struct FaceIDButton: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Button(action: {
            Task {
                await authViewModel.authenticateWithFaceID()
            }
        }) {
            HStack(spacing: 15) {
                Image(systemName: "faceid")
                    .font(.title2)
                
                Text("Sign in with Face ID")
                    .font(.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.green.opacity(0.8), Color.green]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(25)
        }
        .disabled(authViewModel.isLoading)
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
    }
}

#Preview {
    AuthView()
        .environmentObject(AuthViewModel())
        .preferredColorScheme(.dark)
}
