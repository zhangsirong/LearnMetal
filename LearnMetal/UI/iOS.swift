#if os(iOS)
import UIKit
import MetalKit

@main final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication, configurationForConnecting session: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: nil, sessionRole: session.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene, willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        self.window = window
        do {
            let course = try Course()
            let root = CatalogController(course: course)
            let nav = UINavigationController(rootViewController: root)
            nav.navigationBar.prefersLargeTitles = true
            window.rootViewController = nav
            #if DEBUG
            if CommandLine.arguments.contains("--verify") {
                let controller = UIViewController()
                let canvas = VerificationCanvas(frame: .zero, device: MTLCreateSystemDefaultDevice())
                controller.view.backgroundColor = .black
                controller.view.addSubview(canvas)
                canvas.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    canvas.centerXAnchor.constraint(equalTo: controller.view.centerXAnchor),
                    canvas.centerYAnchor.constraint(equalTo: controller.view.centerYAnchor),
                    canvas.widthAnchor.constraint(equalToConstant: 320),
                    canvas.heightAnchor.constraint(equalTo: canvas.widthAnchor),
                ])
                window.rootViewController = controller
                canvas.start(course)
            } else if let lesson = course.startLesson {
                nav.pushViewController(
                    LessonController(course: course, lesson: lesson), animated: false)
            }
            #endif
        } catch {
            let label = UILabel()
            label.numberOfLines = 0
            label.text = error.localizedDescription
            let controller = UIViewController()
            controller.view = label
            window.rootViewController = controller
        }
        window.makeKeyAndVisible()
    }
}

final class CatalogController: UITableViewController {
    let course: Course

    init(course: Course) {
        self.course = course
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "LearnMetal"
        navigationItem.backButtonDisplayMode = .minimal
        let actions = course.groups.indices.map { index in
            UIAction(title: course.heading(index)) { [weak self] _ in
                self?.tableView.scrollToRow(
                    at: IndexPath(row: 0, section: index), at: .top, animated: true)
            }
        }
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "章节", menu: UIMenu(title: "跳转到章节", children: actions))
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "lesson")
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 78
    }

    override func numberOfSections(in tableView: UITableView) -> Int { course.groups.count }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        course.groups[section][0].group
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        course.groups[section].count
    }

    override func tableView(
        _ tableView: UITableView, cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let lesson = course.groups[indexPath.section][indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "lesson", for: indexPath)
        var content = UIListContentConfiguration.subtitleCell()
        content.text = lesson.label
        content.textProperties.numberOfLines = 0
        content.secondaryText = lesson.topic
        content.secondaryTextProperties.color = .secondaryLabel
        content.secondaryTextProperties.numberOfLines = 0
        content.textToSecondaryTextVerticalPadding = 4
        if let url = lesson.preview { content.image = UIImage(contentsOfFile: url.path) }
        content.imageProperties.maximumSize = CGSize(width: 54, height: 54)
        content.imageProperties.cornerRadius = 9
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        cell.accessibilityIdentifier = "lesson-\(lesson.number)"
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt path: IndexPath) {
        let lesson = course.groups[path.section][path.row]
        navigationController?.pushViewController(
            LessonController(course: course, lesson: lesson), animated: true)
    }
}

final class LessonController: UIViewController {
    let course: Course
    let lesson: Lesson
    let canvas = MetalCanvas(frame: .zero, device: MTLCreateSystemDefaultDevice())
    let notes = UIScrollView()
    let stack = UIStackView()

    init(course: Course, lesson: Lesson) {
        self.course = course
        self.lesson = lesson
        super.init(nibName: nil, bundle: nil)
        title = lesson.label
        navigationItem.largeTitleDisplayMode = .never
    }

    required init?(coder: NSCoder) { nil }

    private func label(_ text: String, style: UIFont.TextStyle, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: style)
        label.textColor = color
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        label.lineBreakStrategy = .pushOut
        label.adjustsFontForContentSizeCategory = true
        return label
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        view.addSubview(canvas)
        canvas.accessibilityIdentifier = "canvas-\(lesson.number)"
        view.addSubview(notes)
        notes.contentInsetAdjustmentBehavior = .never
        notes.addSubview(stack)
        stack.axis = .vertical
        stack.spacing = 8
        stack.addArrangedSubview(label(lesson.topic, style: .headline, color: .label))
        let body = label(lesson.note, style: .body, color: .secondaryLabel)
        stack.addArrangedSubview(body)
        stack.setCustomSpacing(20, after: body)
        if lesson.id == 11 {
            let slider = UISlider()
            slider.value = 0.2
            slider.accessibilityLabel = "笑脸比例"
            slider.addTarget(self, action: #selector(adjust(_:)), for: .valueChanged)
            stack.addArrangedSubview(slider)
            stack.setCustomSpacing(18, after: slider)
        }
        let row = UIStackView()
        row.distribution = .fillEqually
        row.spacing = 12
        for delta in [-1, 1] {
            var config = UIButton.Configuration.tinted()
            config.title = delta < 0 ? "上一课" : "下一课"
            let button = UIButton(
                configuration: config, primaryAction: UIAction { [weak self] _ in self?.show(delta) })
            button.isEnabled = course.neighbor(lesson, delta) != nil
            button.accessibilityIdentifier = delta < 0 ? "previousLesson" : "nextLesson"
            row.addArrangedSubview(button)
        }
        stack.addArrangedSubview(row)
        var config = UIButton.Configuration.plain()
        config.title = lesson.tutorial
        config.image = UIImage(systemName: "book")
        config.imagePadding = 8
        let link = UIButton(
            configuration: config,
            primaryAction: UIAction { [weak self] _ in
                if let url = self?.lesson.url { UIApplication.shared.open(url) }
            })
        link.titleLabel?.numberOfLines = 0
        stack.addArrangedSubview(link)
        canvas.configure(lesson) { [weak self] message in
            guard let self else { return }
            stack.insertArrangedSubview(label(message, style: .body, color: .systemRed), at: 0)
            view.setNeedsLayout()
        }
        updatePlayback()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let layout = ReadingLayout(view.safeAreaLayoutGuide.layoutFrame)
        canvas.frame = layout.canvas
        var frame = layout.notes
        let fit = stack.systemLayoutSizeFitting(
            CGSize(width: frame.width, height: 0), withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel)
        if layout.wide && fit.height + 16 < frame.height {
            frame.origin.y += (frame.height - fit.height - 16) / 2
            frame.size.height = fit.height + 16
        }
        notes.frame = frame
        stack.frame = CGRect(origin: .zero, size: fit)
        notes.contentSize = CGSize(width: frame.width, height: fit.height + 16)
    }

    @objc private func adjust(_ sender: UISlider) { canvas.changeBlend(sender.value) }
    private func updatePlayback() {
        if lesson.animated {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                title: canvas.frozen ? "继续" : "暂停", style: .plain, target: self,
                action: #selector(toggle))
        }
    }

    @objc private func toggle() {
        canvas.togglePause()
        updatePlayback()
    }

    @objc private func previous() { show(-1) }
    @objc private func nextLesson() { show(1) }
    @objc private func back() { navigationController?.popToRootViewController(animated: false) }
    func show(_ offset: Int) {
        guard let item = course.neighbor(lesson, offset), let nav = navigationController,
            nav.topViewController === self, nav.transitionCoordinator == nil
        else { return }
        var pages = nav.viewControllers
        pages[pages.count - 1] = LessonController(course: course, lesson: item)
        nav.setViewControllers(pages, animated: false)
    }

    override var keyCommands: [UIKeyCommand]? {
        var keys = [UIKeyCommand]()
        func add(_ input: String, _ title: String, _ action: Selector) {
            let key = UIKeyCommand(input: input, modifierFlags: [], action: action)
            key.title = title
            key.wantsPriorityOverSystemBehavior = true
            keys.append(key)
        }
        if lesson.id > 1 { add(UIKeyCommand.inputLeftArrow, "上一课", #selector(previous)) }
        if lesson.id < 82 { add(UIKeyCommand.inputRightArrow, "下一课", #selector(nextLesson)) }
        if lesson.animated { add(" ", "暂停或继续", #selector(toggle)) }
        add(UIKeyCommand.inputEscape, "返回目录", #selector(back))
        return keys
    }
}
#endif
