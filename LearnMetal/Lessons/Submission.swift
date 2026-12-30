import Metal
import simd

extension Frame {
    // 37、79 三组动态缓冲对应最多三个在途帧，防止 CPU 写入 GPU 正在读取的区域。
    func curves(_ p: Pass) throws {
        let offset = 256 * MemoryLayout<V2>.stride
        let count = id == 37 ? 1 : 2
        if s.lines.isEmpty {
            for _ in 0..<(3 * count) {
                let b = s.device.makeBuffer(length: offset + 256 * 16, options: .storageModeShared)!
                let colors = b.contents().advanced(by: offset).bindMemory(to: V4.self, capacity: 256)
                for i in 0..<256 {
                    colors[i] = id == 37 ? [Float(i) / 255, 0.83, 1 - Float(i) / 320, 1] : white
                }
                s.lines.append(b)
            }
        }
        try p.use("pigment", vertex: "waveform")
        for i in 0..<count {
            let buffer = s.lines[(s.drawIndex % 3) * count + i]
            let points = buffer.contents().bindMemory(to: V2.self, capacity: 256)
            for j in 0..<128 {
                let x = Float(j) / 127 * 1.8 - 0.9
                let y: Float
                if id == 37 {
                    y = 0.29 * sin(x * 9 + t * 3) + 0.17 * cos(x * 5 - t * 4)
                } else {
                    y = i == 0 ? 0.4 + 0.29 * sin(9 * x + t) : -0.48 + 0.22 * cos(15 * x - 2 * t)
                }
                let w: Float = id == 37 ? 0.13 : 0.036
                points[2 * j] = [x, y + w]
                points[2 * j + 1] = [x, y - w]
            }
            let tint: V4 = id == 37 ? white : i == 0 ? [0.22, 0.88, 0.89, 1] : [1, 0.58, 0.18, 1]
            p.encoder.bind(Uniforms(tint: tint))
            p.encoder.setVertexBuffer(buffer, offset: 0, index: 0)
            p.encoder.setVertexBuffer(buffer, offset: offset, index: 2)
            p.encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 256)
        }
    }

    func submission() throws {
        if id == 41 {
            try antialias()
            return
        }
        try render("Submission") { p in
            let e = p.encoder
            switch id {
            case 37, 79: try curves(p)
            case 38:
                var m = rotate(t)
                let shared = s.device.makeBuffer(bytes: &m, length: 64)!
                e.setVertexBuffer(shared, offset: 0, index: 2)
                let triangle = Geometry(vertices: [
                    Vertex([-0.4, -0.32, 0]), Vertex([0.4, -0.32, 0]), Vertex([0, 0.44, 0]),
                ])
                for i in 0...1 {
                    try p.use(i == 0 ? "pigment" : "stripes", vertex: "sharedTransform")
                    let model = translate([i == 0 ? -0.5 : 0.5, 0, 0])
                    s.mesh("triangle", triangle).draw(
                        e, Uniforms(model: model, tint: [0.16, 0.82, 0.79, 1]))
                }
            case 39:
                try p.use("pigment", vertex: "houses")
                var centers = [V2]()
                for i in 0..<9 { centers.append(V2(Float(i % 3 - 1) * 0.62, Float(i / 3 - 1) * 0.59)) }
                e.setVertexBytes(centers, length: 9 * 8, index: 0)
                e.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 81)
            default:  // 40 每个实例只需要中心、半径、相位。
                try p.use("pigment", vertex: "pinwheels")
                var g = Geometry()
                var instances = [V4]()
                for i in 0..<4 {
                    let a = Float(i) * Float.pi / 2
                    g.vertices += [
                        Vertex(.zero), Vertex([cos(a), sin(a), 0]),
                        Vertex([0.68 * cos(a) - 0.45 * sin(a), 0.68 * sin(a) + 0.45 * cos(a), 0]),
                    ]
                }
                for i in 0..<81 {
                    let x = Float(i % 9 - 4) * 0.215
                    let y = Float(i / 9 - 4) * 0.215
                    instances.append([
                        x, y, 0.085 + 0.014 * cos(Float(i)), 0.5 + 0.5 * sin(Float(i) * 0.36),
                    ])
                }
                e.setVertexBytes(instances, length: 81 * 16, index: 2)
                s.mesh("blades", g).draw(e, Uniforms(params: params), instances: 81)
            }
        }
    }

    func antialias() throws {
        guard s.device.supportsTextureSampleCount(4) else { throw LabError("需要 4× MSAA") }
        var g = Geometry()
        for i in 0..<24 {
            let a = Float(i) * Float.pi / 12
            g.vertices.append(Vertex([0.13 * cos(a), 0.13 * sin(a), 0], [1, 0.48, 0.18, 1]))
            for b in [a - 0.016, a + 0.016] {
                g.vertices.append(Vertex([0.88 * cos(b), 0.88 * sin(b), 0], [0.25, 1, 0.91, 1]))
            }
        }
        let single = target("single")
        let resolved = target("resolved")
        let msaa = s.texture("4x", side, samples: 4)
        for tex in [single, msaa] {
            try render(
                "Samples \(tex.sampleCount)", to: [tex], resolve: tex.sampleCount > 1 ? resolved : nil
            ) { p in
                try p.use("pigment")
                s.mesh("spokes", g).draw(p.encoder)
            }
        }
        try screen("compareSamples", [single, resolved])
    }
}
