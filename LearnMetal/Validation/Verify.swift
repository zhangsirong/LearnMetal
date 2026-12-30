#if DEBUG
import MetalKit
import Foundation

// 本模式仅用于 Debug。每课第一张图直接读取 MTKView 的 drawable，行为对照帧另用离屏纹理。
final class VerificationCanvas: MTKView, MTKViewDelegate {
    private var course: Course!
    private var folder: URL!
    private var results = [[String: Any]]()
    private var errors = [String]()
    private var extras = [String]()
    private var rectangle: Capture?
    private var finished = false
    private var platform: String {
        #if os(macOS)
        return "macOS"
        #elseif targetEnvironment(simulator)
        return "iOS Simulator"
        #else
        return "iOS"
        #endif
    }

    func start(_ course: Course) {
        self.course = course
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--verify"), args.indices.contains(i + 1), device != nil
        else { exit(2) }
        #if os(macOS)
        folder = URL(fileURLWithPath: args[i + 1], isDirectory: true)
        #else
        guard let run = UUID(uuidString: args[i + 1]) else { exit(2) }
        folder = URL.documentsDirectory.appendingPathComponent(run.uuidString)
        #endif
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            print(error)
            exit(2)
        }
        autoResizeDrawable = false
        drawableSize = CGSize(width: 320, height: 320)
        framebufferOnly = false
        colorPixelFormat = .bgra8Unorm
        preferredFramesPerSecond = 30
        delegate = self
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard !finished, let device, let drawable = currentDrawable else { return }
        let lesson = course.lessons[results.count]
        var row: [String: Any] = ["id": lesson.id, "passed": false]
        do {
            let studio = try Studio(lesson, device: device)
            let frame = try Capture(studio, time: 0.38, drawable: drawable)
            try frame.save(folder.appendingPathComponent(lesson.number + ".png"))
            row["passes"] = frame.passes
            if lesson.id == 3 { rectangle = frame }
            if lesson.id == 4 { try check(rectangle?.pixels == frame.pixels, "索引绘制结果不同") }
            try frame.validate(studio, record: &row)
            row["passed"] = true
        } catch {
            let error = "\(lesson.number) \(error.localizedDescription)"
            errors.append(error)
            print("FAIL", error)
        }
        results.append(row)
        print("FRAME \(lesson.number) \(row["passed"]!)")
        if results.count == course.lessons.count {
            finished = true
            isPaused = true
            finish(device)
        }
    }

    private func test(_ name: String, _ run: () throws -> Void) {
        do {
            try run()
            extras.append(name)
        } catch { errors.append("\(name) \(error.localizedDescription)") }
    }

    private func finish(_ device: MTLDevice) {
        test("目录与边界") {
            try check(
                course.groups.count == 16 && course.neighbor(course.lessons[0], -1) == nil
                    && course.neighbor(course.lessons[81], 1) == nil, "翻课越界")
            try check(Set(course.lessons.map(\.url)).count == 68, "原文数量")
        }
        test("宽窄布局") {
            for (width, height) in [(390, 720), (852, 330), (1024, 720), (500, 700)] {
                let r = ReadingLayout(CGRect(x: 0, y: 0, width: width, height: height))
                try check(
                    r.canvas.width == r.canvas.height && !r.canvas.intersects(r.notes)
                        && r.wide == (width > height), "画布与讲解区")
            }
        }
        test("暂停与继续") {
            var clock = Playback()
            clock.advance(0, paused: false)
            clock.advance(0.025, paused: false)
            clock.advance(15, paused: true)
            clock.advance(15.025, paused: false)
            try check(abs(clock.time - 0.05) < 0.001, "时间跳变")
        }
        test("视锥六个面") {
            for axis in 0...2 {
                for sign: Float in [-1, 1] {
                    var p = V3(0, 0, 0.5)
                    p[axis] = (axis == 2 && sign < 0) ? -0.125 : sign * 1.125
                    try check(visible(identity, p, 0.125) && !visible(identity, p, 0.12), "裁剪边界")
                }
            }
        }
        test("重建尺寸与资源释放") {
            weak var weakStudio: Studio?
            try autoreleasepool {
                let s = try Studio(course.lessons[48], device: device)
                weakStudio = s
                for side in [256, 384] {
                    let frame = try Capture(s, time: 0.38, side: side)
                    try check(frame.pixels.count == side * side * 4 && frame.foreground() > 1000, "缩放")
                }
            }
            try check(weakStudio == nil, "渲染器未释放")
        }
        test("游戏碰撞、增益、胜负与重开") { try gameTests() }
        test("原生界面") { try interfaceTests(course) }
        let report: [String: Any] = [
            "platform": platform, "os": ProcessInfo.processInfo.operatingSystemVersionString,
            "gpu": device.name, "size": 320, "time": 0.38, "results": results, "checks": extras,
            "errors": errors,
        ]
        do {
            let data = try JSONSerialization.data(
                withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
            try data.write(to: folder.appendingPathComponent("report.json"), options: .atomic)
        } catch {
            print(error)
            exit(2)
        }
        print("LearnMetal \(platform) \(results.count) frames, \(extras.count) checks, \(errors)")
        fflush(stdout)
        let code: Int32 = errors.isEmpty ? 0 : 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { exit(code) }
    }
}
#endif
