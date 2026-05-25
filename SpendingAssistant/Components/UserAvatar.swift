import SwiftUI

struct UserAvatar: View {
    @Environment(\.themePalette) private var p
    let name: String
    var size: CGFloat = 36

    var body: some View {
        let initial = name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "?"
        Text(initial)
            .font(.system(size: size * 0.38, weight: .bold))
            .foregroundStyle(p.primary)
            .frame(width: size, height: size)
            .background(p.primary.opacity(0.15))
            .clipShape(Circle())
            .overlay(Circle().stroke(p.primary.opacity(0.25), lineWidth: 1))
    }
}
