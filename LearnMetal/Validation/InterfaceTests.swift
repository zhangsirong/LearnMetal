#if DEBUG
import MetalKit

@MainActor func interfaceTests(_ course: Course) throws {
    let animated = course.lessons[13]
    try check(course.lessons.allSatisfy { $0.preview != nil }, "目录预览不完整")
    for id in [11, 17, 23, 27, 61, 68, 70] {
        let canvas = MetalCanvas(frame: .zero, device: MTLCreateSystemDefaultDevice())
        let lesson = course.lessons[id - 1]
        var failed = false
        canvas.configure(lesson) { _ in failed = true }
        guard !failed, let studio = canvas.studio else { throw LabError("画布初始化") }
        if id == 11 {
            canvas.changeBlend(0.8)
            try check(studio.blend == 0.8, "滑块绑定")
        }
        #if os(iOS)
        if lesson.cameraEnabled || lesson.game {
            let taps = canvas.gestureRecognizers?.compactMap { $0 as? UITapGestureRecognizer }
            try check(taps?.first?.numberOfTapsRequired == (lesson.game ? 1 : 2), "轻触与双击")
            let pans = canvas.gestureRecognizers?.compactMap { $0 as? UIPanGestureRecognizer }
            try check(pans?.first?.allowedScrollTypesMask == .all, "拖动和滚轮")
        }
        #endif
    }
    #if os(iOS)
    let root = CatalogController(course: course)
    let nav = UINavigationController(rootViewController: root)
    nav.loadViewIfNeeded()
    root.loadViewIfNeeded()
    try check(root.tableView.numberOfSections == 16, "目录分组")
    let page = LessonController(course: course, lesson: animated)
    nav.pushViewController(page, animated: false)
    page.loadViewIfNeeded()
    for rect in [
        CGRect(x: 0, y: 0, width: 390, height: 760), CGRect(x: 0, y: 0, width: 900, height: 390),
    ] {
        page.view.frame = rect
        page.view.setNeedsLayout()
        page.view.layoutIfNeeded()
        try check(
            page.canvas.frame.width > 0 && !page.canvas.frame.intersects(page.notes.frame)
                && page.stack.frame.height > 60, "讲解布局")
    }
    try check(page.keyCommands?.count == 4, "翻页与暂停键")
    page.show(1)
    try check(
        (nav.topViewController as? LessonController)?.lesson.id == 15 && nav.viewControllers.count == 2,
        "替换当前页")
    #else
    let catalog = CatalogController(course: course)
    let window = NSWindow(
        contentRect: CGRect(x: 0, y: 0, width: 950, height: 640), styleMask: [.titled],
        backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentViewController = catalog
    catalog.show(animated)
    guard let page = window.contentViewController as? LessonController else { throw LabError("翻课") }
    for rect in [
        CGRect(x: 0, y: 0, width: 480, height: 700), CGRect(x: 0, y: 0, width: 950, height: 640),
    ] {
        page.view.frame = rect
        page.view.needsLayout = true
        page.view.layoutSubtreeIfNeeded()
        try check(
            page.canvas.frame.width > 0 && page.canvas.frame.width == page.canvas.frame.height, "画布布局")
    }
    page.show(1)
    try check((window.contentViewController as? LessonController)?.lesson.id == 15, "替换当前页")
    window.close()
    #endif
    page.canvas.togglePause()
    try check(page.canvas.frozen && page.canvas.isPaused, "暂停")
    page.canvas.togglePause()
    try check(!page.canvas.frozen && !page.canvas.isPaused, "继续")
}
#endif
