import Foundation

struct Post: Identifiable {
    var id: String
    var text: String
    var date: Date
    var userId: String
    var likes: [String]
    var dislikes: [String]
}
