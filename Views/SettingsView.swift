import SwiftUI

struct SettingsView: View {
    @AppStorage("launchTipVisible") private var launchTipVisible = true

    var body: some View {
        Form {
            Toggle("Show focus preparation hints", isOn: $launchTipVisible)
            LabeledContent("Default session") {
                Text("25 minutes")
            }
            LabeledContent("Sound engine") {
                Text("Local ambient synthesis")
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 420)
    }
}
