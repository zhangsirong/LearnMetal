// 使用系统 ImageIO 读取像素。参考图在应用目录中只供目录预览，测试对比在 Mac 端完成。
import CoreGraphics
import Foundation
import ImageIO

struct VerificationFailure: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

func require(_ condition: Bool, _ message: String) throws {
    if !condition { throw VerificationFailure(message: message) }
}

let side = 320
let names = (1...82).map { String(format: "%02d.png", $0) }

func rgb(_ url: URL) throws -> [UInt8] {
    guard
        let source = CGImageSourceCreateWithURL(url as CFURL, nil),
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
        image.width == side, image.height == side,
        let context = CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { throw VerificationFailure(message: "无法解码 320 × 320：\(url.path)") }
    context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
    let sourceBytes = context.data!.assumingMemoryBound(to: UInt8.self)
    return Array(UnsafeBufferPointer(start: sourceBytes, count: side * side * 4))
}

struct Report: Decodable {
    struct Row: Decodable {
        let id: Int
        let passed: Bool
        let passes: [String]
    }
    let checks: [String]
    let errors: [String]
    let results: [Row]
    let platform: String
    let gpu: String
    let os: String
}

func verify(_ folder: URL, _ platform: String, _ baseline: URL) throws {
    let file = folder.appendingPathComponent("report.json")
    let report = try JSONDecoder().decode(Report.self, from: Data(contentsOf: file))
    try require(report.platform == platform, "平台不匹配：\(report.platform)")
    try require(report.errors.isEmpty, report.errors.joined(separator: "\n"))
    try require(report.checks.count == 7, "缺少辅助检查")
    try require(report.results.map(\.id) == Array(1...82), "课号错误")
    try require(report.results.allSatisfy { $0.passed && !$0.passes.isEmpty }, "有课程未通过")
    for dir in [folder, baseline] {
        let images = try FileManager.default.contentsOfDirectory(atPath: dir.path)
            .filter { $0.hasSuffix(".png") }.sorted()
        try require(images == names, "缺少或多出图片：\(dir.path)")
    }

    var changes = [String: Int]()
    var failures = [String]()
    for name in names {
        let a = try rgb(folder.appendingPathComponent(name))
        let b = try rgb(baseline.appendingPathComponent(name))
        var changed = 0
        for i in stride(from: 0, to: a.count, by: 4) {
            if abs(Int(a[i]) - Int(b[i])) > 20 || abs(Int(a[i + 1]) - Int(b[i + 1])) > 20
                || abs(Int(a[i + 2]) - Int(b[i + 2])) > 20
            {
                changed += 1
            }
        }
        changes[name] = changed
        if Double(changed) >= Double(side * side) * 0.015 {
            failures.append("\(name) 差异像素 \(changed)")
        }
    }
    let data = try JSONEncoder().encode(changes)
    try data.write(to: folder.appendingPathComponent("difference.json"))
    try require(failures.isEmpty, failures.joined(separator: "\n"))
    print("\(platform) · \(report.os) · \(report.gpu)")
    print("82/82 课，\(report.checks.count) 组辅助检查通过。最大差异 \(changes.values.max()!) / 102400 像素。")
}

do {
    let args = CommandLine.arguments
    try require(args.count == 4, "用法：Compare <输出目录> <平台> <基准目录>")
    try verify(URL(fileURLWithPath: args[1]), args[2], URL(fileURLWithPath: args[3]))
} catch {
    fputs("\(error.localizedDescription)\n", stderr)
    exit(1)
}
