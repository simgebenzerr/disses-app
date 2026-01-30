import SwiftUI
import FirebaseFirestore
import FirebaseAuth

// MARK: - View Layer
/// Renders user-specific content analytics and personal signal history.
struct ProfileView: View {
    
    // MARK: - State & Persistence
    @AppStorage("isDarkMode") private var isDarkMode: Bool = true
    @State private var myPosts: [Post] = []
    
    // MARK: - Computed Properties
    /// Aggregates net reputation score based on global interactions.
    private var totalReputation: Int {
        myPosts.reduce(0) { $1.likes.count - $1.dislikes.count + $0 }
    }

    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 25) {
                reputationHeader
                Divider().background(Color.gray.opacity(0.3))
                contentSection
            }
        }
        .onAppear(perform: fetchUserArchive)
    }
}

// MARK: - UI Components
extension ProfileView {
    
    private var backgroundLayer: some View {
        (isDarkMode ? Color.black : Color(white: 0.95))
            .ignoresSafeArea()
    }
    
    private var reputationHeader: some View {
        VStack(spacing: 8) {
            Text("GLOBAL REPUTATION")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.gray)
            
            Text("\(totalReputation)")
                .font(.system(size: 48, weight: .thin, design: .monospaced))
                .foregroundColor(isDarkMode ? .white : .black)
        }
        .padding(.top, 30)
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("MY SIGNALS")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.gray)
                .padding(.horizontal)

            ScrollView {
                VStack(spacing: 0) {
                    if myPosts.isEmpty {
                        emptyStateLabel
                    } else {
                        ForEach(myPosts) { post in
                            FeedCardView(isDarkMode: isDarkMode, post: post)
                        }
                    }
                }
            }
        }
    }
    
    private var emptyStateLabel: some View {
        Text("No signals broadcasted yet.")
            .font(.system(size: 14, design: .monospaced))
            .foregroundColor(.gray)
            .padding(.top, 50)
    }
}

// MARK: - Data Operations: Firestore
extension ProfileView {
    
    /// Syncs personal signal archive from Firestore using owner-based filtering.
    private func fetchUserArchive() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        Firestore.firestore().collection("Posts")
            .whereField("userId", isEqualTo: uid)
            .order(by: "date", descending: true)
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                
                self.myPosts = documents.compactMap { doc in
                    let data = doc.data()
                    return Post(
                        id: doc.documentID,
                        text: data["text"] as? String ?? "",
                        date: (data["date"] as? Timestamp)?.dateValue() ?? Date(),
                        userId: data["userId"] as? String ?? "",
                        likes: data["likes"] as? [String] ?? [],
                        dislikes: data["dislikes"] as? [String] ?? []
                    )
                }
            }
    }
}

// MARK: - Preview System
#Preview {
    ProfileView()
}
