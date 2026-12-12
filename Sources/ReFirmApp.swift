import SwiftUI

struct FirmwareResponse: Decodable {
    let firmwares: [Firmware]
}

struct Firmware: Decodable, Identifiable {
    let version: String
    let buildid: String
    let signed: Bool
    let url: String

    var id: String { buildid }
}

@MainActor
final class FirmwareManager: ObservableObject {
    @Published var firmwares: [Firmware] = []
    @Published var loading = false
    @Published var error: String?

    func refresh() async {
        loading = true
        error = nil

        defer { loading = false }

        guard let url = URL(
            string: "https://api.ipsw.me/v4/device/iPhone14,5?type=ipsw"
        ) else {
            error = "Invalid firmware service address."
            return
        }

        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 20

            let (data, response) = try await URLSession.shared.data(
                for: request
            )

            guard let http = response as? HTTPURLResponse,
                  http.statusCode == 200 else {
                error = "Firmware service returned an error."
                return
            }

            let result = try JSONDecoder().decode(
                FirmwareResponse.self,
                from: data
            )

            firmwares = result.firmwares.sorted {
                $0.version.compare(
                    $1.version,
                    options: .numeric
                ) == .orderedDescending
            }

        } catch {
            self.error = error.localizedDescription
        }
    }

    var target17: [Firmware] {
        firmwares.filter {
            $0.version == "17.0"
        }
    }
}

struct ReFirmApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .preferredColorScheme(.dark)
        }
    }
}

struct DashboardView: View {
    @StateObject private var manager = FirmwareManager()

    private let cyan = Color.cyan

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    header

                    deviceCard

                    targetCard

                    firmwareList

                    warningCard

                }
                .padding()
            }
            .background(Color(red: 0.04, green: 0.07, blue: 0.13))
            .navigationBarHidden(true)
            .task {
                await manager.refresh()
            }
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.largeTitle)
                .foregroundColor(cyan)

            VStack(alignment: .leading) {
                Text("ReFirm")
                    .font(.largeTitle.bold())

                Text("Firmware Research Engine")
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("0.5")
                .padding(8)
                .background(Color.blue.opacity(0.2))
                .clipShape(Capsule())
        }
    }

    private var deviceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DEVICE PROFILE")
                .font(.caption.bold())
                .foregroundColor(cyan)

            Text("iPhone 13")
                .font(.title.bold())

            Text("Identifier: iPhone14,5")
                .foregroundColor(.gray)

            Divider()

            HStack {
                Text("Current firmware")
                Spacer()
                Text("iOS 16.1")
                    .bold()
            }

            HStack {
                Text("Desired firmware")
                Spacer()
                Text("iOS 17.0")
                    .bold()
            }
        }
        .padding()
        .background(Color.white.opacity(0.07))
        .cornerRadius(18)
    }

    private var targetCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("iOS 17.0 AVAILABILITY")
                .font(.headline)

            if manager.loading {
                ProgressView("Checking firmware...")
                    .tint(cyan)
            } else if let error = manager.error {
                Label(error, systemImage: "exclamationmark.triangle")
                    .foregroundColor(.orange)
            } else if let firmware = manager.target17.first {
                HStack {
                    Text("Version 17.0")
                    Spacer()
                    Text(firmware.signed ? "SIGNED" : "UNSIGNED")
                        .foregroundColor(
                            firmware.signed ? .green : .red
                        )
                        .bold()
                }

                Text("Build: \(firmware.buildid)")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(
                    firmware.signed
                    ? "Signing is reported as available. Restore compatibility must still be checked."
                    : "This firmware is not currently reported as signed."
                )
                .font(.caption)
                .foregroundColor(.secondary)

            } else if !manager.loading {
                Text("iOS 17.0 was not found in the returned firmware list.")
                    .foregroundColor(.orange)
            }

            Button {
                Task {
                    await manager.refresh()
                }
            } label: {
                Label("Refresh firmware status",
                      systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white.opacity(0.07))
        .cornerRadius(18)
    }

    private var firmwareList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AVAILABLE FIRMWARE")
                .font(.headline)

            if manager.firmwares.isEmpty {
                Text("No firmware information loaded.")
                    .foregroundColor(.gray)
            }

            ForEach(manager.firmwares.prefix(15)) { firmware in
                HStack {
                    VStack(alignment: .leading) {
                        Text("iOS \(firmware.version)")
                            .bold()

                        Text(firmware.buildid)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Text(firmware.signed ? "Signed" : "Unsigned")
                        .font(.caption.bold())
                        .foregroundColor(
                            firmware.signed ? .green : .red
                        )
                }

                Divider()
            }
        }
        .padding()
        .background(Color.white.opacity(0.07))
        .cornerRadius(18)
    }

    private var warningCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Restore requirements",
                  systemImage: "shield.lefthalf.filled")
                .foregroundColor(.orange)
                .bold()

            Text("""
            Firmware signing status alone does not establish restore eligibility.

            Unsigned restores require valid device-specific signing tickets and compatible restore components.

            ReFirm does not bypass Apple's signing system or flash firmware.
            """)
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(16)
    }
}
