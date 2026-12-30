import Metal
import simd

extension Frame {
    // 44、45、74 所有视角必须绘制完全相同的物体和变换。
    private func courtyard(_ p: Pass, _ settings: Uniforms) {
        func box(_ pos: V3, _ radius: V3, _ turn: Float, _ tint: V4) {
            var u = settings
            u.model = translate(pos) * rotate(turn, [0, 1, 0]) * scale(radius * 2)
            u.tint = tint
            s.cube.draw(p.encoder, u)
        }
        box([0, -0.05, 0], [4.6, 0.05, 4.6], 0, [0.71, 0.76, 0.82, 1])
        box([0, 0.85, 0], [0.62, 0.85, 0.62], 0.38, [0.17, 0.65, 0.76, 1])
        box([-1.35, 0.39, 0.95], [0.39, 0.39, 0.39], -0.25, [0.98, 0.51, 0.22, 1])
        box([1.4, 0.53, -1.2], [0.46, 0.53, 0.46], 0.6, [0.99, 0.75, 0.27, 1])
        if id == 74 {
            for i in -2...2 {
                box([1.25 * Float(i), 0.62, -3.3], [0.32, 0.62, 0.32], 0, [0.9, 0.5, 0.33, 1])
            }
        }
    }

    func shadows() throws {
        let light = V3(-2.3 * cos(t), 3, -2.3 * sin(t))
        let point = id == 45
        let eye: V3 = id == 74 ? [0.8, 3.4, 5.6] : [2.4, 3.8, 5.4]
        var u = Uniforms(params: params, eye: V4(eye, 1), extra: V4(light, 1))
        let near = s.texture("near", 512, .depth32Float, cube: point)
        let far = id == 74 ? s.texture("far", 512, .depth32Float) : near
        var transforms = [identity, identity]
        let axes: [V3] = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]]
        for i in 0..<(point ? 6 : id == 74 ? 2 : 1) {
            if point {
                let up: V3 = i == 2 ? [0, 0, 1] : i == 3 ? [0, 0, -1] : [0, -1, 0]
                // 立方体面按 +X、-X、+Y、-Y、+Z、-Z 写入，校正视口的 Y 翻转。
                let proj = scale([1, -1, 1]) * projection(90, near: 0.05, far: 16)
                u.vp = proj * view(light, light + axes[i], up: up)
            } else {
                let r: Float = i == 0 ? 4.7 : 9
                var proj = scale([1 / r, 1 / r, -1 / 23.9])
                proj.columns.3.z = -0.1 / 23.9
                u.vp = proj * view(light * 3)
                transforms[i] = u.vp
            }
            let depth = point || i == 0 ? near : far
            try render("Shadow \(i)", to: [], depth: depth, depthSlice: point ? i : 0) { p in
                try p.use(point ? "radialDepth" : "", depth: .write)
                courtyard(p, u)
            }
        }
        u.vp = camera(eye, [0, 0.55, 0])
        try render("Lit courtyard", depth: target("z", .depth32Float)) { p in
            try p.use(point ? "pointShadow" : "directionalShadow", depth: .write)
            p.textures(point ? [near] : [near, far])
            p.encoder.setFragmentBytes(transforms, length: 128, index: 2)
            courtyard(p, u)
        }
    }
}
