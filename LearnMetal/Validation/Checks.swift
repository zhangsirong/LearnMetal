#if DEBUG
import MetalKit
import simd

func check(_ value: Bool, _ message: String) throws {
    if !value { throw LabError(message) }
}

extension Capture {
    func pixel(_ x: Int, _ y: Int) -> SIMD3<Int> {
        let i = 4 * (y * side + x)
        return SIMD3(Int(pixels[i + 2]), Int(pixels[i + 1]), Int(pixels[i]))
    }

    // 用 RGB 最大通道差排除取整噪声。第 01 课单独检查纯色。
    func changed(from other: Capture, threshold: Int = 8) -> Int {
        var count = 0
        for i in stride(from: 0, to: pixels.count, by: 4) {
            if abs(Int(pixels[i]) - Int(other.pixels[i])) > threshold
                || abs(Int(pixels[i + 1]) - Int(other.pixels[i + 1])) > threshold
                || abs(Int(pixels[i + 2]) - Int(other.pixels[i + 2])) > threshold
            {
                count += 1
            }
        }
        return count
    }

    func foreground() -> Int {
        var count = 0
        for i in stride(from: 0, to: pixels.count, by: 4) {
            if abs(Int(pixels[i]) - Int(pixels[0])) > 4 || abs(Int(pixels[i + 1]) - Int(pixels[1])) > 4
                || abs(Int(pixels[i + 2]) - Int(pixels[2])) > 4
            {
                count += 1
            }
        }
        return count
    }

    func validate(_ s: Studio, record: inout [String: Any]) throws {
        let id = s.lesson.id
        let count = foreground()
        record["foreground"] = count
        try check(!passes.isEmpty, "没有提交渲染通道")
        if id == 1 {
            try check(count == 0 && pixel(0, 0) == [0, 104, 55], "清屏色")
        } else {
            try check(count > 500, "画面几乎没有内容")
        }
        if s.lesson.animated {
            let next = try Capture(s, time: 1.2)
            let difference = changed(from: next, threshold: 3)
            record["animation"] = difference
            try check(difference > 120, "动画未变化：\(difference)")
        } else {
            let copy = try Capture(s, time: 1.2)
            try check(changed(from: copy, threshold: 0) == 0, "静态画面发生变化")
        }
        switch id {
        case 2...4:
            let area = id == 2 ? 12800 : 25600
            try check(abs(count - area) < 320 && pixel(160, 160).x > 245, "三角形或矩形面积")
        case 5: try check(count > 4000 && pixel(232, 160).y > 240, "实心三角形")
        case 7:
            try check(
                pixel(95, 229).y > 190 && pixel(225, 229).x > 190 && pixel(160, 99).z > 190, "三色顶点")
        case 11:
            s.blend = 0
            let a = try Capture(s, time: 0)
            s.blend = 1
            let b = try Capture(s, time: 0)
            try check(a.changed(from: b) > 15000, "混合比例端点")
        case 17, 23...27:
            s.move(dx: 0.7, dy: 0.5, x: 0)
            let moved = try Capture(s, time: 0.38)
            s.resetCamera()
            let reset = try Capture(s, time: 0.38)
            try check(changed(from: moved) > 500 && changed(from: reset) == 0, "相机移动及复位")
        case 28...30: try check(s.mill.count == 2 && s.mill.allSatisfy { $0.indices != nil }, "模型分组")
        case 31:
            let a = pixel(135, 160)
            let b = pixel(185, 160)
            try check(
                a.z > a.x && b.x > b.z && pixel(185, 229).x > 130 && pixel(185, 99).z > 180, "深度遮挡顺序")
        case 32:
            var border = 0
            for i in stride(from: 0, to: pixels.count, by: 4)
            where pixels[i + 2] > 240 && pixels[i + 1] > 150 && pixels[i] < 90 { border += 1 }
            try check((400...14000).contains(border), "模板轮廓")
        case 34: try check(pixel(125, 81).y > 180 && pixel(180, 239).z > 95, "剔除面朝向")
        case 35: try check(passes.last == "sobel", "Sobel")
        case 37, 79: try check(s.lines.count == (id == 37 ? 3 : 6), "动态缓冲隔离")
        case 41: try check(passes == ["Samples 1", "Samples 4", "compareSamples"], "MSAA")
        case 44, 45, 74:
            try check(
                passes.filter { $0.hasPrefix("Shadow") }.count == (id == 44 ? 1 : id == 45 ? 6 : 2),
                "阴影图数量")
        case 46, 47: try check(passes.first == "brickNormals", "切线空间法线")
        case 49, 81: try check(passes.count == (id == 49 ? 4 : 11), "泛光遍数")
        case 50, 51: try check(passes.first == "G-buffer" && passes.count == 2, "几何通道")
        case 54, 55:
            try check(passes.filter { $0 == "convolveSky" }.count == (id == 54 ? 1 : 7), "环境预积分")
        case 58...70:
            guard let g = s.game else { throw LabError("游戏未创建") }
            try check(!g.sound, "初始静音")
            g.move(0.28)
            try check(g.pilot == 0.28, "拖动飞船")
            if id == 61 {
                let before = try Capture(s, time: 1.2)
                g.tap()
                let after = try Capture(s, time: 1.2)
                try check(g.level == 1 && before.changed(from: after) > 2000, "切换关卡")
                g.tap()
                try check(g.level == 0, "恢复第一关")
            }
            if id >= 65 { try check(!g.trail.isEmpty, "粒子尾迹") }
            if id >= 66 { try check(passes.contains("scanlines"), "离屏后处理") }
            if id >= 68 {
                g.tap()
                try check(
                    g.sound && g.effects.count == 2
                        && g.effects.values.allSatisfy { $0.duration > 0.05 }, "音效解码与开启")
                g.tap()
                try check(!g.sound, "关闭音效")
            }
        case 71, 72:
            var diff = 0
            for y in 0..<side {
                for x in 0..<side / 2 {
                    let a = pixel(x, y)
                    let b = pixel(x + side / 2, y)
                    if abs(a.x - b.x) > 4 || abs(a.y - b.y) > 4 || abs(a.z - b.z) > 4 { diff += 1 }
                }
            }
            record["orderDifference"] = diff
            try check(id == 71 ? diff > 3000 : diff < 80, "透明顺序：\(diff)")
        case 80:
            try check(passes.filter { $0 == "advanceGrid" }.count == 22, "网格步数")
            let rewind = try Capture(s, time: 0.38)
            try check(changed(from: rewind) == 0, "波场重新计算")
        default: break
        }
    }
}

func gameTests() throws {
    let detect = try Harbor(63)
    let game = try Harbor(70)
    for g in [detect, game] {
        g.ball = [0.5, 0.42]
        g.velocity = [0, 0.72]
        let events = g.step()
        try check(g.lit.count == 1, "重叠检测")
        if g.id == 63 {
            try check(g.velocity.y > 0 && events.isEmpty, "检测时发生反射")
        } else {
            try check(
                g.velocity.y < 0 && events.contains(.bounce) && abs(g.ball.y - 0.424) < 0.001, "反射与位置修正"
            )
        }
    }
    game.chip = [0.5, 0.122]
    try check(game.step().contains(.collect) && game.width > 0.18, "拾取")
    game.velocity = .zero
    game.ball = [0.5, 0.3]
    for _ in 0..<602 { game.step() }
    try check(game.width < 0.12, "增益到期")
    game.ball = [0.44, 0.13]
    game.velocity = [0, -0.7]
    try check(game.step().contains(.bounce) && game.velocity.x < 0 && game.velocity.y > 0, "飞船反弹")
    game.load(0)
    for i in 0...1 {
        try check(game.level == i && game.centers.count == 15 + i, "关卡数据")
        for c in game.centers {
            game.ball = c - [0, 0.05]
            game.velocity = [0, 0.72]
            try check(game.step().contains(.bounce), "点亮信标")
        }
    }
    try check(game.won && game.finished, "通关")
    game.tap()
    for _ in 0...2 {
        game.ball = [0.05, -0.05]
        game.velocity = [0, -0.7]
        game.step()
    }
    try check(!game.won && game.finished, "耗尽能量")
    game.tap()
    try check(game.level == 0 && game.lives == 3 && !game.finished, "重开")
}
#endif
