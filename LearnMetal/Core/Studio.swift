import MetalKit

struct LabError: LocalizedError {
    let message: String

    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

func resource(_ name: String) throws -> URL {
    guard let url = Bundle.main.url(forResource: name, withExtension: nil, subdirectory: "CourseData")
    else { throw LabError("缺少资源 \(name)") }
    return url
}

enum Blend: Hashable { case opaque, alpha, weighted }

enum Depth { case off, write, read, stencil, outline }

struct Pipeline: Hashable {
    let vertex: String, fragment: String
    let formats: [MTLPixelFormat]
    let depth: MTLPixelFormat
    let samples: Int
    let blend: Blend
}

// 一次打开一课。缓存随课程释放，命令缓冲持有仍在飞行中的资源。
final class Studio {
    let device: MTLDevice
    let queue: MTLCommandQueue
    let library: MTLLibrary
    let lesson: Lesson
    private var pipelines: [Pipeline: MTLRenderPipelineState] = [:]
    private var depths: [Depth: MTLDepthStencilState] = [:]
    private var computes: [String: MTLComputePipelineState] = [:]
    private var targets: [String: MTLTexture] = [:]
    private var meshes: [String: Mesh] = [:]
    private var images: [String: MTLTexture] = [:]
    var cameraOffset = V2.zero
    var blend: Float = 0.2
    var game: Harbor?
    var atlas: Atlas?
    var mill: [Mesh] = []
    var ready = false
    var waveStep = 0
    var lines: [MTLBuffer] = []
    var drawIndex = 0
    var passNames: [String] = []

    init(_ lesson: Lesson, device: MTLDevice) throws {
        guard let q = device.makeCommandQueue(), let lib = device.makeDefaultLibrary() else {
            throw LabError("无法初始化命令队列或 default.metallib")
        }
        self.device = device
        self.lesson = lesson
        queue = q
        library = lib
        if lesson.game { game = try Harbor(lesson.id) }
    }

    func function(_ name: String) throws -> MTLFunction {
        guard let f = library.makeFunction(name: name) else { throw LabError("未找到着色器 \(name)") }
        return f
    }

    func mesh(_ key: String, _ make: @autoclosure () -> Geometry) -> Mesh {
        if let mesh = meshes[key] { return mesh }
        let m = Mesh(device, make())
        meshes[key] = m
        return m
    }
    var cube: Mesh { mesh("cube", .cube) }
    var quad: Mesh { mesh("quad", .quad) }

    func image(_ name: String) throws -> MTLTexture {
        if let t = images[name] { return t }
        let t = try MTKTextureLoader(device: device).newTexture(
            URL: resource(name), options: [.SRGB: false, .generateMipmaps: true])
        t.label = name
        images[name] = t
        return t
    }

    func texture(
        _ key: String, _ side: Int, _ format: MTLPixelFormat = .bgra8Unorm, samples: Int = 1,
        cube: Bool = false, mip: Bool = false, compute: Bool = false
    ) -> MTLTexture {
        if let t = targets[key], t.width == side, t.pixelFormat == format { return t }
        let d = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: format, width: side, height: side, mipmapped: mip)
        d.storageMode = .private
        d.usage = compute ? [.shaderRead, .shaderWrite] : [.renderTarget, .shaderRead]
        if cube { d.textureType = .typeCube }
        if samples > 1 {
            d.sampleCount = samples
            d.textureType = .type2DMultisample
            d.usage = .renderTarget
        }
        let t = device.makeTexture(descriptor: d)!
        t.label = key
        targets[key] = t
        return t
    }

    func pipeline(_ key: Pipeline) throws -> MTLRenderPipelineState {
        if let p = pipelines[key] { return p }
        let d = MTLRenderPipelineDescriptor()
        d.label = key.fragment
        d.vertexFunction = try function(key.vertex)
        if !key.fragment.isEmpty { d.fragmentFunction = try function(key.fragment) }
        d.depthAttachmentPixelFormat = key.depth
        if key.depth == .depth32Float_stencil8 { d.stencilAttachmentPixelFormat = key.depth }
        d.rasterSampleCount = key.samples
        for (i, format) in key.formats.enumerated() {
            let a = d.colorAttachments[i]!
            a.pixelFormat = format
            if key.blend != .opaque {
                a.isBlendingEnabled = true
                if key.blend == .alpha {
                    a.sourceRGBBlendFactor = .sourceAlpha
                    a.destinationRGBBlendFactor = .oneMinusSourceAlpha
                    a.destinationAlphaBlendFactor = .oneMinusSourceAlpha
                } else {
                    // 72：第一张累加预乘颜色和权重，第二张累乘剩余透射率。
                    a.sourceRGBBlendFactor = i == 0 ? .one : .zero
                    a.destinationRGBBlendFactor = i == 0 ? .one : .oneMinusSourceColor
                    a.destinationAlphaBlendFactor = .one
                }
            }
        }
        let p = try device.makeRenderPipelineState(descriptor: d)
        pipelines[key] = p
        return p
    }

    func depth(_ mode: Depth) -> MTLDepthStencilState {
        if let s = depths[mode] { return s }
        let d = MTLDepthStencilDescriptor()
        d.depthCompareFunction = (mode == .off || mode == .outline) ? .always : .less
        d.isDepthWriteEnabled = mode == .write || mode == .stencil
        if mode == .stencil || mode == .outline {
            let s = MTLStencilDescriptor()
            s.stencilCompareFunction = mode == .stencil ? .always : .notEqual
            s.depthStencilPassOperation = mode == .stencil ? .replace : .keep
            d.frontFaceStencil = s
            d.backFaceStencil = s
        }
        let s = device.makeDepthStencilState(descriptor: d)!
        depths[mode] = s
        return s
    }

    func compute(_ name: String) throws -> MTLComputePipelineState {
        if let c = computes[name] { return c }
        let c = try device.makeComputePipelineState(function: function(name))
        computes[name] = c
        return c
    }
}
