import Metal

let navy = MTLClearColorMake(0.04, 0.08, 0.15, 1)

struct Pass {
    let studio: Studio
    let encoder: MTLRenderCommandEncoder
    let colors: [MTLPixelFormat]
    let depthFormat: MTLPixelFormat
    let samples: Int

    func use(
        _ fragment: String, vertex: String = "transform", blend: Blend = .opaque, depth: Depth = .off
    ) throws {
        let key = Pipeline(
            vertex: vertex, fragment: fragment, formats: colors, depth: depthFormat, samples: samples,
            blend: blend)
        encoder.setRenderPipelineState(try studio.pipeline(key))
        if depthFormat != .invalid { encoder.setDepthStencilState(studio.depth(depth)) }
    }

    func textures(_ textures: [MTLTexture]) {
        for (i, t) in textures.enumerated() { encoder.setFragmentTexture(t, index: i) }
    }
}

struct Frame {
    let s: Studio
    let command: MTLCommandBuffer
    let output: MTLTexture
    let t: Float
    var id: Int { s.lesson.id }
    var side: Int { output.width }
    var params: V4 { [Float(id), t, Float(side), 0] }

    func target(_ key: String, _ format: MTLPixelFormat = .bgra8Unorm) -> MTLTexture {
        s.texture(key, side, format)
    }

    // 一次 pass 共用一组附件，可在内部切换多个管线和深度状态。
    func render(
        _ name: String, to colors: [MTLTexture]? = nil, clear: MTLClearColor = navy,
        clearOverrides: [Int: MTLClearColor] = [:], depth: MTLTexture? = nil,
        depthSlice: Int = 0, resolve: MTLTexture? = nil, load: Bool = false,
        _ body: (Pass) throws -> Void
    ) throws {
        let textures = colors ?? [output]
        let desc = MTLRenderPassDescriptor()
        for (i, texture) in textures.enumerated() {
            let a = desc.colorAttachments[i]!
            a.texture = texture
            a.loadAction = load ? .load : .clear
            a.clearColor = clearOverrides[i] ?? clear
            a.storeAction = resolve == nil ? .store : .multisampleResolve
            a.resolveTexture = resolve
        }
        if let depth {
            desc.depthAttachment.texture = depth
            desc.depthAttachment.slice = depthSlice
            desc.depthAttachment.loadAction = .clear
            desc.depthAttachment.storeAction =
                depth.pixelFormat == .depth32Float_stencil8 ? .dontCare : .store
            desc.depthAttachment.clearDepth = 1
            if depth.pixelFormat == .depth32Float_stencil8 {
                desc.stencilAttachment.texture = depth
                desc.stencilAttachment.loadAction = .clear
                desc.stencilAttachment.storeAction = .dontCare
                desc.stencilAttachment.clearStencil = 0
            }
        }
        guard let enc = command.makeRenderCommandEncoder(descriptor: desc) else { throw LabError(name) }
        defer { enc.endEncoding() }
        enc.label = name
        s.passNames.append(name)
        enc.setFrontFacing(.counterClockwise)
        try body(
            Pass(
                studio: s, encoder: enc, colors: textures.map(\.pixelFormat),
                depthFormat: depth?.pixelFormat ?? .invalid, samples: textures.first?.sampleCount ?? 1))
    }

    func screen(
        _ fragment: String, _ images: [MTLTexture] = [], to target: MTLTexture? = nil, data: V4? = nil,
        matrix: Matrix = identity
    ) throws {
        try render(fragment, to: [target ?? output]) { p in
            try p.use(fragment, vertex: "fullscreen")
            p.textures(images)
            p.encoder.bind(Uniforms(vp: matrix, params: data ?? params))
            p.encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        }
    }

    func kernel(
        _ name: String, _ textures: [MTLTexture], _ data: V4 = .zero, count: Int = 1, level: Int = 0
    ) throws {
        let state = try s.compute(name)
        guard let e = command.makeComputeCommandEncoder() else { throw LabError(name) }
        e.label = name
        s.passNames.append(name)
        e.setComputePipelineState(state)
        for (i, tex) in textures.enumerated() { e.setTexture(tex, index: i) }
        var info = data
        e.setBytes(&info, length: 16, index: 0)
        let out = textures.last!
        let w = max(out.width >> level, 1)
        let h = max(out.height >> level, 1)
        e.dispatchThreadgroups(
            MTLSize(width: (w + 7) / 8, height: (h + 7) / 8, depth: count),
            threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1))
        e.endEncoding()
    }

    func draw() throws {
        s.passNames.removeAll(keepingCapacity: true)
        command.label = "LearnMetal \(id)"
        switch id {
        case 1...17: try basics()
        case 18...27: try lighting()
        case 28...30: try windmill()
        case 31...36: try testing()
        case 37...41: try submission()
        case 42, 43, 46, 47, 52...55: try surface()
        case 44, 45, 74: try shadows()
        case 48, 49, 81: try bloom()
        case 50, 51: try deferred()
        case 56...70: try practice()
        case 71...73: try layers()
        case 75...79: try scenes()
        case 80: try waves()
        case 82: try screen("areaLight")
        default: throw LabError("未知课程")
        }
        s.drawIndex += 1
    }
}
