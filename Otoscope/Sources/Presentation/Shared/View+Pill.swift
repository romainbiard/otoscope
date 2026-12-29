import SwiftUI

extension View {
    /// Translucent capsule used by everything laid over the picture.
    func pill() -> some View {
        padding(8).background(.ultraThinMaterial, in: Capsule())
    }
}
