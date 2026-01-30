import SwiftUI
import FirebaseFirestore
import FirebaseAuth

// MARK: - View Layer
/// Provides a modal interface for content creation and Firestore synchronization.
struct PostView: View {
    
    // MARK: - Internal State
    @Binding var isPresented: Bool
    @State private var postText: String = ""
    @State private var isSending: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    headerSection
                    editorSection
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - UI Components
extension PostView {
    
    private var headerSection: some View {
        HStack {
            Button("İptal") { isPresented = false }
                .foregroundColor(.gray)
                .font(.system(size: 14, design: .monospaced))
            
            Spacer()
            
            Text("NEW SIGNAL")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .tracking(2)
            
            Spacer()
            
            submissionButton
        }
        .padding()
    }
    
    private var submissionButton: some View {
        Button(action: publishContent) {
            if isSending {
                ProgressView().tint(.white)
            } else {
                Text("PAYLAŞ")
                    .foregroundColor(postText.isEmpty ? .gray : .white)
            }
        }
        .font(.system(size: 14, weight: .bold, design: .monospaced))
        .disabled(postText.isEmpty || isSending)
    }
    
    private var editorSection: some View {
        ZStack(alignment: .topLeading) {
            if postText.isEmpty {
                Text("Düşüncelerini buraya bırak...")
                    .foregroundColor(.white.opacity(0.3))
                    .font(.system(size: 16, design: .monospaced))
                    .padding(.top, 12)
                    .padding(.leading, 5)
            }
            
            TextEditor(text: $postText)
                .font(.system(size: 16, design: .monospaced))
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
        }
        .padding(.horizontal)
    }
}

// MARK: - Business Logic: Persistence
extension PostView {
    
    /// Transmits the post payload to the Firestore 'Posts' collection.
    private func publishContent() {
        isSending = true
        let db = Firestore.firestore()
        
        // Document mapping for cloud persistence
        let payload: [String: Any] = [
            "text": postText,
            "date": Timestamp(date: Date()),
            "userId": Auth.auth().currentUser?.uid ?? "Unknown",
            "likes": [String](),      // Initializing empty interaction arrays
            "dislikes": [String]()
        ]
        
        db.collection("Posts").addDocument(data: payload) { error in
            isSending = false
            if let error = error {
                print("Write operation failed: \(error.localizedDescription)")
            } else {
                isPresented = false
            }
        }
    }
}

// MARK: - Preview System
#Preview {
    PostView(isPresented: .constant(true))
}
