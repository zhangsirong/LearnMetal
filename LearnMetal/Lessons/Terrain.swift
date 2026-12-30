import Foundation
import simd

func heightField(adaptive: Bool) -> Geometry {
    var heights = [Float]()
    for j in 0...64 {
        for i in 0...64 {
            let x = Float(i - 32) * 0.08
            let z = Float(j - 32) * 0.08
            let ridge = exp(-0.86 * (x * x + z * z))
            let side = exp(-1.8 * ((x - 1.25) * (x - 1.25) + (z + 0.38) * (z + 0.38)))
            let waves: Float =
                0.24 * cos(5 * x + 2 * z) + 0.21 * sin(4 * z - 3 * x) + 0.064 * cos(13 * x + 6 * z)
            heights.append(max(0, (1.76 + waves) * ridge + 1.03 * side - 0.12))
        }
    }

    func height(_ i: Int, _ j: Int) -> Float { heights[min(64, max(0, j)) * 65 + min(64, max(0, i))] }

    func sample(_ i: Int, _ j: Int) -> Vertex {
        let h = height(i, j)
        let n = normalize(
            V3(height(i - 1, j) - height(i + 1, j), 0.16, height(i, j - 1) - height(i, j + 1)))
        let tint: V4 =
            h == 0
            ? [0.09, 0.45, 0.66, 1]
            : h < 0.09
                ? [0.93, 0.77, 0.47, 1]
                : h < 0.87 ? [0.24, 0.73, 0.47, 1] : h < 1.48 ? [0.57, 0.49, 0.39, 1] : white
        return Vertex([Float(i - 32) * 0.08, h, Float(j - 32) * 0.08], tint, .zero, n)
    }
    var g = Geometry()
    if !adaptive {
        for j in 0...64 {
            for i in 0...64 {
                let n = UInt32(g.vertices.count)
                g.vertices.append(sample(i, j))
                if i < 64 && j < 64 { g.indices += [n, n + 65, n + 1, n + 1, n + 65, n + 66] }
            }
        }
        return g
    }

    // 两个相邻块按同一条边的高度差决定分段数，确保公共边没有裂缝。
    for j in stride(from: 0, to: 64, by: 4) {
        for i in stride(from: 0, to: 64, by: 4) {
            let corners = [(i, j), (i, j + 4), (i + 4, j + 4), (i + 4, j), (i, j)]
            for k in 0..<4 {
                let (x, z) = corners[k]
                let (x2, z2) = corners[k + 1]
                let change = abs(height(x, z) - height(x2, z2))
                let segments = change > 0.26 ? 4 : change > 0.045 ? 2 : 1
                for l in 0..<segments {
                    g.vertices.append(sample(i + 2, j + 2))
                    for a in [0, 1] {
                        var v = sample(
                            x + (x2 - x) * (l + a) / segments, z + (z2 - z) * (l + a) / segments)
                        v.uv = a == 0 ? [1, 0] : [0, 1]
                        g.vertices.append(v)
                    }
                }
            }
        }
    }
    return g
}
