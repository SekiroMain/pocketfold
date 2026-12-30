import Foundation
import CoreGraphics

/// A geometry-only presentation policy for two real emulator framebuffers.
/// No game code, assets, renderer, or input driver is implemented here.
public enum Screen: Equatable, Sendable {
    case top, bottom
    public var pixels: CGSize {
        switch self {
        case .top: return CGSize(width: 400, height: 240)
        case .bottom: return CGSize(width: 320, height: 240)
        }
    }
}

public enum LayoutMode: Equatable, Sendable {
    case stacked
    case sideBySide
    case focus(Screen)
    case single(Screen)
}

public struct ScreenLayout: Equatable, Sendable {
    public let top: CGRect?
    public let bottom: CGRect?

    public func frame(for screen: Screen) -> CGRect? {
        screen == .top ? top : bottom
    }

    /// Convert a touch within the visible bottom framebuffer to native 3DS pixels.
    /// Letterboxed, hidden and top-screen pixels must never trigger bottom-screen input.
    public func touchscreenPixel(at point: CGPoint) -> CGPoint? {
        guard let frame = bottom, frame.width > 0, frame.height > 0,
              point.x >= frame.minX, point.x < frame.maxX,
              point.y >= frame.minY, point.y < frame.maxY else { return nil }
        return CGPoint(
            x: min(319, floor((point.x - frame.minX) * 320 / frame.width)),
            y: min(239, floor((point.y - frame.minY) * 240 / frame.height))
        )
    }
}

public enum MobileLayout {
    private static func fit(_ screen: Screen, in rect: CGRect) -> CGRect? {
        guard rect.width > 0, rect.height > 0 else { return nil }
        let dimensions = screen.pixels
        let ratio = min(rect.width / dimensions.width, rect.height / dimensions.height)
        let size = CGSize(width: dimensions.width * ratio, height: dimensions.height * ratio)
        return CGRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2,
                      width: size.width, height: size.height)
    }

    /// Pass the safe-area bounds after reserving any toolbar or controller region.
    /// Secondary screens remain reachable in focus mode; single mode needs a swap control.
    public static func make(in bounds: CGRect, mode: LayoutMode, gap: CGFloat = 8) -> ScreenLayout {
        guard bounds.width.isFinite, bounds.height.isFinite, bounds.width > 0, bounds.height > 0,
              bounds.minX.isFinite, bounds.minY.isFinite else {
            return ScreenLayout(top: nil, bottom: nil)
        }
        let gap = gap.isFinite ? max(0, gap) : 0
        if case let .single(screen) = mode {
            let frame = fit(screen, in: bounds)
            return ScreenLayout(top: screen == .top ? frame : nil,
                                bottom: screen == .bottom ? frame : nil)
        }

        let horizontal: Bool
        let fraction: CGFloat
        switch mode {
        case .stacked: horizontal = false; fraction = 0.5
        case .sideBySide: horizontal = true; fraction = 0.5
        case .focus(let screen):
            horizontal = bounds.width > bounds.height
            fraction = screen == .top ? 0.70 : 0.30
        case .single: return ScreenLayout(top: nil, bottom: nil)
        }
        let length = horizontal ? bounds.width : bounds.height
        let safeGap = min(gap, length * 0.1)
        let available = length - safeGap
        let first = available * fraction
        let second = available - first
        let upper: CGRect
        let lower: CGRect
        if horizontal {
            upper = CGRect(x: bounds.minX, y: bounds.minY, width: first, height: bounds.height)
            lower = CGRect(x: bounds.minX + first + safeGap, y: bounds.minY,
                           width: second, height: bounds.height)
        } else {
            upper = CGRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: first)
            lower = CGRect(x: bounds.minX, y: bounds.minY + first + safeGap,
                           width: bounds.width, height: second)
        }
        return ScreenLayout(top: fit(.top, in: upper), bottom: fit(.bottom, in: lower))
    }
}
