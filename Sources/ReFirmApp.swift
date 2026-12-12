import SwiftUI

@main
struct ReFirmApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .preferredColorScheme(.dark)
        }
    }
}

struct DashboardView: View {
    @State private var target = "17.0"
    @State private var blobs = "Unknown"
    @State private var showAnalysis = false

    private let versions = [
        "16.1", "16.5.1", "16.6.1",
        "17.0", "17.0.1", "17.3.1",
        "18.0", "18.1"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header

                    deviceCard

                    compatibilityCard

                    firmwareCard

                    if showAnalysis {
                        analysisCard
                    }

                    safetyCard
                }
                .padding()
            }
            .background(Color(red: 0.04, green: 0.07, blue: 0.13))
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.largeTitle)
                .foregroundStyle(.cyan)

            VStack(alignment: .leading) {
                Text("ReFirm")
                    .font(.title.bold())
                Text("iOS Firmware Manager")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("0.4")
                .font(.caption.bold())
                .padding(8)
                .background(.blue.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(.vertical)
    }

    private var deviceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DEVICE PROFILE")
                .font(.caption.bold())
                .foregroundStyle(.cyan)

            Text("iPhone 13")
                .font(.largeTitle.bold())

            Text("A15 Bionic · iPhone14,5")
                .foregroundStyle(.secondary)

            Divider()

            HStack {
                versionLabel("CURRENT", "16.1")
                Spacer()
                versionLabel("TARGET", target)
            }
        }
        .padding()
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func versionLabel(_ label: String, _ version: String) -> some View {
        VStack(alignment: .leading) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(version)
                .font(.title.bold())
        }
    }

    private var compatibilityCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("COMPATIBILITY")
                .font(.headline)

            statusRow("Dopamine", "Installed on current firmware")
            statusRow("TrollStore", "Installed on current firmware")
            statusRow("Sileo", "Installed on current firmware")
        }
        .padding()
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func statusRow(_ name: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(name).bold()
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var firmwareCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("FIRMWARE INVESTIGATION")
                .font(.headline)

            Text("Target iOS version")

            Picker("Target", selection: $target) {
                ForEach(versions, id: \.self) { version in
                    Text("iOS \(version)").tag(version)
                }
            }
            .pickerStyle(.menu)

            Text("Saved SHSH blobs")

            Picker("Blobs", selection: $blobs) {
                Text("Unknown").tag("Unknown")
                Text("Yes").tag("Yes")
                Text("No").tag("No")
            }
            .pickerStyle(.segmented)

            Button {
                showAnalysis = true
            } label: {
                Label("Analyse upgrade path", systemImage: "magnifyingglass")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var analysisCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ANALYSIS")
                .font(.headline)

            Text("Target: iOS \(target)")
                .font(.title3.bold())

            Label("Current jailbreak remains untouched",
                  systemImage: "checkmark.shield.fill")
                .foregroundStyle(.green)

            Text("SHSH blobs: \(blobs)")

            Text("Apple signing status: Not checked")
            Text("Restore eligibility: Not established")

            Text("This application currently performs research only. It does not install firmware or bypass Apple's signing requirements.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var safetyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Restore safety", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.orange)
                .bold()

            Text("Do not erase, update or restore your iPhone until a supported restore path has been independently verified.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}
