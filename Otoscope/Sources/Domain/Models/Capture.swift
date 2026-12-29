import Foundation

/// A photo or video taken with the app.
struct Capture: Identifiable, Hashable, Sendable {
    enum Kind: String, Sendable {
        case photo = "jpg"
        case video = "mp4"
    }

    let url: URL
    let kind: Kind
    let date: Date

    var id: URL { url }
}
