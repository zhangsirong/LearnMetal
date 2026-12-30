import Foundation

struct Course {
    let lessons: [Lesson]
    let groups: [[Lesson]]

    init() throws {
        let all = try Lesson.load()
        lessons = all
        groups = all.reduce(into: [[Lesson]]()) { result, item in
            if result.last?.first?.group != item.group { result.append([]) }
            result[result.count - 1].append(item)
        }
    }

    func heading(_ index: Int) -> String {
        let section = groups[index]
        return "\(section.first!.number)–\(section.last!.number)  \(section[0].group)"
    }

    func neighbor(_ lesson: Lesson, _ delta: Int) -> Lesson? {
        let index = lesson.id - 1 + delta
        return lessons.indices.contains(index) ? lessons[index] : nil
    }
}

extension Lesson {
    var label: String { "\(number)  \(title)" }
    var preview: URL? {
        Bundle.main.url(forResource: number, withExtension: "png", subdirectory: "CourseData/Previews")
    }
}

// UIKit 安全区和 AppKit 内容区统一用左上角坐标。文字区独立滚动，画布始终为正方形。
struct ReadingLayout {
    let canvas, notes: CGRect
    let wide: Bool

    init(_ area: CGRect) {
        let w = area.width
        let h = area.height
        wide = w >= 760 && w > h && h >= 280
        if wide {
            let width = min(420, max(288, w * 0.3))
            let side = min(h - 40, w - width - 76)
            let x = area.midX - (width + 28 + side) / 2
            canvas = CGRect(x: x, y: area.midY - side / 2, width: side, height: side)
            notes = CGRect(x: canvas.maxX + 28, y: area.minY + 20, width: width, height: h - 40)
        } else {
            let side = max(0, min(w, h * 0.74))
            let width = max(0, min(640, w - 40))
            canvas = CGRect(x: area.midX - side / 2, y: area.minY, width: side, height: side)
            notes = CGRect(
                x: area.midX - width / 2, y: canvas.maxY + 16, width: width,
                height: max(0, h - side - 16))
        }
    }
}

#if DEBUG
extension Course {
    // Xcode Scheme 添加 --lesson 17 可直接进入指定课，返回时仍保留目录。
    var startLesson: Lesson? {
        let args = CommandLine.arguments
        guard let index = args.firstIndex(of: "--lesson"),
            args.indices.contains(index + 1),
            let id = Int(args[index + 1])
        else { return nil }
        return lessons.first { $0.id == id }
    }
}
#endif
