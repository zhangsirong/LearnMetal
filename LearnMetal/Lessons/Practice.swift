import Metal
import simd

extension Frame {
    func practice() throws {
        if s.atlas == nil { s.atlas = try Atlas(s.device) }
        let atlas = s.atlas!
        var text = Batch()
        let gold = V4(1, 0.77, 0.32, 1)
        let cyan = V4(0.39, 0.94, 1, 1)
        if id <= 57 {
            try render("Glyphs", depth: id == 56 ? target("z", .depth32Float) : nil) { p in
                if id == 56 {
                    _ = try s.function("transform")
                    do {
                        _ = try s.function("missingShader")
                        throw LabError("应当检测出缺失函数")
                    } catch let error as LabError where error.message.contains("missingShader") {
                        text.text("MISSING", 0.55, 0.74, 0.081, [1, 0.42, 0.26, 1], atlas)
                    }
                    try p.use("solid", depth: .write)
                    s.cube.draw(
                        p.encoder,
                        Uniforms(
                            vp: camera([2, 1.9, 4], [0, 0.52, 0]),
                            model: rotate(-0.19, [0, 1, 0]) * size(1.18), tint: [0.19, 0.74, 0.96, 1]))
                    text.text("transform", 0.08, 0.87, 0.049, white, atlas)
                    text.text("missingShader", 0.55, 0.87, 0.048, white, atlas)
                    text.text("FOUND", 0.08, 0.74, 0.081, [0.25, 0.93, 0.64, 1], atlas)
                } else {
                    text.text("01 / GLYPH ATLAS", 0.08, 0.84, 0.05, cyan, atlas)
                    text.text("Aa", 0.056, 0.43, 0.43, white, atlas)
                    text.text("Gg", 0.6, 0.43, 0.24, gold, atlas)
                    text.text("Metal + MSL", 0.08, 0.23, 0.102, [0.36, 0.79, 1, 1], atlas)
                    text.text("0123456789  + - * /", 0.08, 0.095, 0.057, [0.76, 0.84, 0.98, 1], atlas)
                }
                try text.flush(p, atlas.font, glyph: true)
            }
            return
        }
        guard let game = s.game else { throw LabError("星港初始化失败") }
        game.advance(to: t)
        let scene = id >= 66 ? target("harbor") : output
        try render("Sprites", to: [scene], clear: MTLClearColorMake(0.018, 0.045, 0.113, 1)) { p in
            try playfield(game).flush(p, atlas.icons)
        }
        if id >= 66 { try screen("scanlines", [scene]) }
        if id == 58 { text.text("STAR HARBOR", 0.25, 0.918, 0.076, gold, atlas) }
        if id >= 68 { text.text(game.sound ? "SFX ON" : "SFX OFF", 0.03, 0.03, 0.035, cyan, atlas) }
        if id >= 69 {
            text.text(
                String(format: "LIT %02d/%d", game.lit.count, game.centers.count), 0.036, 0.936, 0.045,
                cyan, atlas)
            text.text("HP \(game.lives)", 0.84, 0.936, 0.044, gold, atlas)
        }
        if id == 70 { text.text("SECTOR \(game.level+1)", 0.425, 0.936, 0.041, white, atlas) }
        if game.finished || !text.g.vertices.isEmpty {
            try render("HUD", load: true) { p in
                if game.finished {
                    var panel = Batch()
                    panel.icon(5, [0.5, 0.46], [1, 0.23], [0.02, 0.04, 0.11, 0.95])
                    try panel.flush(p, atlas.icons)
                    text.text(game.won ? "ALL LIT" : "NO FUEL", 0.294, 0.48, 0.098, gold, atlas)
                    text.text("TAP TO REPLAY", 0.297, 0.39, 0.052, cyan, atlas)
                }
                try text.flush(p, atlas.font, glyph: true)
            }
        }
    }

    private func playfield(_ game: Harbor) -> Batch {
        var b = Batch()
        for i in 0..<128 {
            let x = (0.618034 * Float(i)).truncatingRemainder(dividingBy: 1)
            let y = 0.137 * Float(i * i) + t * (0.04 + 0.025 * Float(i % 4))
            let w = 0.008 + 0.006 * Float(i % 4)
            b.icon(0, [x, 1 - y.truncatingRemainder(dividingBy: 1)], [w, w], [0.59, 0.79, 1, 0.85])
        }
        if id == 59 {
            b.icon(5, [game.pilot, 0.1], [0.23, 0.031], [0.3, 0.91, 1, 1])
            return b
        }
        if id == 60 {
            b.icon(2, [0.5, 0.77], [0.4, 0.19], [0.27, 0.86, 1, 1])
            b.icon(3, [0.5, 0.48], [0.15, 0.15])
            b.icon(1, [game.pilot, 0.22], [0.52, 0.2])
            return b
        }
        for (i, c) in game.centers.enumerated() {
            let lit = game.lit.contains(i)
            let color: V4 =
                lit ? [1, 0.92, 0.42, 1] : i % 3 == 0 ? [0.71, 0.5, 1, 1] : [0.25, 0.84, 1, 1]
            if lit { b.icon(0, c, [0.21, 0.21], [1, 0.66, 0.22, 0.91]) }
            b.icon(2, c, [0.084, 0.046], color)
        }
        if id == 61 { return b }
        for particle in game.trail {
            let fade = particle.life / 0.33
            b.icon(0, particle.point, V2(repeating: 0.047 * fade), [1, 0.54, 0.18, fade])
        }
        if game.chip.y > 0 { b.icon(4, game.chip, [0.068, 0.068]) }
        if game.boost > 0 {
            b.icon(5, [game.pilot, 0.046], [0.36 * game.boost / 5, 0.008], [0.26, 1, 0.62, 1])
        }
        b.icon(3, game.ball, V2(repeating: 2 * game.radius))
        b.icon(1, [game.pilot, 0.095], [game.width * 2, 0.082])
        return b
    }
}
