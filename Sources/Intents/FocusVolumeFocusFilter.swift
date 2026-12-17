import AppIntents

/// A per-Focus setting exposed in System Settings > Focus > Add Filter.
/// The optional parameter is nil when the Focus filter is inactive, so
/// disabling a Focus does not unexpectedly force the volume to a default.
struct FocusVolumeFocusFilter: SetFocusFilterIntent {
    static var title: LocalizedStringResource = "Set output volume"
    static var description: LocalizedStringResource? = "Set the Mac's output volume when this Focus is enabled."
    static var openAppWhenRun = false

    @Parameter(
        title: "Output volume (%)",
        description: "Enter a value from 0 to 100. Leave unset to make no change."
    )
    var outputVolumePercent: Int?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "FocusVolume", subtitle: "Adjust the Mac's output volume")
    }

    func perform() async throws -> some IntentResult {
        guard let outputVolumePercent else {
            // macOS supplies the optional parameter's default value when the
            // Focus filter is deactivated. Do not change the system volume.
            return .result()
        }

        try OutputVolumeController.setOutputVolume(percent: outputVolumePercent)
        return .result()
    }
}
