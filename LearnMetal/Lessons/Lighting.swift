import Metal
import simd

extension Frame {
    // 18–22 单个物体；23–27 在同一组箱子上比较光源覆盖范围。
    func lighting() throws {
        let clear =
            id == 27
            ? MTLClearColorMake(0.75, 0.52, 0.3, 1)
            : id >= 23 ? MTLClearColorMake(0.1, 0.1, 0.1, 1) : MTLClearColorMake(0.2, 0.3, 0.3, 1)
        try render("Lighting", clear: clear, depth: target("z", .depth32Float)) { p in
            let eye: V3 = id >= 23 ? sceneCamera.eye : [0, 0, id == 22 ? 2.6 : 5]
            let vp = id >= 23 ? sceneCamera.vp : camera(eye)
            var light = V3(1.55 * cos(t * 1.6), 0.85, 1.6 * sin(t * 1.6))
            if id == 18 { light = [1, 1, 1.5] }
            if id == 24 { light = [1.8 * sin(t), 1, 1.1 * cos(t)] }
            var color = white
            if id == 18 { color = [1, 0.5, 1, 1] }
            if id == 20 {
                color = [
                    0.55 + 0.45 * sin(t * 2), 0.55 + 0.45 * sin(t * 0.7), 0.55 + 0.45 * cos(t * 1.3), 1,
                ]
            }
            let u = Uniforms(
                vp: vp, model: rotate(id == 18 ? t * 2 : 0.6, [0.5, 1, 0.1]), tint: color,
                params: params, eye: V4(eye, 1), extra: V4(light, 1))
            try p.use("lightScene", depth: .write)
            let albedo = try s.image("container2.png")
            p.textures([
                albedo, try s.image("container2_specular.png"),
                id == 22 ? try s.image("matrix.jpg") : albedo,
            ])
            let lamps: [V4] = [[0, 0, -3, 1], [2.3, -3.3, -4, 1], [-4, 2, -8, 1], [-0.8, 0, 0, 1]]
            let colors: [V4] =
                id == 27
                ? [[1, 0.6, 0, 1], [1, 0, 0, 1], [1, 1, 0, 1], [0.2, 0.2, 1, 1]]
                : Array(repeating: white, count: 4)
            p.encoder.setFragmentBytes(lamps + colors, length: 128, index: 2)
            if id < 23 { s.cube.draw(p.encoder, u) } else { boxes(p, u) }
            try p.use("pigment", depth: .write)
            if id < 23 || id == 24 {
                s.cube.draw(
                    p.encoder, Uniforms(vp: vp, model: translate(light) * size(0.2), tint: color))
            }
            if id >= 26 {
                for i in 0..<4 {
                    let l = lamps[i]
                    s.cube.draw(
                        p.encoder,
                        Uniforms(
                            vp: vp, model: translate([l.x, l.y, l.z]) * size(0.2), tint: colors[i]))
                }
            }
        }
    }
}
