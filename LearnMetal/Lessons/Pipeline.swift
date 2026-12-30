import Metal
import simd

extension Frame {
    func testing() throws {
        if id == 36 {
            try screen("sky", [try environment()])
            return
        }
        let color = id == 35 ? target("picture") : output
        let depth = target("z", id == 32 ? .depth32Float_stencil8 : .depth32Float)
        try render("Visibility", to: [color], depth: depth) { p in
            let e = p.encoder
            func half(_ right: Bool) {
                let x = right ? side / 2 : 0
                e.setScissorRect(
                    MTLScissorRect(x: x, y: 0, width: right ? side - x : side / 2, height: side))
            }
            func box(_ vp: Matrix, _ center: V3, _ extent: V3, _ a: Float, _ tint: V4) {
                let m = translate(center) * rotate(a, [0, 1, 0]) * scale(2 * extent)
                s.cube.draw(e, Uniforms(vp: vp, model: m, tint: tint))
            }
            switch id {
            case 31, 35:
                let vp = camera([0.4, 0.72, 3.9])
                for i in 0..<(id == 31 ? 2 : 1) {
                    if id == 31 { half(i == 1) }
                    try p.use("solid", depth: id == 31 && i == 0 ? .off : .write)
                    box(vp, [0.05, -0.29, 0.33], [0.72, 0.53, 0.48], 0.43, [1, 0.38, 0.22, 1])
                    box(vp, [-0.09, 0.35, -0.37], [0.87, 0.63, 0.32], -0.43, [0.23, 0.69, 1, 1])
                }
            case 32:
                let vp = camera([2, 1.8, 4.5])
                e.setStencilReferenceValue(1)
                try p.use("solid", depth: .stencil)
                box(vp, .zero, V3(repeating: 0.91), -t * 0.6, [0.21, 0.77, 0.82, 1])
                try p.use("pigment", depth: .outline)
                box(vp, .zero, V3(repeating: 0.99), -t * 0.6, [1, 0.73, 0.24, 1])
            case 33:
                let eye = V3(0, 0.42, 4.1)
                let vp = camera(eye)
                e.setCullMode(.back)
                try p.use("solid", depth: .write)
                box(vp, .zero, V3(repeating: 0.46), t, [1, 0.82, 0.35, 1])
                let palette: [V4] = [
                    [1, 0.2, 0.38, 0.52], [0.18, 0.8, 1, 0.52], [0.27, 1, 0.56, 0.52],
                ]
                var panes = [(V3, V4)]()
                for i in 0..<3 {
                    let a = t + Float(i) * 2 * Float.pi / 3
                    panes.append((V3(0.61 * cos(a), 0.46 * sin(a), 0.84 * sin(a)), palette[i]))
                }
                panes.sort { distance($0.0, eye) > distance($1.0, eye) }
                try p.use("pigment", blend: .alpha, depth: .read)
                for (c, tint) in panes { box(vp, c, [0.67, 0.62, 0.012], 0.12, tint) }
            default:  // 34 左外壁、右内壁
                try p.use("solid", depth: .write)
                for right in [false, true] {
                    half(right)
                    e.setCullMode(right ? .front : .back)
                    s.cube.draw(
                        e,
                        Uniforms(
                            vp: camera([2, 1.9, 4.5]), model: size(2), tint: [0.1, 0.68, 0.96, 1],
                            params: [0, 0, 0.85, 0]))
                }
            }
        }
        if id == 35 { try screen("sobel", [color]) }
    }

    // 71–72 交换两侧的提交顺序，保持片元颜色、深度与覆盖区域不变。
    func layers() throws {
        if id == 73 {
            var g = Geometry()
            for i in 0...40 {
                let u = Float(i) / 40
                let x = min(1, max(0, (u - 0.35) / 0.3))
                let weight = x * x * (3 - 2 * x)
                let w: Float = 0.069 + 0.16 * pow(sin(u * 4.05), 2) + 0.2 * pow(u, 8)
                for y in [w, -w] { g.vertices.append(Vertex([u * 1.56, y, weight])) }
            }
            try render("Skin") { p in
                try p.use("pigment", vertex: "skin")
                let root = translate([-0.78, 0, 0]) * rotate(0.39 * sin(t * 2))
                let joint = root * translate([0.78, 0, 0]) * rotate(-0.86 * sin(t * 2 + 0.38))
                var u = Uniforms(vp: root, model: joint * translate([-0.78, 0, 0]))
                let tail = s.mesh("fin", g)
                tail.draw(p.encoder, u, type: .triangleStrip)
                u.params.x = 0.42
                tail.draw(p.encoder, u, type: .line)
            }
            return
        }
        let weighted = id == 72
        let layers = weighted ? [target("accum", .rgba16Float), target("reveal", .r16Float)] : [output]
        try render(
            weighted ? "Weighted" : "Alpha", to: layers,
            clear: weighted ? MTLClearColorMake(0, 0, 0, 0) : navy,
            clearOverrides: [1: MTLClearColorMake(1, 1, 1, 1)]
        ) { p in
            try p.use(
                weighted ? "accumulate" : "over", vertex: "fullscreen",
                blend: weighted ? .weighted : .alpha)
            for i in 0...2 {
                p.encoder.bind(Uniforms(params: [Float(i), 0, 0, 0]))
                p.encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            }
        }
        if weighted { try screen("composite", layers) }
    }
}
