import XCTest
import CoreGraphics
@testable import MobileLayout

final class MobileLayoutTests: XCTestCase {
    func testPortraitAndLandscapeKeepAspectAndDoNotOverlap() throws {
        for bounds in [CGRect(x: 0, y: 54, width: 402, height: 700),
                       CGRect(x: 44, y: 0, width: 720, height: 380)] {
            let modes: [LayoutMode] = [.stacked, .sideBySide, .focus(.top), .focus(.bottom)]
            for mode in modes {
                let layout = MobileLayout.make(in: bounds, mode: mode)
                let top = try XCTUnwrap(layout.top)
                let bottom = try XCTUnwrap(layout.bottom)
                XCTAssertEqual(top.width / top.height, 400.0 / 240.0, accuracy: 0.0001)
                XCTAssertEqual(bottom.width / bottom.height, 320.0 / 240.0, accuracy: 0.0001)
                XCTAssertFalse(top.intersects(bottom))
                for frame in [top, bottom] {
                    XCTAssertGreaterThanOrEqual(frame.minX, bounds.minX - 0.0001)
                    XCTAssertGreaterThanOrEqual(frame.minY, bounds.minY - 0.0001)
                    XCTAssertLessThanOrEqual(frame.maxX, bounds.maxX + 0.0001)
                    XCTAssertLessThanOrEqual(frame.maxY, bounds.maxY + 0.0001)
                }
            }
        }
    }

    func testTouchMapAndSwap() throws {
        let bounds = CGRect(x: 20, y: 40, width: 360, height: 700)
        let top = MobileLayout.make(in: bounds, mode: .single(.top))
        XCTAssertNil(top.bottom)
        XCTAssertNil(top.touchscreenPixel(at: CGPoint(x: 150, y: 200)))
        let bottom = MobileLayout.make(in: bounds, mode: .single(.bottom))
        XCTAssertNil(bottom.top)
        let frame = try XCTUnwrap(bottom.bottom)
        XCTAssertEqual(bottom.touchscreenPixel(at: frame.origin), CGPoint(x: 0, y: 0))
        XCTAssertEqual(bottom.touchscreenPixel(at: CGPoint(x: frame.midX, y: frame.midY)), CGPoint(x: 160, y: 120))
        XCTAssertNil(bottom.touchscreenPixel(at: CGPoint(x: frame.maxX, y: frame.midY)))
    }

    func testFocusPreservesBothScreensAndInvalidBoundsDoNotRender() {
        let layout = MobileLayout.make(in: CGRect(x: 0, y: 0, width: 400, height: 700), mode: .focus(.top))
        XCTAssertNotNil(layout.top)
        XCTAssertNotNil(layout.bottom)
        let empty = MobileLayout.make(in: .zero, mode: .stacked)
        XCTAssertNil(empty.top)
        XCTAssertNil(empty.bottom)
    }
}
