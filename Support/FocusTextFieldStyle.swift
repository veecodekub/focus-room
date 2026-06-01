import SwiftUI

extension View {
    func focusRoomTextFieldStyle() -> some View {
        self
            .textFieldStyle(.plain)
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            }
    }
}
