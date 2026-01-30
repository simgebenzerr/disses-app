import SwiftUI
import FirebaseAuth

// MARK: - View Layer
/// Manages user authentication lifecycle including Login, Registration, and Session Persistence.
struct LoginView: View {
    
    // MARK: - Persistence & Environment
    @AppStorage("hasAcceptedAgreement") var hasAcceptedAgreement: Bool = false
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    
    // MARK: - Internal State
    @State private var isLoggedIn = false
    @State private var showAgreementSheet = false
    @State private var email = ""
    @State private var password = ""
    @State private var passwordConfirm = ""
    @State private var errorMessage = ""
    @State private var isSignUpMode = false

    var body: some View {
        Group {
            if isLoggedIn {
                FeedView()
            } else {
                loginContent
            }
        }
        .sheet(isPresented: $showAgreementSheet) {
            AgreementView(isPresented: $showAgreementSheet)
        }
        .onChange(of: hasAcceptedAgreement) { newValue in
            if newValue {
                withAnimation { isLoggedIn = true }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - UI Components
extension LoginView {
    
    private var loginContent: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 30) {
                Spacer()
                headerSection
                Spacer()
                inputFormSection
                actionButton
                toggleModeButton
                Spacer().frame(height: 40)
            }
        }
    }
    
    private var backgroundLayer: some View {
        Image("arka_plan")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
            .clipped()
            .blur(radius: 8)
            .overlay(Color.black.opacity(0.4))
            .edgesIgnoringSafeArea(.all)
    }
    
    private var headerSection: some View {
        VStack(spacing: 15) {
            Text("DIŞSES")
                .font(.system(size: 54, weight: .thin, design: .monospaced))
                .foregroundColor(.white)
                .tracking(12)
            
            Text(isSignUpMode ? "REGISTRATION" : "AUTHENTICATION")
                .font(.system(size: 12, weight: .light, design: .monospaced))
                .foregroundColor(.white.opacity(0.6))
                .tracking(4)
        }
    }
    
    private var inputFormSection: some View {
        VStack(spacing: 15) {
            AuthTextField(placeholder: "Email Address", text: $email)
            AuthSecureField(placeholder: "Password", text: $password)
            
            if isSignUpMode {
                AuthSecureField(placeholder: "Confirm Password", text: $passwordConfirm)
                    .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
            }
            
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.red.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding(.horizontal, 40)
    }
    
    private var actionButton: some View {
        Button {
            isSignUpMode ? handleSignUp() : handleLogin()
        } label: {
            Text(isSignUpMode ? "SIGN UP" : "LOG IN")
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.2), lineWidth: 0.5))
        }
        .padding(.horizontal, 50)
    }
    
    private var toggleModeButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isSignUpMode.toggle()
                errorMessage = ""
            }
        } label: {
            HStack(spacing: 5) {
                Text(isSignUpMode ? "Already have an account?" : "New here?")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.white.opacity(0.5))
                
                Text(isSignUpMode ? "LOG IN" : "SIGN UP")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .padding(.vertical, 10)
        }
    }
}

// MARK: - Business Logic: Firebase Auth
extension LoginView {
    
    private func handleSignUp() {
        let allowedDomain = "@sirketadi.com"
        
        guard email.lowercased().hasSuffix(allowedDomain) else {
            errorMessage = "Invalid Domain: \(allowedDomain) required."
            return
        }
        
        guard password == passwordConfirm else {
            errorMessage = "Passwords do not match."
            return
        }
        
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                errorMessage = error.localizedDescription
            } else {
                checkAgreementStatus()
            }
        }
    }
    
    private func handleLogin() {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                errorMessage = "Authentication Failed."
            } else {
                checkAgreementStatus()
            }
        }
    }
    
    private func checkAgreementStatus() {
        if hasAcceptedAgreement {
            withAnimation { isLoggedIn = true }
        } else {
            showAgreementSheet = true
        }
    }
}

// MARK: - Custom Internal Controls
struct AuthTextField: View {
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        TextField(placeholder, text: $text)
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .font(.system(size: 14, design: .monospaced))
            .autocapitalization(.none)
            .disableAutocorrection(true)
    }
}

struct AuthSecureField: View {
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        SecureField(placeholder, text: $text)
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .font(.system(size: 14, design: .monospaced))
    }
}

#Preview {
    LoginView()
}
