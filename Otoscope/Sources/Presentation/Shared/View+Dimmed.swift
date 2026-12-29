import SwiftUI

extension View {
    /// Gives custom button styles the disabled and pressed appearances they do not get from the system.
    func dimmed(isPressed: Bool) -> some View { modifier(DimmedModifier(isPressed: isPressed)) }
}

private struct DimmedModifier: ViewModifier {
    let isPressed: Bool
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content.opacity(!isEnabled ? 0.4 : isPressed ? 0.7 : 1)
    }
}
