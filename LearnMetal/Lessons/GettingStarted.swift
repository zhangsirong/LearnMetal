import Metal
import simd

extension Frame {
    // 01–07 从清屏到光栅化。03 和 04 故意保持相同的顶点顺序。
    func basics() throws {
        let clear =
            id <= 6 ? MTLClearColorMake(0, 104 / 255, 55 / 255, 1) : MTLClearColorMake(0.2, 0.3, 0.3, 1)
        try render("Basics", clear: clear, depth: id >= 14 ? target("z", .depth32Float) : nil) { p in
            let e = p.encoder
            if id == 1 { return }
            if id >= 8 {
                try textured(p)
                return
            }
            try p.use("pigment")
            let orange = V4(1, 0.5, 0.2, 1)
            let triangle = Geometry(vertices: [
                Vertex([-0.5, -0.5, 0]), Vertex([0.5, -0.5, 0]), Vertex([0, 0.5, 0]),
            ])
            switch id {
            case 2: s.mesh("triangle", triangle).draw(e, Uniforms(tint: orange))
            case 3:
                let g = Geometry.quad
                let six = g.indices.map { g.vertices[Int($0)] }
                s.mesh("six", Geometry(vertices: six)).draw(e, Uniforms(tint: orange))
            case 4: s.quad.draw(e, Uniforms(tint: orange))
            case 5:
                var outline = triangle
                outline.indices = [0, 1, 2, 0]
                s.mesh("line", outline).draw(
                    e, Uniforms(model: translate([-0.46, 0, 0]) * scale([0.9, 1, 1]), tint: orange),
                    type: .lineStrip)
                s.mesh("triangle", triangle).draw(
                    e,
                    Uniforms(model: translate([0.46, 0, 0]) * scale([0.9, 1, 1]), tint: [1, 1, 0, 1]))
            case 6: s.mesh("sine", triangle).draw(e, Uniforms(tint: [0.8, 0.5 + 0.5 * sin(t), 0, 1]))
            default:
                var g = triangle
                g.vertices[0].color = [0, 1, 0, 1]
                g.vertices[1].color = [1, 0, 0, 1]
                g.vertices[2].color = [0, 0, 1, 1]
                s.mesh("gradient", g).draw(e)
            }
        }
    }

    // 08–17 纹理坐标跟随顶点。相机只改变 vp，模型矩阵单独更新。
    func textured(_ p: Pass) throws {
        try p.use("textured", depth: id >= 14 ? .write : .off)
        let box = try s.image("container.jpg")
        p.textures([box, id == 8 ? box : try s.image("awesomeface.png")])
        var u = Uniforms(params: [Float(id), s.blend, 0, 0])
        if id == 8 {
            var g = Geometry.quad
            let colors: [V4] = [[0, 0, 1, 1], [0, 1, 0, 1], [1, 0, 0, 1], [1, 1, 0, 1]]
            for i in 0..<4 { g.vertices[i].color = colors[i] }
            s.mesh("tinted", g).draw(p.encoder, u)
        } else if id <= 13 {
            if id == 12 { u.model = rotate(t * 2) }
            if id == 13 {
                u.vp = camera([0, 0, 3])
                u.model = rotate(-0.96, [1, 0, 0])
            }
            s.quad.draw(p.encoder, u)
        } else {
            u.vp = sceneCamera.vp
            if id == 14 {
                u.model = rotate(2 * t, [0.5, 1, 0])
                s.cube.draw(p.encoder, u)
            } else {
                boxes(p, u)
            }
        }
    }
    var sceneCamera: (vp: Matrix, eye: V3) {
        if id == 16 || id == 27 {
            let a = id == 16 ? t : t * 0.55 + s.cameraOffset.x
            let r = 10 + s.cameraOffset.y
            let eye = V3(r * sin(a), 0, r * cos(a))
            return (camera(eye), eye)
        }
        let eye = V3(s.cameraOffset.x, 0, 3 + s.cameraOffset.y)
        return (projection(s.lesson.cameraEnabled ? 64 : 45) * translate(-eye), eye)
    }

    func boxes(_ p: Pass, _ u: Uniforms) {
        let centers: [V3] = [
            [0, 0, 0], [2, 5, -15], [-1.5, -2.2, -2.5], [-3.8, -2, -12.3], [2.4, -0.4, -3.5],
            [-1.7, 3, -7.5], [1.3, -2, -2.5], [1.5, 2, -2.5], [1.5, 0.2, -1.5], [-1.3, 1, -1.5],
        ]
        for (i, c) in centers.enumerated() {
            var object = u
            let angle = Float(i) * 0.1 * Float.pi + (id == 15 && i % 3 == 0 ? 2 * t : 0)
            object.model = translate(c) * rotate(angle, [1, 0.3, 0.5])
            s.cube.draw(p.encoder, object)
        }
    }
}
