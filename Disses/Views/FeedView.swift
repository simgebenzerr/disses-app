import SwiftUI
import FirebaseFirestore
import FirebaseAuth

// MARK: - View Layer
struct FeedView: View {
    
    // MARK: - Environment & State
    @AppStorage("isDarkMode") private var isDarkMode: Bool = true
    @State private var showPostSheet = false
    @State private var showProfile = false
    @State private var posts: [Post] = []
    @State private var isLoggedOut = false

    var body: some View {
        NavigationStack {
            ZStack {
                if isLoggedOut {
                    LoginView()
                } else {
                    mainContent
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showPostSheet) {
                PostView(isPresented: $showPostSheet)
            }
            .onAppear(perform: fetchPosts)
            .navigationDestination(isPresented: $showProfile) {
                ProfileView()
            }
        }
    }

    // MARK: - UI Components
    
    private var mainContent: some View {
        ZStack(alignment: .bottomTrailing) {
            (isDarkMode ? Color.black : Color(white: 0.95))
                .ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                
                if posts.isEmpty {
                    emptyStateView
                } else {
                    feedList
                }
            }
            
            logoutButton
        }
    }
    
    private var headerBar: some View {
        HStack {
            Button { isDarkMode.toggle() } label: {
                Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                    .font(.system(size: 16))
                    .foregroundColor(isDarkMode ? .gray : .orange)
            }
            .padding(.leading, 15)

            Spacer()

            Text("DIŞSES")
                .font(.system(size: 20, weight: .thin, design: .monospaced))
                .tracking(10)
                .foregroundColor(isDarkMode ? .white : .black)
                .offset(x: 15)

            Spacer()

            HStack(spacing: 20) {
                Button { showProfile = true } label: {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(isDarkMode ? .white : .black)
                }
                
                Button { showPostSheet = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(isDarkMode ? .white : .black)
                }
            }
            .padding(.trailing, 15)
        }
        .padding(.vertical, 15)
        .background(isDarkMode ? .black : .white)
    }

    private var emptyStateView: some View {
        VStack(spacing: 15) {
            Spacer()
            Image(systemName: "quote.bubble")
                .font(.system(size: 40, weight: .thin))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("Henüz bir fısıltı yok...\nSessizliği ilk sen boz.")
                .font(.system(size: 14, design: .monospaced))
                .multilineTextAlignment(.center)
                .foregroundColor(.gray.opacity(0.8))
                .lineSpacing(4)
            Spacer()
        }
        .padding(.bottom, 100)
    }
    
    private var feedList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(posts) { post in
                    FeedCardView(isDarkMode: isDarkMode, post: post)
                }
            }
        }
    }
    
    private var logoutButton: some View {
        Button(action: logoutUser) {
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16))
                    .foregroundColor(.red.opacity(0.7))
            }
        }
        .padding(.trailing, 20)
        .padding(.bottom, 30)
    }

    // MARK: - Data Operations
    
    /// Establishes a real-time listener with Firestore to sync content updates.
    private func fetchPosts() {
        Firestore.firestore()
            .collection("Posts")
            .order(by: "date", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else { return }

                self.posts = documents.compactMap { doc in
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

    private func logoutUser() {
        try? Auth.auth().signOut()
        withAnimation { isLoggedOut = true }
    }
}

// MARK: - Supporting Views
struct FeedCardView: View {
    let isDarkMode: Bool
    let post: Post
    @State private var showDeleteAlert = false

    private var isLiked: Bool {
        post.likes.contains(Auth.auth().currentUser?.uid ?? "")
    }

    private var isDisliked: Bool {
        post.dislikes.contains(Auth.auth().currentUser?.uid ?? "")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(post.text)
                .font(.system(size: 15, weight: .regular, design: .monospaced))
                .foregroundColor(isDarkMode ? .white : .black)
                .lineSpacing(6)

            HStack(spacing: 30) {
                InteractionButton(
                    icon: isLiked ? "hand.thumbsup.fill" : "hand.thumbsup",
                    count: post.likes.count,
                    isDarkMode: isDarkMode,
                    isActive: isLiked
                ) { toggleInteraction(isLike: true) }

                InteractionButton(
                    icon: isDisliked ? "hand.thumbsdown.fill" : "hand.thumbsdown",
                    count: post.dislikes.count,
                    isDarkMode: isDarkMode,
                    isActive: isDisliked
                ) { toggleInteraction(isLike: false) }

                Spacer()
                
                // Owner-only deletion trigger
                if post.userId == Auth.auth().currentUser?.uid {
                    Button { showDeleteAlert = true } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 12))
                            .foregroundColor(.red.opacity(0.6))
                    }
                    .alert("Sinyali Sil", isPresented: $showDeleteAlert) {
                        Button("Vazgeç", role: .cancel) { }
                        Button("Sil", role: .destructive) { deletePost() }
                    } message: {
                        Text("Bu fısıltıyı kalıcı olarak silmek istediğine emin misin?")
                    }
                }

                Text(formatDate(post.date))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .padding(25)
        .background(isDarkMode ? .black : .white)
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(isDarkMode ? Color.white.opacity(0.1) : Color.black.opacity(0.1)),
            alignment: .bottom
        )
    }

    // MARK: - Interaction & Access Control
    
    /// Handles user reactions using Firestore atomic array operations.
    private func toggleInteraction(isLike: Bool) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let ref = Firestore.firestore().collection("Posts").document(post.id)

        if isLike {
            ref.updateData([
                "likes": FieldValue.arrayUnion([userId]),
                "dislikes": FieldValue.arrayRemove([userId])
            ])
        } else {
            ref.updateData([
                "dislikes": FieldValue.arrayUnion([userId]),
                "likes": FieldValue.arrayRemove([userId])
            ])
        }
    }
    
    /// Permanently removes the document from the cloud database.
    private func deletePost() {
        Firestore.firestore().collection("Posts").document(post.id).delete()
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date()).uppercased()
    }
}

// MARK: - Custom Controls
struct InteractionButton: View {
    let icon: String
    let count: Int
    let isDarkMode: Bool
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 14))
                Text("\(count)").font(.system(size: 12, design: .monospaced))
            }
            .foregroundColor(isDarkMode ? .white.opacity(isActive ? 1 : 0.4) : .black.opacity(isActive ? 1 : 0.4))
        }
    }
}

#Preview {
    FeedView()
}
