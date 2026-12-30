#if os(macOS)
import AppKit
import MetalKit

@main final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?
    private var catalog: CatalogController?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let main = NSMenu()
        let item = menu.addItem(withTitle: "LearnMetal", action: nil, keyEquivalent: "")
        item.submenu = main
        main.addItem(
            withTitle: "退出 LearnMetal", action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q")
        let file = menu.addItem(withTitle: "窗口", action: nil, keyEquivalent: "")
        let windowMenu = NSMenu(title: "窗口")
        windowMenu.addItem(
            withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        file.submenu = windowMenu
        NSApp.mainMenu = menu
        let window = CourseWindow(
            contentRect: CGRect(x: 0, y: 0, width: 1000, height: 720),
            styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered,
            defer: false)
        window.title = "LearnMetal"
        window.contentMinSize = CGSize(width: 420, height: 440)
        window.isReleasedWhenClosed = false
        self.window = window
        do {
            let course = try Course()
            let catalog = CatalogController(course: course)
            self.catalog = catalog
            window.contentViewController = catalog
            window.route = { [weak self] key in
                guard let self, let page = self.window?.contentViewController as? LessonController
                else { return false }
                switch key {
                case 123: page.show(-1)
                case 124: page.show(1)
                case 49: page.toggle()
                case 53: page.back()
                default: return false
                }
                return true
            }
            #if DEBUG
            if CommandLine.arguments.contains("--verify") {
                let canvas = VerificationCanvas(
                    frame: CGRect(x: 0, y: 0, width: 320, height: 320),
                    device: MTLCreateSystemDefaultDevice())
                window.contentViewController = nil
                window.contentMinSize = CGSize(width: 320, height: 320)
                window.contentView = canvas
                window.setContentSize(CGSize(width: 320, height: 320))
                canvas.start(course)
            } else if let lesson = course.startLesson {
                catalog.show(lesson)
            }
            #endif
        } catch {
            NSAlert(error: error).runModal()
            NSApp.terminate(nil)
            return
        }
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

private final class CourseWindow: NSWindow {
    var route: ((UInt16) -> Bool)?

    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown,
            event.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty,
            route?(event.keyCode) == true
        {
            return
        }
        super.sendEvent(event)
    }
}

private final class Panel: NSView { override var isFlipped: Bool { true } }

private func textLabel(_ text: String, _ font: NSFont, secondary: Bool = false) -> NSTextField {
    let label = NSTextField(wrappingLabelWithString: text)
    label.font = font
    label.maximumNumberOfLines = 0
    label.lineBreakMode = .byWordWrapping
    label.textColor = secondary ? .secondaryLabelColor : .labelColor
    return label
}

private func measured(_ label: NSTextField, width: CGFloat) -> CGFloat {
    label.preferredMaxLayoutWidth = width
    return ceil(
        label.cell?.cellSize(forBounds: CGRect(x: 0, y: 0, width: width, height: 10000)).height ?? 24)
        + 2
}

private final class Entry: NSTableCellView {
    let preview = NSImageView()
    let heading = textLabel("", .systemFont(ofSize: 16, weight: .medium))
    let topic = textLabel("", .systemFont(ofSize: 13), secondary: true)

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        preview.imageScaling = .scaleProportionallyUpOrDown
        preview.wantsLayer = true
        preview.layer?.cornerRadius = 9
        preview.layer?.masksToBounds = true
        for child in [preview, heading, topic] { addSubview(child) }
    }

    required init?(coder: NSCoder) { nil }

    override func layout() {
        super.layout()
        preview.frame = CGRect(x: 8, y: 10, width: 54, height: 54)
        let w = max(1, bounds.width - 94)
        heading.frame = CGRect(x: 78, y: 38, width: w, height: 24)
        topic.frame = CGRect(x: 78, y: 5, width: w, height: 32)
    }
}

final class CatalogController: NSViewController, NSTableViewDataSource, NSTableViewDelegate {
    let course: Course
    private let heading = textLabel("LearnMetal", .systemFont(ofSize: 28, weight: .bold))
    private let chapters = NSPopUpButton(frame: .zero, pullsDown: true)
    private let scroll = NSScrollView()
    private let table = NSTableView()
    private let rows: [Lesson?]
    private let offsets: [Int]

    init(course: Course) {
        self.course = course
        var list = [Lesson?]()
        var indexes = [Int]()
        for group in course.groups {
            indexes.append(list.count)
            list.append(nil)
            list.append(contentsOf: group)
        }
        rows = list
        offsets = indexes
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func loadView() {
        view = Panel(frame: CGRect(x: 0, y: 0, width: 1000, height: 720))
        for v in [heading, chapters, scroll] { view.addSubview(v) }
        chapters.addItem(withTitle: "章节")
        for i in course.groups.indices { chapters.addItem(withTitle: course.heading(i)) }
        chapters.target = self
        chapters.action = #selector(jump)
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("catalog"))
        table.addTableColumn(column)
        table.headerView = nil
        table.style = .inset
        table.delegate = self
        table.dataSource = self
        table.target = self
        table.action = #selector(openRow)
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        let w = min(840, view.bounds.width - 40)
        let x = (view.bounds.width - w) / 2
        heading.frame = CGRect(x: x + 8, y: 18, width: w - 110, height: 38)
        chapters.frame = CGRect(x: x + w - 94, y: 22, width: 88, height: 30)
        scroll.frame = CGRect(x: x, y: 68, width: w, height: max(1, view.bounds.height - 84))
        table.sizeLastColumnToFit()
    }

    func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

    func tableView(_ tableView: NSTableView, isGroupRow row: Int) -> Bool { rows[row] == nil }

    func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool { rows[row] != nil }

    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
        rows[row] == nil ? 36 : 74
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        guard let item = rows[row] else {
            return textLabel(
                rows[row + 1]!.group, .systemFont(ofSize: 14, weight: .semibold), secondary: true)
        }
        let reuse = NSUserInterfaceItemIdentifier("lesson")
        let cell = table.makeView(withIdentifier: reuse, owner: self) as? Entry ?? Entry(frame: .zero)
        cell.identifier = reuse
        cell.heading.stringValue = item.label
        cell.topic.stringValue = item.topic
        cell.preview.image = item.preview.flatMap { NSImage(contentsOf: $0) }
        return cell
    }

    @objc private func jump() {
        let i = chapters.indexOfSelectedItem - 1
        guard offsets.indices.contains(i) else { return }
        let y = table.rect(ofRow: offsets[i]).minY
        table.scroll(NSPoint(x: 0, y: y))
    }

    @objc private func openRow() {
        guard table.clickedRow >= 0, let lesson = rows[table.clickedRow] else { return }
        show(lesson)
    }

    func show(_ lesson: Lesson) {
        guard let window = view.window else { return }
        window.contentViewController = LessonController(
            catalog: self, lesson: lesson, frame: view.bounds)
    }
}

final class LessonController: NSViewController {
    unowned let catalog: CatalogController
    let lesson: Lesson
    let canvas = MetalCanvas(frame: .zero, device: MTLCreateSystemDefaultDevice())
    private let notes = NSScrollView()
    private let document = Panel()
    private let heading, topic, body, keys: NSTextField
    private let play = NSButton(title: "暂停", target: nil, action: nil)
    private let home = NSButton(title: "‹  目录", target: nil, action: nil)
    private let previous = NSButton(title: "上一课", target: nil, action: nil)
    private let next = NSButton(title: "下一课", target: nil, action: nil)
    private let link = NSButton()
    private let slider = NSSlider(value: 0.2, minValue: 0, maxValue: 1, target: nil, action: nil)
    private let initial: CGRect

    init(catalog: CatalogController, lesson: Lesson, frame: CGRect) {
        self.catalog = catalog
        self.lesson = lesson
        initial = frame
        heading = textLabel(lesson.label, .systemFont(ofSize: 17, weight: .semibold))
        heading.alignment = .center
        topic = textLabel(lesson.topic, .systemFont(ofSize: 18, weight: .semibold))
        body = textLabel(lesson.note, .systemFont(ofSize: 16), secondary: true)
        keys = textLabel(
            lesson.animated ? "← → 翻课　空格 暂停或继续　Esc 返回目录" : "← → 翻课　Esc 返回目录", .systemFont(ofSize: 13),
            secondary: true)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func loadView() {
        view = Panel(frame: initial)
        for v in [home, heading, play, canvas, notes] { view.addSubview(v) }
        for v in [topic, body, slider, previous, next, keys, link] { document.addSubview(v) }
        notes.documentView = document
        notes.drawsBackground = false
        notes.hasVerticalScroller = true
        notes.autohidesScrollers = true
        home.target = self
        home.action = #selector(back)
        play.target = self
        play.action = #selector(toggle)
        play.isHidden = !lesson.animated
        previous.target = self
        previous.action = #selector(prev)
        previous.isEnabled = lesson.id > 1
        next.target = self
        next.action = #selector(forward)
        next.isEnabled = lesson.id < 82
        slider.isHidden = lesson.id != 11
        slider.target = self
        slider.action = #selector(adjust)
        link.title = lesson.tutorial
        link.bezelStyle = .rounded
        link.contentTintColor = .controlAccentColor
        link.toolTip = lesson.url.absoluteString
        link.target = self
        link.action = #selector(openTutorial)
        canvas.configure(lesson) { [weak self] error in
            self?.body.stringValue = error
            self?.body.textColor = .systemRed
            self?.view.needsLayout = true
        }
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        let bounds = view.bounds
        let bar = max(48, measured(heading, width: bounds.width - 190) + 18)
        home.frame = CGRect(x: 12, y: (bar - 30) / 2, width: 76, height: 30)
        play.frame = CGRect(x: bounds.width - 88, y: (bar - 30) / 2, width: 76, height: 30)
        heading.frame = CGRect(
            x: 95, y: (bar - measured(heading, width: bounds.width - 190)) / 2,
            width: bounds.width - 190, height: bar - 8)
        let region = CGRect(x: 0, y: bar, width: bounds.width, height: max(0, bounds.height - bar))
        let layout = ReadingLayout(region)
        canvas.frame = layout.canvas
        var rect = layout.notes
        let width = max(1, rect.width - 16)
        var y: CGFloat = 0
        func add(_ field: NSTextField, _ gap: CGFloat) {
            field.frame = CGRect(x: 0, y: y, width: width, height: measured(field, width: width))
            y += field.frame.height + gap
        }
        add(topic, 10)
        add(body, 20)
        if !slider.isHidden {
            slider.frame = CGRect(x: 0, y: y, width: width, height: 28)
            y += 44
        }
        previous.frame = CGRect(x: 0, y: y, width: width / 2 - 6, height: 32)
        next.frame = CGRect(x: width / 2 + 6, y: y, width: width / 2 - 6, height: 32)
        y += 48
        add(keys, 12)
        link.frame = CGRect(x: 0, y: y, width: width, height: 28)
        y += 44
        if layout.wide && rect.height > y {
            rect.origin.y += (rect.height - y) / 2
            rect.size.height = y
        }
        notes.frame = rect
        document.frame = CGRect(x: 0, y: 0, width: width, height: y)
    }

    @objc func back() { view.window?.contentViewController = catalog }
    @objc func toggle() {
        canvas.togglePause()
        play.title = canvas.frozen ? "继续" : "暂停"
    }

    @objc private func prev() { show(-1) }
    @objc private func forward() { show(1) }
    @objc private func adjust() { canvas.changeBlend(slider.floatValue) }
    @objc private func openTutorial() { NSWorkspace.shared.open(lesson.url) }
    func show(_ delta: Int) {
        guard let neighbor = catalog.course.neighbor(lesson, delta) else { return }
        let page = LessonController(catalog: catalog, lesson: neighbor, frame: view.bounds)
        view.window?.contentViewController = page
    }
}
#endif
