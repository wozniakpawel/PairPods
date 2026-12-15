# Changelog

All notable changes to PairPods will be documented in this file.

## [0.8.1] - 2026-12-15

### Changed
- Update the built-in updater (Sparkle 2.11) with its latest security fixes
- Update the menu components for better compatibility with macOS 27
- Housekeeping for the build and release pipeline

## [0.8.0] - 2026-12-12

### Added
- Show "Reconnecting…" and keep the Share Audio switch on while PairPods waits for a disconnected device to return

### Fixed
- Stopping sharing now waits for a start or reconnect in progress, so a quick stop can no longer leave the shared output behind (thanks @miantiao-me)
- Remove volume and device listeners correctly when devices go away
- Keep a stable device order, and a stable clock choice, when two devices share a name or a sample rate
- Leave the output device alone on stop if you already switched to another one
- Show a readable error in the menu when audio sharing cannot start; clear it on retry
- Keep Stop Sharing available when a device disconnects and prevent duplicate requests during transitions
- Fall back to automatic clock selection when saved device preferences are all disconnected, keeping the crown indicator consistent with the actual master

### Changed
- Device checkboxes and the crown are disabled while sharing is starting or stopping
- The crown is only shown among the devices selected for sharing
- Adopt Swift 6 checks, sanitizer coverage, strict linting, and dead-code analysis
- Isolate tests from shared preferences, notifications, and hardware events; verify that reconnect polling starts, expires, and completes reliably
- Avoid duplicate CI runs for feature branches and cancel superseded checks
- Clarify that PairPods opens in the menu bar without a Dock icon or main window

## [0.7.0] - 2026-03-22

### Fixed
- Battery indicator now works for AirPods and other Bluetooth devices — replaced broken IOKit/IORegistry approach with IOBluetooth framework
- Battery query now matches devices by MAC address instead of name, fixing mismatches between CoreAudio and IOBluetooth device names

### Changed
- Reorganized device row layout — name and controls on first line, battery/sample rate/volume on second line for less crowding
- Volume percentage now shows a speaker icon for clarity
- Battery model upgraded to support left/right earbud and case levels (displays minimum of left/right, matching Apple convention)

## [0.6.0] - 2026-03-15

### Added
- Configurable reconnect timeout — choose Off, 5 s, 10 s or 30 s in the menu
- Per-device sample rate badge — see each device's nominal sample rate (e.g. 44.1 kHz) in the device list to understand when rate mismatch may cause artefacts
- Master device selection — tap the crown icon next to any device to set it as the master clock for the aggregate
- Battery level display — shows battery percentage next to each device when available (device-dependent)
- "Open Bluetooth Settings" shortcut now appears when only one device is connected, not just when no devices are connected

### Fixed
- Removed redundant device refresh on every menu open (was firing twice per open)
- Device list no longer reorders after a device reconnects (now sorted alphabetically by name)
- `AudioVolumeManager` is now correctly marked `final`
- Removed unnecessary `async` wrapper from internal volume query
- UID-to-device lookups now use the dedicated CoreAudio property instead of full device enumeration
- `MenuToggleItem` no longer has a confusing duplicate write path via both binding and action
- About window now uses SwiftUI's `openWindow` environment action — no risk of duplicate windows

## [0.5.1] - 2026-03-02

### Fixed
- Fixed audio cutting out after a few seconds on some Bluetooth devices (e.g. AirPods 4) when sharing with a device at a different sample rate
- Stopped forcing sample rate changes on Bluetooth devices — CoreAudio drift compensation handles rate differences more reliably

### Changed
- Master device (clock source) for the aggregate device is now the highest sample rate device, matching pre-v0.4 behavior

## [0.5.0] - 2026-03-01

### Added
- Per-device share toggles — checkboxes next to each device let you choose which devices participate in sharing
- N-device audio sharing — share audio between 2 or more Bluetooth devices simultaneously (no longer limited to exactly two)
- Auto-rebuild when a device is toggled during active sharing
- Automatic reconnection when enough selected devices remain after a disconnect (2+ selected devices restart sharing immediately without waiting for timeout)
- Exclusion preferences persist across app launches

### Changed
- "Share Audio" toggle now disables when fewer than 2 devices are selected (previously checked compatible device count)
- Device selection sorting now prioritizes the majority sample rate group to minimize pitch-shifting across multiple devices
- Alert text updated to reference "selected" devices instead of "paired"

## [0.4.1] - 2026-02-28

### Added
- Automated test suite using Swift Testing framework
- Same-sample-rate device pair preference to avoid pitch-shifting

### Fixed
- Fixed aggregate device cleanup on app termination
- Fixed NotificationCenter observer leak in ContentView
- Fixed volume listeners accumulating without removal
- Fixed duplicate volume change notifications
- Fixed use-after-free in volume change listener callback
- Fixed incorrect comment about default volume fallback
- Replaced fatalError with graceful fallback in SparkleUpdater

### Changed
- Cancel in-flight tasks on cleanup and re-entry for safer state transitions
- Route stop transition through state machine for consistency
- Use mock audio system in SwiftUI previews
- Replaced deprecated APIs (onChange, NSApp.activate)
- Conformed AudioDevice to Identifiable
- Removed unused device state callback
- Volume control now works without active sharing
- Match devices by UID instead of ID when restoring output

## [0.4.0] - 2026-02-28

### Added
- Auto-reconnect when a shared device disconnects — polls for 10 seconds and automatically resumes sharing if both devices come back

### Fixed
- Fixed silent error swallowing — errors are now logged instead of silently discarded
- Fixed quit handler reliability — app termination no longer depends on an arbitrary delay
- Fixed audio pitch shifting between Bluetooth devices

### Changed
- Changed default fallback volume from 75% to 50%
- Improved logging: verbose volume-change logs demoted to debug level for cleaner output
- Extracted magic values into named constants for better maintainability
- Refactored volume change listener into focused, testable sub-methods
- Made audio sharing start/stop operations properly async

## [0.3.0] - 2025-04-24

### Added
- Added support for the Sparkle Installer XPC Service
- Added necessary app entitlements for sandboxed update installation
- Added automated workflow to update Homebrew cask on new releases

### Fixed
- Fixed and tested the update installation process
- Fixed appcast.xml structure for checking available updates

### Changed
- N/A

## [0.2.1] - 2025-04-21

### Added
- N/A

### Fixed
- Fix for the Sparkle updater issue ("error occurred while launching the installer")

### Changed
- Improved UI layout using a standardized toggle component
- Removed brew cask update step from the build & release workflow

## [0.2.0] - 2025-04-21

### Added
- Display the status and volume level for each connected audio device
- Individual volume controls for connected devices
- Real-time volume monitoring that updates when volume changes (e.g. user changes volume via hardware buttons)

### Changed
- Multiple changes to the UI, the menu now has real-time device monitoring built-in
- Switched from menuBarExtraStyle(.menu) to menuBarExtraStyle(.window) under the hood.

### Fixed
- Fixed all compiler warnings
- Code simplifications and optimizations
- UI consistency improvements

### Known Issues
- No functional issues are known
- UI/UX might need more work in the future releases, due to the change to menuBarExtraStyle(.window).

### Notes
- This release adds the most requested feature: individual volume controls for each connected device!
- Please report any issues or suggestions on the [GitHub repository](https://github.com/wozniakpawel/PairPods/issues).
- PairPods is open source and contributions are welcome. Check out the [Contributing Guidelines](https://github.com/wozniakpawel/PairPods/blob/main/CONTRIBUTING.md) for more details.

---

## [0.1.0] - Beta Release - 2025-02-26

### Added
- Initial beta release of PairPods, a macOS menubar app for sharing audio between two Bluetooth devices.
- Basic functionality to share audio between two connected Bluetooth devices.
- Menubar icon with a toggle to start and stop audio sharing.
- Homebrew installation option for easy setup.
- Sparkle integration to check for automatic updates.
- Option to Launch at login.
- Manual installation instructions for downloading and running the app directly.

### Changed
- N/A (Initial release, no changes yet)

### Fixed
- N/A (Initial release, no bug fixes yet)

### Known Issues
- N/A (Initial release, no known issues yet)

### Notes
- This is the first beta release of PairPods, and feedback is highly appreciated. Please report any issues or suggestions on the [GitHub repository](https://github.com/wozniakpawel/PairPods/issues).
- PairPods is open source and contributions are welcome. Check out the [Contributing Guidelines](https://github.com/wozniakpawel/PairPods/blob/main/CONTRIBUTING.md) for more details.

---

For future releases, this changelog will be updated to reflect new features, bug fixes, and improvements.