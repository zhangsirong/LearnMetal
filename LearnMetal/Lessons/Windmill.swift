import Metal
import simd

// 限定为课程资源使用的 OBJ 子集，位置按面共享，硬边两侧拆开。
private func readMill(_ device: MTLDevice, wire: Bool) throws -> [Mesh] {
    func lines(_ file: String) throws -> [[String]] {
        try String(contentsOf: resource(file), encoding: .utf8).split(whereSeparator: \.isNewline).map {
            $0.split(whereSeparator: \.isWhitespace).map(String.init)
        }
    }

    func vector(_ fields: [String]) throws -> V3 {
        let a = fields.dropFirst().compactMap(Float.init)
        guard a.count == 3 else { throw LabError("模型向量无效") }
        return V3(a[0], a[1], a[2])
    }
    var materials = [String: V4]()
    var name = ""
    for f in try lines("Windmill.mtl") {
        if f.first == "newmtl" { name = f.last! }
        if f.first == "Kd" { materials[name] = V4(try vector(f), 1) }
    }
    var parts = [Geometry]()
    var points = [V3]()
    var color = white
    for f in try lines("Windmill.obj") {
        switch f.first {
        case "o": parts.append(Geometry())
        case "v": points.append(try vector(f))
        case "usemtl":
            guard let c = materials[f.last!] else { throw LabError("材质缺失") }
            color = c
        case "f":
            let face = try f.dropFirst().map { token -> V3 in
                guard let i = Int(token), points.indices.contains(i - 1) else {
                    throw LabError("OBJ 索引越界")
                }
                return points[i - 1]
            }
            guard face.count >= 3, !parts.isEmpty else { throw LabError("无效的 OBJ 面") }
            parts[parts.count - 1].face(face, color)
        default: continue
        }
    }
    guard parts.count == 2, parts.allSatisfy({ !$0.indices.isEmpty }) else { throw LabError("缺少塔身或叶片") }
    return parts.map { part in
        var g = part
        if wire {
            g.indices = []
            for i in stride(from: 0, to: part.indices.count, by: 3) {
                let a = part.indices[i]
                let b = part.indices[i + 1]
                let c = part.indices[i + 2]
                g.indices += [a, b, b, c, c, a]
            }
        }
        return Mesh(device, g)
    }
}

extension Frame {
    func windmill() throws {
        if s.mill.isEmpty { s.mill = try readMill(s.device, wire: id == 28) }
        try render("Windmill", depth: target("z", .depth32Float)) { p in
            try p.use(id == 28 ? "pigment" : "solid", depth: .write)
            var u = Uniforms(vp: camera([2.1, 1.25, 4.25], [0, 0.06, 0]))
            u.params.z = id == 29 ? 1 : 0
            s.mill[0].draw(p.encoder, u, type: id == 28 ? .line : .triangle)
            u.model = translate([0, 0.43, 0]) * rotate(id == 30 ? 0.52 + 1.4 * t : 1.052)
            s.mill[1].draw(p.encoder, u, type: id == 28 ? .line : .triangle)
        }
    }
}
