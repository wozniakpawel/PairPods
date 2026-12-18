//
//  AudioSharingManager.swift
//  PairPods
//
//  Created by Pawel Wozniak on 24/02/2025.
//

import Combine
import Foundation

enum AudioSharingState: String {
    case inactive, starting, active, reconnecting, stopping
}

@MainActor
final class AudioSharingManager: ObservableObject {
    private static let reconnectTimeoutKey = "PairPods.ReconnectTimeout"
    private let devices: AudioDeviceManager
    /// Parallel tests must not share the persisted reconnect timeout.
    private let userDefaults: UserDefaults
    private var outputTask: Task<Void, Never>?

    @Published private(set) var state: AudioSharingState = .inactive {
        willSet { logInfo("Processing state transition: \(state) -> \(newValue)") }
        didSet { logDebug("Completing state transition to \(state)") }
    }

    @Published private(set) var lastErrorMessage: String?

    var isSharingAudio: Bool {
        state == .active
    }

    var isSharingEnabled: Bool {
        state == .active || state == .reconnecting
    }

    var isTransitioning: Bool {
        state == .starting || state == .stopping
    }

    private var reconnectTimeout: TimeInterval {
        userDefaults.object(forKey: Self.reconnectTimeoutKey) as? TimeInterval ?? 10
    }

    init(audioDeviceManager: AudioDeviceManager, userDefaults: UserDefaults = .standard) {
        logDebug("Initializing AudioSharingManager")
        devices = audioDeviceManager
        self.userDefaults = userDefaults
        devices.configurationDidChange = { [weak self] in
            self?.reconfigure()
        }
    }

    deinit {
        logDebug("AudioSharingManager deinitializing")
        outputTask?.cancel()
    }

    func startSharing() async {
        logInfo("Received request to start audio sharing")
        guard state == .inactive else {
            logDebug("Ignoring redundant start request - already \(state)")
            return
        }
        state = .starting
        outputTask = Task { [weak self] in
            await self?.startOutput()
        }
        await outputTask?.value
    }

    func stopSharing() async {
        logInfo("Received request to stop audio sharing")
        if state == .stopping {
            logDebug("Waiting for audio sharing to stop")
            await outputTask?.value
            return
        }
        guard state != .inactive else {
            logDebug("Ignoring redundant stop request - already inactive")
            return
        }
        logInfo("Stopping audio sharing")

        let previousTask = outputTask
        previousTask?.cancel()
        state = .stopping
        outputTask = Task { [weak self, devices] in
            await previousTask?.value
            await devices.stopOutput()
            self?.outputTask = nil
            self?.state = .inactive
            logInfo("Audio sharing stopped successfully")
        }
        await outputTask?.value
    }

    private func startOutput() async {
        guard !Task.isCancelled else { return }
        logInfo("Starting audio sharing process")
        lastErrorMessage = nil
        do {
            try await devices.setupMultiOutputDevice()
            guard !Task.isCancelled else { return }
            outputTask = nil
            state = .active
            logInfo("Audio sharing started successfully")
            if !devices.isOutputConnected {
                reconfigure()
            }
        } catch {
            guard !Task.isCancelled else { return }
            outputTask = nil
            lastErrorMessage = (error as? ChannelRoutingError)?.message ?? error.localizedDescription
            logError("Failed to start audio sharing", error: .systemError(error))
            state = .inactive
        }
    }

    private func reconfigure() {
        guard state == .active else { return }
        let requiredUIDs = devices.requiredReconnectUIDs
        logInfo("Audio device configuration changed, reconfiguring sharing")
        state = .reconnecting
        outputTask = Task { [weak self, devices] in
            await devices.stopOutput()
            await self?.reconnect(requiredUIDs: requiredUIDs)
        }
    }

    private func reconnect(requiredUIDs: Set<String>) async {
        let clock = ContinuousClock()
        let timeout = reconnectTimeout
        let deadline = clock.now + .seconds(timeout)
        defer {
            if Task.isCancelled {
                logInfo("Reconnect watch cancelled")
            }
        }
        var watching = false
        repeat {
            await devices.refreshCompatibleDevices()
            guard !Task.isCancelled else { return }

            let selected = devices.selectedDevices
            // Excluding a device while waiting lets the other selected devices resume.
            let required = requiredUIDs.filter(devices.isDeviceSelected)
            if selected.count >= 2, required.isSubset(of: selected.map(\.uid)) {
                logInfo(watching ? "Enough selected devices reconnected, restarting audio sharing" : "2+ selected devices still available, restarting sharing immediately")
                state = .starting
                await startOutput()
                return
            }
            guard clock.now < deadline else { break }
            if !watching {
                logInfo("Watching for reconnection of selected devices")
                watching = true
            }
            try? await clock.sleep(until: min(clock.now + .milliseconds(500), deadline))
            guard !Task.isCancelled, clock.now < deadline else { break }
        } while true

        guard !Task.isCancelled else {
            return
        }
        logInfo(timeout > 0 ? "Reconnect timeout expired, giving up" : "Reconnect disabled, staying inactive")
        outputTask = nil
        state = .inactive
    }
}
