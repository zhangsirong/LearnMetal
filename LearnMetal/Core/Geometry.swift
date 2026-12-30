import Metal
import simd

typealias V2 = SIMD2<Float>
typealias V3 = SIMD3<Float>
typealias V4 = SIMD4<Float>
typealias Matrix = simd_float4x4
let identity = matrix_identity_float4x4
let white = V4(repeating: 1)

func translate(_ p: V3) -> Matrix {
    var m = identity
    m.columns.3 = V4(p, 1)
    return m
}

func scale(_ v: V3) -> Matrix { Matrix(diagonal: V4(v, 1)) }

func size(_ s: Float) -> Matrix { scale(V3(repeating: s)) }

func rotate(_ a: Float, _ axis: V3 = [0, 0, 1]) -> Matrix {
    Matrix(simd_quatf(angle: a, axis: normalize(axis)))
}

// 右手相机朝 -Z。Metal 的近平面映射到 0，远平面映射到 1。
func projection(_ degrees: Float = 45, near: Float = 0.1, far: Float = 100, aspect: Float = 1) -> Matrix
{
    let f = 1 / tan(degrees * .pi / 360)
    let z = far / (near - far)
    return Matrix([f / aspect, 0, 0, 0], [0, f, 0, 0], [0, 0, z, -1], [0, 0, z * near, 0])
}

func view(_ eye: V3, _ target: V3 = .zero, up: V3 = [0, 1, 0]) -> Matrix {
    let z = normalize(eye - target)
    let x = normalize(cross(up, z))
    let y = cross(z, x)
    return Matrix(V4(x, 0), V4(y, 0), V4(z, 0), [0, 0, 0, 1]).transpose * translate(-eye)
}

func camera(_ eye: V3, _ target: V3 = .zero) -> Matrix { projection() * view(eye, target) }

// 与 Common.h 的字段顺序和对齐保持一致。SIMD3 的步长也是 16 字节。
struct Vertex {
    var position: V3
    var normal: V3
    var color: V4
    var uv: V2

    init(_ p: V3, _ c: V4 = white, _ uv: V2 = .zero, _ n: V3 = [0, 0, 1]) {
        position = p
        normal = n
        color = c
        self.uv = uv
    }
}

struct Uniforms {
    var vp = identity
    var model = identity
    var tint = white
    var params = V4.zero
    var eye = V4.zero
    var extra = V4.zero
}

struct Geometry {
    var vertices: [Vertex] = []
    var indices: [UInt32] = []

    mutating func face(_ points: [V3], _ c: V4 = white, normal: V3? = nil) {
        let start = UInt32(vertices.count)
        let n = normal ?? normalize(cross(points[1] - points[0], points[2] - points[0]))
        let uv: [V2] = [[0, 1], [1, 1], [1, 0], [0, 0]]
        for (i, p) in points.enumerated() { vertices.append(Vertex(p, c, uv[i % 4], n)) }
        for i in 2..<points.count { indices += [start, start + UInt32(i - 1), start + UInt32(i)] }
    }
    static let quad: Geometry = {
        var g = Geometry()
        g.face([[-0.5, -0.5, 0], [0.5, -0.5, 0], [0.5, 0.5, 0], [-0.5, 0.5, 0]])
        return g
    }()
    static let cube: Geometry = {
        var g = Geometry()
        let axes: [V3] = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
        for i in 0..<3 {
            for direction: Float in [-1, 1] {
                let n = axes[i] * direction
                let u = axes[(i + 1) % 3] * direction / 2
                let v = axes[(i + 2) % 3] / 2
                let p = n / 2
                g.face([p - u - v, p + u - v, p + u + v, p - u + v], normal: n)
            }
        }
        return g
    }()
}

struct Mesh {
    let vertices: MTLBuffer
    let indices: MTLBuffer?
    let count: Int

    init(_ device: MTLDevice, _ g: Geometry) {
        vertices = device.makeBuffer(
            bytes: g.vertices, length: g.vertices.count * MemoryLayout<Vertex>.stride)!
        indices =
            g.indices.isEmpty ? nil : device.makeBuffer(bytes: g.indices, length: g.indices.count * 4)
        count = indices == nil ? g.vertices.count : g.indices.count
    }

    func draw(
        _ encoder: MTLRenderCommandEncoder, _ u: Uniforms = Uniforms(),
        type: MTLPrimitiveType = .triangle, instances: Int = 1
    ) {
        encoder.setVertexBuffer(vertices, offset: 0, index: 0)
        encoder.bind(u)
        if let indices {
            encoder.drawIndexedPrimitives(
                type: type, indexCount: count, indexType: .uint32, indexBuffer: indices,
                indexBufferOffset: 0, instanceCount: instances)
        } else {
            encoder.drawPrimitives(
                type: type, vertexStart: 0, vertexCount: count, instanceCount: instances)
        }
    }
}

extension MTLRenderCommandEncoder {
    func bind(_ input: Uniforms) {
        var u = input
        setVertexBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 1)
        setFragmentBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 1)
    }
}
