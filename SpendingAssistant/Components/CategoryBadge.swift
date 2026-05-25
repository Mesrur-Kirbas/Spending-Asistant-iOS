import SwiftUI

struct CategoryBadge: View {
    let category: String?

    var body: some View {
        Text(CategoryStyle.normalize(category).rawValue)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(CategoryStyle.badgeForeground(category))
            .background(CategoryStyle.badgeBackground(category))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(CategoryStyle.badgeForeground(category).opacity(0.25), lineWidth: 1))
    }
}
