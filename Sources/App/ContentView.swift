import SwiftUI

struct ContentView: View {
    @State private var testVolume = 20.0
    @State private var statusMessage: String?
    @State private var statusIsError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.tint)
                    .frame(width: 48, height: 48)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 3) {
                    Text("FocusVolume")
                        .font(.title2.bold())
                    Text("Set your Mac’s output volume when a Focus turns on.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            GroupBox("Quick volume test") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Test output volume")
                        Spacer()
                        Text("\(Int(testVolume))%")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $testVolume, in: 0...100, step: 1)
                    Button("Apply test volume") {
                        applyTestVolume()
                    }
                    .buttonStyle(.borderedProminent)

                    if let statusMessage {
                        Label(statusMessage, systemImage: statusIsError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(statusIsError ? .red : .green)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 4)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Connect it to a Focus")
                    .font(.headline)

                instructionRow(number: "1", text: "Open System Settings → Focus.")
                instructionRow(number: "2", text: "Choose a Focus mode, then select Add Filter.")
                instructionRow(number: "3", text: "Choose FocusVolume and enter an output volume percentage.")
                instructionRow(number: "4", text: "Repeat for each Focus mode that should control volume.")
            }

            Text("When that Focus turns on, macOS runs the FocusVolume filter and applies the selected percentage. When the filter is removed or the Focus turns off, the optional volume parameter is empty, so this version makes no further change. The last volume remains in effect until another filter or you change it.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Text("Note: Some HDMI, AirPlay, USB, or other output devices do not expose a software-adjustable master volume. The test above reports an error when the selected device cannot be controlled through Core Audio.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(width: 480)
    }

    private func instructionRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 20, height: 20)
                .background(.tint, in: Circle())
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func applyTestVolume() {
        do {
            try OutputVolumeController.setOutputVolume(percent: Int(testVolume.rounded()))
            statusIsError = false
            statusMessage = "Output volume set to \(Int(testVolume))%."
        } catch {
            statusIsError = true
            statusMessage = error.localizedDescription
        }
    }
}
