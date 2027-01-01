import AppKit
import AVFoundation
import SwiftUI
import KanbananaCore
import KanbananaServices

/// One persistent real app view, driven through its own controls. Never captures the desktop.
@main struct RenderDemo {
    @MainActor static func main() async throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.accessory)
        let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("kanbanana-film-" + UUID().uuidString)
        let preferences = UserDefaults(suiteName: root.lastPathComponent)!
        defer {
            preferences.removePersistentDomain(forName: root.lastPathComponent)
            try? FileManager.default.removeItem(at: root)
        }
        preferences.set(BoardLayout.focus.rawValue, forKey: "boardLayout")
        preferences.set(BoardTheme.night.rawValue, forKey: BoardTheme.preferenceKey)
        var state = DemoData.state(mode: "focus", priority: false)
        let routes = state.cards.first { $0.title == "Compare walking routes" }!
        // Start with an empty checklist so the viewer sees the first addition.
        state.dispositions[routes.id]?.reminders = nil
        let store = await BoardStore.loaded(root: root, start: false, initialState: state,
            credentials: DemoCredentials(), summarize: { _, _, _ in throw DemoCredentials.Disabled() })
        DemoData.showHealth(in: store)
        let style = BoardAppearance(background: .butter, cards: .cream, theme: .night)
        let host = NSHostingView(rootView: BoardView(store: store, layoutPreferences: preferences)
            .environment(\.boardAppearance, style).environment(\.colorScheme, .dark))
        let window = DemoWindow(contentRect: NSRect(x: 0, y: 0, width: 390, height: 680),
            styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        window.setFrameOrigin(NSPoint(x: -20000, y: -20000))
        window.orderFrontRegardless()
        window.makeKey()
        defer { window.orderOut(nil) }
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(300))
        func scrollView(_ view: NSView) -> NSScrollView? {
            if let scroll = view as? NSScrollView, scroll.hasVerticalScroller { return scroll }
            for child in view.subviews { if let scroll = scrollView(child) { return scroll } }
            return nil
        }
        func mouse(_ type: NSEvent.EventType, _ point: CGPoint, in target: NSWindow) {
            let location = CGPoint(x: point.x, y: target.contentView!.bounds.height - point.y)
            let event = NSEvent.mouseEvent(with: type, location: location, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: target.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
            target.sendEvent(event)
        }
        func click(_ point: CGPoint, in target: NSWindow) {
            mouse(.leftMouseDown, point, in: target)
            mouse(.leftMouseUp, point, in: target)
        }
        // Fixed anchors keep the notes readable while the pointer moves. Coordinates
        // are in the original 390-point Focus viewport, even during the zoom out.
        let captions: [(Double, Double, String, CGFloat, CGFloat)] = [
            (0, 4, "Claude Code and Codex\nin one small window.", 55, 237),
            (4, 8, "See what’s running\nand what needs you.", 92, 90),
            (8, 12, "Scroll through the\nlatest replies.", 117, 364),
            (12, 15, "Click a card to open\nthe conversation.", 80, 193),
            (15, 18, "Star a card to keep\nit at the top.", 102, 189),
            (18, 21.5, "Finished with it?\nMark it Dealt with.", 112, 248),
            (21.5, 24.5, "Something to do later?\nClick the + on the card.", 94, 43),
            (24.5, 29.5, "Leave yourself a\nquick reminder.", 100, 391),
            (29.5, 33, "It’s right on the card.\nThe status stays put.", 48, 259),
            (33, 37, "You can mark this\nround Dealt with…", 116, 282),
            (37, 41, "…and still find it\nin To do.", 73, 39),
            (41, 44.5, "All your reminders,\nwhatever the status.", 105, 230),
            (44.5, 47.5, "Tick it off to clear\nit from To do.", 57, 226),
            (47.5, 50.5, "Expand to see\nall your projects.", 130, 123),
            (50.5, 54, "Each project has its\nown row and goal.", 129, 108)
        ]
        let manifest = captions.map { ["start": $0.0, "end": $0.1, "caption": $0.2] as [String: Any] }
        try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
            .write(to: output.appendingPathComponent("captions.json"))
        let videoURL = output.appendingPathComponent("walkthrough-silent.mp4")
        try? FileManager.default.removeItem(at: videoURL)
        let writer = try AVAssetWriter(outputURL: videoURL, fileType: .mp4)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 1080, AVVideoHeightKey: 1920,
            AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 4_000_000,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel]])
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: 1080, kCVPixelBufferHeightKey as String: 1920,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true])
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? FilmError.encode }
        writer.startSession(atSourceTime: .zero)
        let notes = store.cards.first { $0.title == "Polish release notes" }!
        let focusScroll = scrollView(host)!
        let fps = 30
        let start = ContinuousClock.now
        var cachedView: CGImage?
        let reminder = "Check Sunday trains"
        let clickTimes = [16.0, 19.5, 24.5, 29.0, 35.6, 39.0, 46.0, 49.0]
        let keyframes: [(Double, CGFloat, CGFloat)] = [
            (0, 32, 221), (1.7, 32, 221), (2.6, 31, 372), (3.5, 31, 372),
            (4.5, 116, 46), (5.5, 116, 46), (6.1, 192, 46), (6.6, 192, 46),
            (7.2, 268, 46), (7.7, 268, 46), (8.6, 335, 338), (11.5, 335, 338),
            (12.5, 146, 146), (14.9, 146, 146), (15.8, 343, 269), (16.2, 343, 269),
            (16.8, 343, 118), (18.3, 343, 118), (19.2, 342, 221), (20.7, 342, 221),
            (22.7, 317, 118), (24.7, 317, 118),
            (25.4, 93, 321), (27.4, 230, 321), (28.6, 291, 342), (29.3, 291, 342),
            (30.4, 158, 213), (32.8, 158, 213), (34.5, 342, 252), (36.4, 342, 252),
            (38.3, 44, 46), (40, 44, 46), (41.5, 170, 193), (43.7, 170, 193),
            (45.4, 34, 192), (46.7, 34, 192), (48.5, 366, 77), (49, 366, 77),
            (50.2, 368, 30), (51.4, 95, 73), (54, 95, 73)
        ]
        func smooth(_ x: Double) -> Double { let x = min(1, max(0, x)); return x * x * (3 - 2 * x) }
        func type(_ text: String, startingAt time: Double, frame: Int) throws {
            let index = frame - Int(time * Double(fps))
            guard index >= 0, index % 3 == 0, index / 3 < text.count else { return }
            guard let field = window.attachedSheet?.firstResponder as? NSTextView else { throw FilmError.editor }
            let letter = text[text.index(text.startIndex, offsetBy: index / 3)]
            field.insertText(String(letter), replacementRange: NSRange(location: NSNotFound, length: 0))
        }
        func capture(_ view: NSView) throws -> CGImage {
            view.layoutSubtreeIfNeeded()
            guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { throw FilmError.render }
            view.cacheDisplay(in: view.bounds, to: rep)
            guard let image = rep.cgImage else { throw FilmError.render }
            return image
        }
        // Native sheets live in a second window. Composite only the attached
        // content, scaled to fit the phone frame. Map clicks back to sheet points.
        func sheetRect(_ view: NSView) -> CGRect {
            let w = min(370, view.bounds.width)
            return CGRect(x: (390 - w) / 2, y: 256,
                          width: w, height: view.bounds.height * w / view.bounds.width)
        }
        var focusEnd: CGImage?
        var sheetImage: CGImage?
        var sheetArea = CGRect.zero
        for frame in 0..<Int(captions.last!.1 * Double(fps)) {
            let t = Double(frame) / Double(fps)
            func at(_ seconds: Double) -> Bool { frame == Int((seconds * Double(fps)).rounded()) }
            let segment = zip(keyframes, keyframes.dropFirst()).first { t >= $0.0.0 && t <= $0.1.0 }!
            let p = smooth((t - segment.0.0) / (segment.1.0 - segment.0.0))
            let cursor = CGPoint(x: segment.0.1 + (segment.1.1 - segment.0.1) * p,
                                 y: segment.0.2 + (segment.1.2 - segment.0.2) * p)
            if at(29) {
                guard let sheet = window.attachedSheet, let view = sheet.contentView else { throw FilmError.editor }
                let area = sheetRect(view)
                let scale = view.bounds.width / area.width
                click(CGPoint(x: (cursor.x - area.minX) * scale, y: (cursor.y - area.minY) * scale), in: sheet)
            } else if clickTimes.contains(where: at) { click(cursor, in: window) }
            try type(reminder, startingAt: 25.4, frame: frame)
            if at(49) {
                // Projects has a 760 pt minimum. Resize once, then reveal the
                // wider board from its right edge, as the native window does.
                focusEnd = cachedView
                window.setContentSize(CGSize(width: 840, height: 840 * 680.0 / 390))
            } else if t >= 8 && t <= 12 {
                let down = smooth((t - 8) / 1.6)
                let up = smooth((t - 10.4) / 1.6)
                let travel = min(290, max(0, (focusScroll.documentView?.bounds.height ?? 0) - focusScroll.contentView.bounds.height))
                focusScroll.contentView.scroll(to: CGPoint(x: 0, y: travel * (down - up)))
                focusScroll.reflectScrolledClipView(focusScroll.contentView)
            }
            // Advance the real run loop so SwiftUI input, scrolling and animations settle naturally.
            let deadline = start.advanced(by: .seconds(Double(frame + 1) / Double(fps)))
            if ContinuousClock.now < deadline { try await Task.sleep(until: deadline, clock: .continuous) }
            else { try await Task.sleep(for: .milliseconds(1)) }
            host.layoutSubtreeIfNeeded()
            if at(17) && store.focusCards(in: .ready).first?.id != notes.id { throw FilmError.priority }
            if at(21) && (store.column(notes) != .dealtWith || store.count(.ready) != 5) { throw FilmError.dealt }
            if at(25.2) && store.reminderEditor?.cardID != routes.id { throw FilmError.editor }
            if at(30) && (store.disposition(routes).reminders?.first?.text != reminder ||
                          store.column(routes) != .ready || store.count(.ready) != 5 ||
                          store.count(.todo) != 3) { throw FilmError.add }
            if at(40) && (store.column(routes) != .dealtWith || store.count(.ready) != 4 ||
                          store.focusCards(in: .todo).first?.id != routes.id) { throw FilmError.todo }
            if at(47) && (store.disposition(routes).hasReminders || store.count(.todo) != 2 ||
                          store.column(routes) != .dealtWith) { throw FilmError.tick }
            if at(51) && preferences.string(forKey: "boardLayout") != BoardLayout.projects.rawValue { throw FilmError.projects }
            while !input.isReadyForMoreMediaData { try await Task.sleep(for: .milliseconds(2)) }
            var buffer: CVPixelBuffer?
            guard CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &buffer) == kCVReturnSuccess,
                  let buffer else { throw FilmError.encode }
            CVPixelBufferLockBaseAddress(buffer, [])
            let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: 1080, height: 1920,
                bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer), space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!
            context.setFillColor(CGColor(gray: 0, alpha: 1)); context.fill(CGRect(x: 0, y: 0, width: 1080, height: 1920))
            // Reuse pixels during still holds; always refresh scrolling, real UI transitions and resizing.
            // The native view remains alive throughout; this avoids repeatedly rasterizing a tall board.
            let moving = (8...12).contains(t) || (49...49.35).contains(t) ||
                clickTimes.contains { t >= $0 && t <= $0 + 0.5 }
            if cachedView == nil || moving || frame % fps == 0 { cachedView = try capture(host) }
            let scale: CGFloat = 1080.0 / 390
            let zoom = smooth((t - 49) / 1.2)
            let boardScale = 1080 / (390 + (host.bounds.width - 390) * zoom)
            let appHeight = host.bounds.height * boardScale
            let appWidth = host.bounds.width * boardScale
            context.interpolationQuality = .high
            context.draw(cachedView!, in: CGRect(x: 1080 - appWidth, y: 1920 - appHeight, width: appWidth, height: appHeight))
            if let focusEnd, t < 49.24 {
                context.saveGState()
                context.setAlpha(1 - smooth((t - 49) / 0.24))
                context.draw(focusEnd, in: CGRect(x: 0, y: 1920 - 680 * scale, width: 1080, height: 680 * scale))
                context.restoreGState()
            }
            let span = (24.5, 29.0)
            if t >= span.0 && t < span.1 + 0.2 {
                if t < span.1, let view = window.attachedSheet?.contentView {
                    sheetArea = sheetRect(view)
                    sheetImage = try capture(view)
                }
                if let sheetImage, t > span.0 {
                    let fade = min(smooth((t - span.0) / 0.25), smooth((span.1 + 0.2 - t) / 0.2))
                    let box = CGRect(x: sheetArea.minX * scale, y: 1920 - sheetArea.maxY * scale,
                                     width: sheetArea.width * scale, height: sheetArea.height * scale)
                    context.saveGState()
                    context.setAlpha(fade)
                    context.setFillColor(CGColor(gray: 0, alpha: 0.60))
                    context.fill(CGRect(x: 0, y: 0, width: 1080, height: 1920))
                    let outline = CGPath(roundedRect: box, cornerWidth: 34, cornerHeight: 34, transform: nil)
                    context.addPath(outline)
                    context.setStrokeColor(CGColor(gray: 0.48, alpha: 1))
                    context.setLineWidth(4); context.strokePath()
                    context.addPath(outline); context.clip()
                    context.setFillColor(CGColor(gray: 0.16, alpha: 1)); context.fill(box)
                    context.draw(sheetImage, in: box)
                    context.restoreGState()
                }
            } else { sheetImage = nil }
            // Visible pointer and restrained click ring at the actual input positions.
            context.saveGState()
            context.translateBy(x: cursor.x * scale, y: 1920 - cursor.y * scale)
            let cursorScale = 2.2 - zoom * 0.6
            context.scaleBy(x: cursorScale, y: -cursorScale)
            context.move(to: .zero); context.addLine(to: CGPoint(x: 0, y: 18))
            context.addLine(to: CGPoint(x: 5, y: 14)); context.addLine(to: CGPoint(x: 9, y: 23))
            context.addLine(to: CGPoint(x: 13, y: 21)); context.addLine(to: CGPoint(x: 9, y: 13))
            context.addLine(to: CGPoint(x: 16, y: 13)); context.closePath()
            context.setFillColor(CGColor(gray: 1, alpha: 1)); context.setStrokeColor(CGColor(gray: 0, alpha: 1))
            context.setLineWidth(1); context.drawPath(using: .fillStroke)
            context.restoreGState()
            for clickTime in clickTimes where t >= clickTime && t < clickTime + 0.45 {
                let age = (t - clickTime) / 0.45
                let r = 16 + age * 25
                context.setStrokeColor(CGColor(red: 1, green: 0.88, blue: 0.24, alpha: 1 - age))
                context.setLineWidth(3)
                context.strokeEllipse(in: CGRect(x: cursor.x * scale - r, y: 1920 - cursor.y * scale - r, width: r * 2, height: r * 2))
            }
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            let cue = captions.first { t >= $0.0 && t < $0.1 }!
            // Notes sit beside the pointer rather than in a separate subtitle strip.
            // Keep a gap around the pointed control; clamp the bubble inside phone-safe margins.
            let textStyle = NSMutableParagraphStyle(); textStyle.alignment = .left; textStyle.lineSpacing = 7
            let attributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 40, weight: .medium),
                .foregroundColor: NSColor.white, .paragraphStyle: textStyle]
            let boxWidth: CGFloat = 570
            let textHeight = (cue.2 as NSString).boundingRect(with: NSSize(width: boxWidth - 48, height: 300),
                options: .usesLineFragmentOrigin, attributes: attributes).height
            let boxHeight = ceil(textHeight) + 44
            let boxX = cue.3 * 1080 / 390
            let boxTop = cue.4 * 1080 / 390
            guard boxX + boxWidth < 1070, boxTop + boxHeight < 1850, boxHeight < 180 else { throw FilmError.caption }
            let box = NSRect(x: boxX, y: 1920 - boxTop - boxHeight, width: boxWidth, height: boxHeight)
            let opacity = min(smooth((t - cue.0) / 0.18), smooth((cue.1 - 0.12 - t) / 0.25))
            context.saveGState(); context.setAlpha(opacity)
            let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.6)
            shadow.shadowBlurRadius = 18; shadow.shadowOffset = NSSize(width: 0, height: -5); shadow.set()
            let bubble = NSBezierPath(roundedRect: box, xRadius: 18, yRadius: 18)
            NSColor(calibratedWhite: 0.12, alpha: 0.97).setFill(); bubble.fill()
            NSShadow().set()
            NSColor(calibratedRed: 0.95, green: 0.81, blue: 0.30, alpha: 0.85).setStroke()
            bubble.lineWidth = 2; bubble.stroke()
            (cue.2 as NSString).draw(in: box.insetBy(dx: 24, dy: 22), withAttributes: attributes)
            context.restoreGState()
            let footer = NSMutableParagraphStyle(); footer.alignment = .center
            ("Fictional sessions · desktop workflow" as NSString).draw(in: NSRect(x: 30, y: 5, width: 1020, height: 28), withAttributes: [
                .font: NSFont.systemFont(ofSize: 20), .foregroundColor: NSColor(white: 0.55, alpha: 1), .paragraphStyle: footer])
            NSGraphicsContext.restoreGraphicsState()
            if frame % fps == 0 {
                let image = NSBitmapImageRep(cgImage: context.makeImage()!)
                try image.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent("check-\(Int(t)).png"))
                print("Captured \(Int(t))s")
            }
            CVPixelBufferUnlockBaseAddress(buffer, [])
            guard adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(frame), timescale: Int32(fps))) else {
                throw writer.error ?? FilmError.encode
            }
        }
        input.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? FilmError.encode }
        await store.stop()
        print("Verified priority, Dealt with, reminder creation, To do membership and completion, and Projects.")
    }
    enum FilmError: Error { case encode, render, priority, dealt, todo, editor, add, tick, projects, caption }
}
private final class DemoWindow: NSWindow { override var canBecomeKey: Bool { true } }
