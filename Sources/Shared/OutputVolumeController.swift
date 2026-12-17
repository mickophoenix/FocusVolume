import AudioToolbox
import CoreAudio
import Foundation

enum OutputVolumeError: LocalizedError {
    case defaultOutputDeviceUnavailable(OSStatus)
    case volumeControlUnavailable(OSStatus)

    var errorDescription: String? {
        switch self {
        case .defaultOutputDeviceUnavailable(let status):
            return "Could not find the default audio output device (Core Audio error \(status))."
        case .volumeControlUnavailable(let status):
            return "The selected audio output does not expose a writable master-volume control (Core Audio error \(status)). Try the Mac's built-in speakers or another output device."
        }
    }
}

enum OutputVolumeController {
    /// Sets the current default output device's master volume to 0...100 percent.
    /// Tries the device's scalar volume property first, then its virtual main
    /// volume property for devices that expose that control instead.
    static func setOutputVolume(percent: Int) throws {
        let deviceID = try defaultOutputDeviceID()
        let normalizedVolume = Float32(min(max(percent, 0), 100)) / 100.0

        var lastStatus: OSStatus = kAudioHardwareUnknownPropertyError
        let selectors: [AudioObjectPropertySelector] = [
            kAudioDevicePropertyVolumeScalar,
            kAudioHardwareServiceDeviceProperty_VirtualMainVolume
        ]

        for selector in selectors {
            var address = AudioObjectPropertyAddress(
                mSelector: selector,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: kAudioObjectPropertyElementMain
            )

            guard AudioObjectHasProperty(deviceID, &address) else {
                continue
            }

            var value = normalizedVolume
            let status = AudioObjectSetPropertyData(
                deviceID,
                &address,
                0,
                nil,
                UInt32(MemoryLayout<Float32>.size),
                &value
            )

            if status == noErr {
                return
            }
            lastStatus = status
        }

        throw OutputVolumeError.volumeControlUnavailable(lastStatus)
    }

    static func currentOutputVolumePercent() throws -> Int {
        let deviceID = try defaultOutputDeviceID()
        let selectors: [AudioObjectPropertySelector] = [
            kAudioDevicePropertyVolumeScalar,
            kAudioHardwareServiceDeviceProperty_VirtualMainVolume
        ]

        for selector in selectors {
            var address = AudioObjectPropertyAddress(
                mSelector: selector,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: kAudioObjectPropertyElementMain
            )

            guard AudioObjectHasProperty(deviceID, &address) else {
                continue
            }

            var value: Float32 = 0
            var dataSize = UInt32(MemoryLayout<Float32>.size)
            let status = AudioObjectGetPropertyData(
                deviceID,
                &address,
                0,
                nil,
                &dataSize,
                &value
            )

            if status == noErr {
                return Int((min(max(value, 0), 1) * 100).rounded())
            }
        }

        throw OutputVolumeError.volumeControlUnavailable(kAudioHardwareUnknownPropertyError)
    }

    private static func defaultOutputDeviceID() throws -> AudioDeviceID {
        var deviceID = AudioDeviceID(kAudioObjectUnknown)
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var dataSize = UInt32(MemoryLayout<AudioDeviceID>.size)

        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &dataSize,
            &deviceID
        )

        guard status == noErr, deviceID != AudioDeviceID(kAudioObjectUnknown) else {
            throw OutputVolumeError.defaultOutputDeviceUnavailable(status)
        }

        return deviceID
    }
}
