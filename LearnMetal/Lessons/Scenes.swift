import Metal
import simd

// Metal 裁剪空间是 -w ≤ x,y ≤ w 且 0 ≤ z ≤ w。近平面直接取 z 行。
func visible(_ vp: Matrix, _ center: V3, _ radius: Float) -> Bool {
    let (x, y, z, w) = vp.transpose.columns
    for p in [w + x, w - x, w + y, w - y, z, w - z] {
        if dot(p, V4(center, 1)) < -radius * length(V3(p.x, p.y, p.z)) { return false }
    }
    return true
}

private struct Body {
    let orbit: Float, radius: Float, speed: Float, phase: Float, color: V4
    var children: [Body] = []
}

private func sphere() -> Geometry {
    var g = Geometry()
    for j in 0...16 {
        for i in 0...32 {
            let lat = Float(j - 8) * Float.pi / 16
            let lon = Float(i) * Float.pi / 16
            let p = V3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon))
            let band: Float = 0.89 + 0.11 * sin(lat * 14 + cos(lon * 4))
            let n = UInt32(g.vertices.count)
            g.vertices.append(Vertex(p, [band, band, band, 1], .zero, p))
            if i < 32 && j < 16 { g.indices += [n, n + 33, n + 1, n + 1, n + 33, n + 34] }
        }
    }
    return g
}

extension Frame {
    func scenes() throws {
        if id == 79 {
            try submission()
            return
        }
        try render("Scene", depth: target("z", .depth32Float)) { p in
            switch id {
            case 75: try system(p)
            case 76: try cull(p)
            default:
                try p.use("terrain", depth: .write)
                let vp = camera([1.4, 4, 7.2], [0, 0.55, 0])
                let mesh = s.mesh("terrain", heightField(adaptive: id == 78))
                mesh.draw(
                    p.encoder, Uniforms(vp: vp, model: rotate(0.23 * t, [0, 1, 0]), params: params))
            }
        }
    }

    private func system(_ p: Pass) throws {
        let moon = Body(orbit: 0.63, radius: 0.14, speed: 2.4, phase: 0.5, color: [0.82, 0.92, 1, 1])
        let planets = [
            Body(
                orbit: 1.85, radius: 0.37, speed: 0.6, phase: -0.67, color: [0.17, 0.79, 1, 1],
                children: [moon]),
            Body(orbit: 2.24, radius: 0.42, speed: 0.43, phase: 2.4, color: [1, 0.39, 0.19, 1]),
            Body(orbit: 1.21, radius: 0.2, speed: -1.1, phase: 1.94, color: [0.29, 0.89, 0.63, 1]),
        ]
        let sun = Body(
            orbit: 0, radius: 0.7, speed: 0, phase: 0, color: [1, 0.73, 0.21, 1], children: planets)
        let ball = s.mesh("sphere", sphere())
        let vp = camera([0, 6, 4])
        func visit(_ body: Body, _ parent: Matrix) {
            let origin =
                parent * rotate(body.speed * t + body.phase, [0, 1, 0]) * translate([body.orbit, 0, 0])
            let model = origin * rotate(t * 1.6, [0, 1, 0]) * size(body.radius)
            ball.draw(
                p.encoder,
                Uniforms(
                    vp: vp, model: model, tint: body.color,
                    params: [body.orbit == 0 ? 0.86 : 0.26, 0, 0, 0]))
            for child in body.children { visit(child, origin) }
        }
        try p.use("planet", depth: .write)
        visit(sun, identity)
    }

    private func cull(_ p: Pass) throws {
        let x = 1.55 * sin(t)
        let clip = projection(60, near: 1, far: 9, aspect: 0.5) * view([x, 1.15, 5], [x, 1.15, 0])
        let top = scale([1 / 3, 1 / 6, -1 / 25]) * view([0, 12, 0], up: [0, 0, -1])
        let e = p.encoder
        for right in [false, true] {
            let width = Double(side) / 2
            e.setViewport(
                MTLViewport(
                    originX: right ? width : 0, originY: 0, width: width, height: Double(side),
                    znear: 0, zfar: 1))
            if !right {
                try p.use("frustum", vertex: "fullscreen")
                e.bind(Uniforms(params: [x, 0, 0, 0]))
                e.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            }
            try p.use(right ? "solid" : "pigment", depth: .write)
            for i in -3...3 {
                for j in -5...5 {
                    let h: Float = 0.28 + 0.13 * cos(Float(i * 4 + j))
                    let c = V3(0.8 * Float(i), h, 0.94 * Float(j))
                    let r = V3(0.14, h, 0.14)
                    let inside = visible(clip, c, length(r))
                    if right && !inside { continue }
                    let color: V4 =
                        inside
                        ? ((i + j) % 2 == 0 ? [1, 0.63, 0.24, 1] : [0.09, 0.79, 0.88, 1])
                        : [0.2, 0.3, 0.45, 1]
                    let m = translate(c) * rotate(0.2, [0, 1, 0]) * scale(r * 2)
                    s.cube.draw(e, Uniforms(vp: right ? clip : top, model: m, tint: color))
                }
            }
        }
    }

    // 80 每次 dispatch 读取上一个时间片，在另一张纹理写入 (当前高度, 上次高度)。
    func waves() throws {
        let grids = ["A", "B"].map { s.texture($0, 160, .rg16Float, compute: true) }
        let goal = Int(t * 60)
        if !s.ready || goal < s.waveStep {
            try kernel("zeroGrid", [grids[0]])
            s.waveStep = 0
            s.ready = true
        }
        while s.waveStep < goal {
            let i = s.waveStep % 2
            try kernel("advanceGrid", [grids[i], grids[1 - i]], [Float(s.waveStep), 0, 0, 0])
            s.waveStep += 1
        }
        try screen("water", [grids[goal % 2]])
    }
}
