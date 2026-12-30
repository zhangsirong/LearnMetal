import MetalKit
import simd

struct Playback {
    var time: Float = 0
    private var last: Double?

    mutating func advance(_ now: Double, paused: Bool) {
        if let last, !paused { time += Float(min(0.1, max(0, now - last))) }
        last = now
    }
}

extension Studio {
    func move(dx: Float, dy: Float, x: Float) {
        if lesson.cameraEnabled {
            cameraOffset += V2(dx, dy)
            cameraOffset = simd_clamp(cameraOffset, [-8, -2.2], [8, 9])
        } else {
            game?.move(x)
        }
    }

    func resetCamera() { cameraOffset = .zero }
}

final class MetalCanvas: MTKView, MTKViewDelegate {
    var studio: Studio?
    var playback = Playback()
    var frozen = false
    var failure: ((String) -> Void)?
    private let inFlight = DispatchSemaphore(value: 3)
    #if os(iOS)
    private var lastPoint = CGPoint.zero
    #endif
    func configure(_ lesson: Lesson, report: @escaping (String) -> Void) {
        failure = report
        guard let device else {
            report("没有可用的 Metal 设备")
            return
        }
        do { studio = try Studio(lesson, device: device) } catch {
            report(error.localizedDescription)
            return
        }
        colorPixelFormat = .bgra8Unorm
        preferredFramesPerSecond = 60
        enableSetNeedsDisplay = !lesson.animated
        isPaused = !lesson.animated
        delegate = self
        #if os(iOS)
        if lesson.cameraEnabled || lesson.game {
            let drag = UIPanGestureRecognizer(target: self, action: #selector(pan(_:)))
            drag.allowedScrollTypesMask = .all
            let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))
            tap.numberOfTapsRequired = lesson.cameraEnabled ? 2 : 1
            addGestureRecognizer(drag)
            addGestureRecognizer(tap)
        }
        #endif
    }

    private func invalidate() {
        #if os(iOS)
        setNeedsDisplay()
        #else
        needsDisplay = true
        #endif
    }

    func togglePause() {
        guard studio?.lesson.animated == true else { return }
        frozen.toggle()
        isPaused = frozen
        enableSetNeedsDisplay = frozen
        playback.advance(CACurrentMediaTime(), paused: true)
        invalidate()
    }

    func changeBlend(_ blend: Float) {
        if studio?.blend != blend {
            studio?.blend = blend
            invalidate()
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) { if isPaused { invalidate() } }

    func draw(in view: MTKView) {
        guard let s = studio, view.drawableSize.width >= 1, view.drawableSize.height >= 1 else {
            return
        }
        let active = s.lesson.animated && !frozen
        playback.advance(CACurrentMediaTime(), paused: !active)
        guard let drawable = view.currentDrawable, let command = s.queue.makeCommandBuffer() else {
            return
        }
        inFlight.wait()
        do {
            try Frame(s: s, command: command, output: drawable.texture, t: playback.time).draw()
            command.addCompletedHandler { [weak self, inFlight] result in
                inFlight.signal()
                if let error = result.error {
                    DispatchQueue.main.async { self?.fail(error) }
                }
            }
            command.present(drawable)
            command.commit()
        } catch {
            inFlight.signal()
            fail(error)
        }
    }

    private func fail(_ error: Error) {
        isPaused = true
        failure?(error.localizedDescription)
    }

    private func move(_ dx: CGFloat, _ dy: CGFloat, _ x: CGFloat) {
        guard !frozen else { return }
        let w = Float(max(bounds.width, 1))
        studio?.move(dx: Float(dx) * 4 / w, dy: Float(dy) * 6 / w, x: Float(x) / w)
        invalidate()
    }

    private func tap() {
        if !frozen {
            studio?.game?.tap()
            studio?.resetCamera()
            invalidate()
        }
    }
    #if os(macOS)
    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 && studio?.lesson.cameraEnabled == true { tap() }
        dragDistance = 0
    }
    private var dragDistance: CGFloat = 0

    override func mouseUp(with event: NSEvent) {
        if studio?.lesson.game == true && dragDistance < 3 { tap() }
    }

    override func mouseDragged(with event: NSEvent) {
        dragDistance += abs(event.deltaX) + abs(event.deltaY)
        move(event.deltaX, event.deltaY, convert(event.locationInWindow, from: nil).x)
    }

    override func scrollWheel(with event: NSEvent) {
        guard studio?.lesson.cameraEnabled == true else {
            super.scrollWheel(with: event)
            return
        }
        let factor: CGFloat = event.hasPreciseScrollingDeltas ? 1 : 12
        move(event.scrollingDeltaX * factor, event.scrollingDeltaY * factor, 0)
    }
    #else
    @objc private func tapped() { tap() }
    @objc private func pan(_ pan: UIPanGestureRecognizer) {
        let offset = pan.translation(in: self)
        if pan.state == .began { lastPoint = .zero }
        move(offset.x - lastPoint.x, offset.y - lastPoint.y, pan.location(in: self).x)
        lastPoint = offset
    }
    #endif
}
