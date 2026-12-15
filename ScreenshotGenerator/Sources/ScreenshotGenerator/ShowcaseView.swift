import SwiftUI

private extension HorizontalAlignment {
    /// Lines the menu's leading edge up with the leading edge of its menu bar icon.
    enum MenuLeading: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[.leading]
        }
    }

    static let menuLeading = HorizontalAlignment(MenuLeading.self)
}

/// The README picture: the menu open under its menu bar icon, on a plain gradient desktop.
/// Everything is drawn here, so no real desktop, wallpaper or third-party menu bar icon
/// ends up in the repository. The menu bar symbols are all SF Symbols.
struct ShowcaseView: View {
    let preset: ScreenshotPreset

    private let width: CGFloat = 480
    private let menuBarHeight: CGFloat = 38
    private let highlightInset: CGFloat = 11
    private let systemSymbols = ["speaker.wave.3.fill", "battery.75percent", "wifi", "magnifyingglass", "switch.2"]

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

            Color.black.opacity(0.12)
                .frame(height: menuBarHeight)

            VStack(alignment: .menuLeading, spacing: 3) {
                menuBarItems
                ScreenshotView(preset: preset)
                    .compositingGroup()
                    .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
                    .alignmentGuide(.menuLeading) { $0[.leading] }
            }
            .frame(width: width, alignment: .trailing)
        }
        .frame(width: width, height: 444)
    }

    /// Spaced as on a real menu bar: the same gap between every glyph, with the open
    /// item's highlight drawn behind its glyph so it does not push the neighbours away.
    /// The measurements come from the 0.3.0 screenshot this picture replaces.
    private var menuBarItems: some View {
        HStack(spacing: 17) {
            Image(systemName: "airpodspro.chargingcase.wireless.fill")
                .font(.system(size: 16))
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.22))
                        .padding(.horizontal, -highlightInset)
                        .frame(height: 24)
                )
                .alignmentGuide(.menuLeading) { $0[.leading] - highlightInset }

            ForEach(systemSymbols, id: \.self) { symbol in
                Image(systemName: symbol)
                    .font(.system(size: 16))
            }

            Text("Mon 9 Jun  9:41")
                .font(.system(size: 13, weight: .medium))
        }
        .foregroundColor(.white)
        .frame(height: menuBarHeight)
        .padding(.trailing, 14)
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
