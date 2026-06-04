import SwiftUI

struct AboutView: View {
    private let creatorURL = URL(string: "https://github.com/veecodekub")!

    var body: some View {
        VStack(spacing: 18) {
            AboutIconView()
                .frame(width: 88, height: 88)

            VStack(spacing: 6) {
                Text("Focus Room")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                Text("Version 0.0.1")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Text("A calm macOS focus room for one task, one timer, and one ambient mood.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            VStack(spacing: 10) {
                LabeledContent("Created by") {
                    Link("veecodekub", destination: creatorURL)
                }

                LabeledContent("Source") {
                    Link("github.com/veecodekub", destination: creatorURL)
                }
            }
            .font(.callout)

            Text("Copyright © 2026 veecodekub")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(28)
    }
}

private struct AboutIconView: View {
    var body: some View {
        if let image = aboutImage {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: "timer.circle.fill")
                .font(.system(size: 58))
                .foregroundStyle(.tint)
        }
    }

    private var aboutImage: NSImage? {
        if let bundledURL = Bundle.main.url(forResource: "AboutIcon", withExtension: "png") {
            return NSImage(contentsOf: bundledURL)
        }

        let localURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Resources/AppIcon.iconset/icon_256x256.png")
        return NSImage(contentsOf: localURL)
    }
}
