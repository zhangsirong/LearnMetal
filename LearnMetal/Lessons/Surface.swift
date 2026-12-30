import Metal

extension Frame {
    // 36、54、55 共用一个线性 HDR 环境。写入每一个立方体面后，按方向采样。
    func environment() throws -> MTLTexture {
        let sky = s.texture("sky", 128, .rgba16Float, cube: true, compute: true)
        if !s.ready {
            try kernel("paintSky", [sky], count: 6)
            if id == 36 { s.ready = true }
        }
        return sky
    }

    func surface() throws {
        switch id {
        case 42: try screen("gloss")
        case 43: try screen("gammaBands")
        case 46, 47:
            let map = s.texture("brick", 128, .rgba8Unorm, compute: true)
            if !s.ready {
                try kernel("brickNormals", [map])
                s.ready = true
            }
            try screen("brickWall", [map])
        case 52, 53: try screen("microfacet", data: [Float(id), id == 52 ? 0.38 : t, 0, 0])
        default:
            let sky = try environment()
            let diffuse = s.texture("irradiance", 32, .rgba16Float, cube: true, compute: true)
            let spec = s.texture("prefilter", 32, .rgba16Float, cube: true, mip: true, compute: true)
            let lut = s.texture("BRDF", 96, .rg16Float, compute: true)
            if !s.ready {
                try kernel("convolveSky", [sky, diffuse], [-1, 0, 0, 0], count: 6)
                if id == 55 {
                    for level in 0...5 {
                        try kernel(
                            "convolveSky", [sky, spec], [Float(level) / 5, Float(level), 0, 0],
                            count: 6, level: level)
                    }
                    try kernel("integrateBRDF", [lut])
                }
                s.ready = true
            }
            try screen("illustrateIBL", [sky, diffuse, id == 55 ? spec : sky, lut])
        }
    }
}
