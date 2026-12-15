import SwiftUI

/// The README picture: the menu open under its menu bar icon, on a plain gradient desktop.
/// Everything is drawn here, so no real desktop, wallpaper or third-party menu bar icon
/// ends up in the repository. The menu bar symbols are all SF Symbols.
struct ShowcaseView: View {
    let preset: ScreenshotPreset

    private let menuBarHeight: CGFloat = 30
    private let systemSymbols = ["speaker.wave.3.fill", "wifi", "battery.75percent", "switch.2"]

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0.10, green: 0.22, blue: 0.86), location: 0),
                    .init(color: Color(red: 0.38, green: 0.42, blue: 0.94), location: 0.5),
                    .init(color: Color(red: 0.86, green: 0.38, blue: 0.96), location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 8) {
                menuBar
                ScreenshotView(preset: preset)
                    .compositingGroup()
                    .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
            }
        }
        .frame(width: 660, height: 440)
    }

    private var menuBar: some View {
        ZStack {
            // Centred, so it sits above the middle of the menu below it.
            Image(systemName: "airpodspro.chargingcase.wireless.fill")
                .font(.system(size: 15))
                .foregroundColor(.white)
                .padding(.horizontal, 9)
                .frame(height: menuBarHeight - 6)
                .background(Color.white.opacity(0.22))
                .cornerRadius(6)

            HStack(spacing: 18) {
                Spacer()
                ForEach(systemSymbols, id: \.self) { symbol in
                    Image(systemName: symbol)
                        .font(.system(size: 15))
                        .foregroundColor(.white)
                }
            }
            .padding(.trailing, 18)
        }
        .frame(height: menuBarHeight)
        .frame(maxWidth: .infinity)
        .background(Color.black.opacity(0.12))
    }
}

/// README showcase: two devices sharing, as in the original picture.
let showcasePreset = ScreenshotPreset(
    devices: [
        MockDevice(name: "Your AirPods Pro", sampleRate: 48000, batteryLevel: 80, volume: 0.66, isSelected: true, isMaster: true),
        MockDevice(name: "Friend's AirPods", sampleRate: 48000, batteryLevel: 60, volume: 0.6, isSelected: true, isMaster: false),
    ],
    isSharingAudio: true
)
