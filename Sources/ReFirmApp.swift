import SwiftUI

@main
struct ReFirmApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 55))
                .foregroundColor(.green)

            Text("ReFirm")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Application successfully launched.")
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
