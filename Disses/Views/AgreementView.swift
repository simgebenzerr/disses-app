import SwiftUI

// MARK: - View Layer
/// Manages user consent and legal compliance before granting app access.
struct AgreementView: View {
    
    // MARK: - State & Persistence
    @AppStorage("hasAcceptedAgreement") var hasAcceptedAgreement: Bool = false
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 40) {
                Spacer()
                
                // MARK: - Branding
                Image(systemName: "shield.details.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.8))
                
                VStack(spacing: 20) {
                    Text("DIŞSES PROTOKOLÜ")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .tracking(4)
                        .foregroundColor(.white)
                    
                    Text("Gerçek hayatta fısıldayamadıklarını, burada özgürce haykırman için anonim bir alan kurduk. Paylaşılan tüm 'sinyallerin' sorumluluğu tamamen kullanıcıya aittir.")
                        .font(.system(size: 14, design: .monospaced))
                        .lineSpacing(6)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 30)
                }
                
                Spacer()
                
                // MARK: - Action Buttons
                HStack(spacing: 20) {
                    dismissButton
                    acceptButton
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
    }
    
    // MARK: - UI Components
    
    private var dismissButton: some View {
        Button {
            isPresented = false
        } label: {
            Text("REDDET")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.white.opacity(0.05))
        }
    }
    
    private var acceptButton: some View {
        Button {
            hasAcceptedAgreement = true
            isPresented = false
        } label: {
            Text("ONAYLIYORUM")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.white)
        }
    }
}

// MARK: - Preview
#Preview {
    AgreementView(isPresented: .constant(true))
}
