import AppIntents

/// A per-Focus setting exposed in System Settings > Focus > Add Filter.
@available(macOS 13.0, *)
struct FocusVolumeFocusFilter: SetFocusFilterIntent {
    static var title: LocalizedStringResource = "Set output volume"
    static var description = IntentDescription(
        "Set the Mac's output volume when this Focus is enabled."
    )
    static var openAppWhenRun = false

    @Parameter(
        title: "Output volume (%)",
        description: "Choose the output volume from 0 to 100 percent."
    )
    var outputVolumePercent: Int?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "FocusVolume",
            subtitle: outputVolumePercent.map { "Output volume: \($0)%" } ?? "Use the current volume"
        )
    }

    func perform() async throws -> some IntentResult {
        guard let outputVolumePercent else {
            // When a Focus turns off, macOS provides the unset/default parameter.
            // Leave the last user-selected volume unchanged.
            return .result()
        }

        try OutputVolumeController.setOutputVolume(percent: outputVolumePercent)
        return .result()
    }
}
