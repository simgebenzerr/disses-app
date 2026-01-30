import SwiftUI
import SwiftData

// MARK: - Root View Layer
/// Orchestrates the primary data flow and navigation hierarchy of the application.
struct ContentView: View {
    
    // MARK: - Persistence Context
    @Environment(\.modelContext) private var modelContext
    
    // MARK: - Data Query
    /// Reactive query providing real-time access to the persistent 'Item' store.
    @Query private var items: [Item]

    var body: some View {
        NavigationSplitView {
            listView
                .toolbar {
                    navigationToolbar
                }
        } detail: {
            placeholderDetail
        }
    }
}

// MARK: - UI Components
extension ContentView {
    
    private var listView: some View {
        List {
            ForEach(items) { item in
                NavigationLink {
                    ItemDetailView(item: item)
                } label: {
                    Text(item.timestamp, format: .dateTime)
                }
            }
            .onDelete(perform: deleteEntities)
        }
    }
    
    private var navigationToolbar: some ToolbarContent {
        Group {
            ToolbarItem(placement: .navigationBarTrailing) {
                EditButton()
            }
            ToolbarItem {
                Button(action: createEntity) {
                    Label("Add Item", systemImage: "plus")
                }
            }
        }
    }
    
    private var placeholderDetail: some View {
        Text("Select an entity from the sidebar")
            .font(.subheadline)
            .foregroundColor(.secondary)
    }
}

// MARK: - Data Operations (CRUD)
extension ContentView {

    /// Generates and inserts a new 'Item' instance into the current model context.
    private func createEntity() {
        withAnimation {
            let newItem = Item(timestamp: Date())
            modelContext.insert(newItem)
        }
    }

    /// Removes targeted entities from the persistent store based on IndexSet offsets.
    private func deleteEntities(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

// MARK: - Internal Subviews
struct ItemDetailView: View {
    let item: Item
    
    var body: some View {
        Text("Recorded at \(item.timestamp, format: .dateTime)")
            .navigationTitle("Entity Detail")
    }
}

// MARK: - Preview System
#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
