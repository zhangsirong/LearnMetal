import Metal
import simd

extension Frame {
    // 48、49、81 共用高亮场景。保持浮点精度直到最后的曝光和显示编码。
    func bloom() throws {
        let scene = target("neon", .rgba16Float)
        try screen("neon", to: scene)
        var glow = scene
        if id == 49 {
            let horizontal = target("horizontal", .rgba16Float)
            glow = target("vertical", .rgba16Float)
            try screen("filterBright", [scene], to: horizontal, data: [1, 0, 1, 0])
            try screen("filterBright", [horizontal], to: glow, data: [0, 1, 0, 0])
        } else if id == 81 {
            var levels = [MTLTexture]()
            for i in 1...5 {
                let next = s.texture("down \(i)", max(1, side >> i), .rgba16Float)
                try screen("filterBright", [glow], to: next, data: [1, 1, i == 1 ? 1 : 0, 0])
                levels.append(next)
                glow = next
            }
            for (i, finer) in levels.dropLast().reversed().enumerated() {
                let next = s.texture("up \(i)", finer.width, .rgba16Float)
                try screen("upsample", [glow, finer], to: next)
                glow = next
            }
        }
        try screen("toneMap", [scene, glow], data: [id == 48 ? 0 : id == 49 ? 1 : 2, 0, 0, 0])
    }

    // 50、51 位置与法线统一存入观察空间，避免混用不同坐标系。
    func deferred() throws {
        let buffers = ["albedo", "normal", "position"].map { target($0, .rgba16Float) }
        var v = view([3, 4, 6], [0, 0.45, 0])
        let proj = projection(45, far: 40)
        let vp = proj * v
        try render(
            "G-buffer", to: buffers, clear: MTLClearColorMake(0, 0, 0, 0),
            depth: target("z", .depth32Float)
        ) { p in
            try p.use("geometryPass", depth: .write)
            p.encoder.setFragmentBytes(&v, length: 64, index: 2)
            s.cube.draw(
                p.encoder,
                Uniforms(
                    vp: vp, model: translate([0, -0.05, 0]) * scale([9, 0.1, 9]),
                    tint: [0.66, 0.73, 0.8, 1]))
            for i in -2...2 {
                for j in -2...2 {
                    let x = Float(i)
                    let z = Float(j)
                    let h: Float = 0.16 + 0.58 * pow(cos(1.63 * x + 2 * z), 2)
                    let tint: V4 = (i + j) % 2 == 0 ? [0.22, 0.66, 0.71, 1] : [0.94, 0.48, 0.19, 1]
                    let m =
                        translate([x * 1.12, h, z * 1.12]) * rotate(0.22 * z, [0, 1, 0])
                        * scale([0.78, 2 * h, 0.78])
                    s.cube.draw(p.encoder, Uniforms(vp: vp, model: m, tint: tint))
                }
            }
        }
        try screen(id == 50 ? "deferredLight" : "occlusion", buffers, matrix: id == 50 ? v : proj)
    }
}
