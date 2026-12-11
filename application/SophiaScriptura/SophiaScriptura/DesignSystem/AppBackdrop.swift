import SwiftUI
import UIKit

/// The page background behind every tab and sheet.
///
/// Every preset except Old Paper gets the "atmosphere" from the Bravado showcase:
/// a soft light falling from the upper right (an ellipse centred at 75% / 20% that fades out
/// by 63% of its reach) over the preset's paper, plus a fine dot grain (0.65 pt dots on a 5 pt grid).
/// Old Paper stays a plain, flat page.
struct AppBackdrop: View {
    let appearance: ScriptureAppearance
    let palette: ReaderPalette
    private var dark: Bool { palette.isDarkPaper }
    /// The owner's light strength from Settings, shared through the app theme.
    @Environment(\.appTheme) private var environmentTheme
    private var lightLevel: CGFloat { CGFloat(environmentTheme.backgroundLight) }
    /// How far the light spreads from its centre, from Settings (1 = the showcase).
    private var lightReach: CGFloat { CGFloat(environmentTheme.backgroundLightReach) }

    init(appearance: ScriptureAppearance, palette: ReaderPalette) {
        self.appearance = appearance; self.palette = palette
    }

    init(theme: AppTheme) {
        self.init(appearance: theme.appearance, palette: theme.palette)
    }

    var body: some View {
        ZStack {
            Color(palette.paper)
            if appearance.isTextured {
                GeometryReader { proxy in
                    atmosphere(frame: proxy.frame(in: .global))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// The light and grain are laid out in window space, not in this view's own frame, so every
    /// backdrop — nested surfaces, split-view columns, sheets — shows its slice of one continuous page
    /// instead of each drawing its own glow.
    ///
    /// The light is CSS `radial-gradient(ellipse at 75% 20%, glow, transparent 63%)` with the default
    /// farthest-corner sizing: the ellipse reaches the window's bottom-left corner at 100%.
    private func atmosphere(frame: CGRect) -> some View {
        let glow = Color(glowColor)
        let grain = Image(uiImage: GrainTile.image(color: grainColor))
        let window = Self.windowSize ?? CGSize(width: max(frame.maxX, 1), height: max(frame.maxY, 1))
        return Canvas { context, size in
            let local = CGRect(origin: .zero, size: size)
            let spacing = GrainTile.spacing
            // Grain phase follows the window so adjacent surfaces share one dot grid.
            let phase = CGPoint(x: -frame.minX.truncatingRemainder(dividingBy: spacing),
                                y: -frame.minY.truncatingRemainder(dividingBy: spacing))

            guard lightLevel > 0 else {
                context.fill(Path(local), with: .tiledImage(grain, origin: phase))
                return
            }
            var light = context
            let radiusX = max(1, window.width * 0.75 * 2.squareRoot())
            let radiusY = max(1, window.height * 0.8 * 2.squareRoot())
            // Window-space light centre, expressed in this canvas's coordinates.
            light.translateBy(x: window.width * 0.75 - frame.minX, y: window.height * 0.2 - frame.minY)
            light.scaleBy(x: radiusX / radiusY, y: 1)
            let reach = radiusY * 0.63 * lightReach
            let cover = CGRect(x: -window.width * 4, y: -window.height * 4,
                               width: window.width * 8, height: window.height * 8)
            light.fill(Path(cover), with: .radialGradient(
                Gradient(colors: [glow, glow.opacity(0)]),
                center: .zero, startRadius: 0, endRadius: reach
            ))

            context.fill(Path(local), with: .tiledImage(grain, origin: phase))
        }
    }

    @MainActor private static var windowSize: CGSize? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let windows = scenes.flatMap(\.windows)
        return (windows.first(where: \.isKeyWindow) ?? windows.first)?.bounds.size
    }

    /// Dark: the paper lifted toward the accent, as `#1e2828 → #354745` in the showcase.
    /// Light: the paper brightened, with a whisper of accent, so the light still reads as light.
    /// Settings scales the strength: 0 leaves the plain page (grain only), 1 matches the showcase.
    private var glowColor: UIColor {
        dark
            ? palette.paper.blended(with: palette.accent, amount: 0.18 * lightLevel)
            : palette.paper.blended(with: .white, amount: min(1, 0.7 * lightLevel))
                .blended(with: palette.accent, amount: 0.04 * lightLevel)
    }

    /// The showcase grain is `#cfdfd3` at 14.5% alpha under a 30% layer (~4.4% effective).
    private var grainColor: UIColor {
        palette.ink.withAlphaComponent(dark ? 0.045 : 0.06)
    }
}

extension ScriptureAppearance {
    /// Old Paper keeps a flat page; every other preset carries the textured, lit background.
    var isTextured: Bool { self != .oldPaper }
}

/// One cached 5×5 pt tile per grain colour, tiled across the page instead of drawing every dot.
@MainActor
private enum GrainTile {
    static let spacing: CGFloat = 5
    private static var cache: [String: UIImage] = [:]

    static func image(color: UIColor) -> UIImage {
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        let key = String(format: "%.3f-%.3f-%.3f-%.3f", r, g, b, a)
        if let cached = cache[key] { return cached }
        let radius: CGFloat = 0.65
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: spacing, height: spacing))
        let image = renderer.image { context in
            color.setFill()
            let origin = spacing / 2 - radius
            context.cgContext.fillEllipse(in: CGRect(x: origin, y: origin, width: radius * 2, height: radius * 2))
        }
        cache[key] = image
        return image
    }
}
