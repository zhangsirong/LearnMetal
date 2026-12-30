import CoreText
import Metal

// 57 ASCII 字形共用一张 R8 纹理，基线和推进量以字号为单位。
struct Atlas {
    let font: MTLTexture
    let icons: MTLTexture
    var advances = [Float]()

    init(_ device: MTLDevice) throws {
        let side = 2048
        let cell = 128
        let face = CTFontCreateWithName("Menlo-Bold" as CFString, 96, nil)
        guard
            let ctx = CGContext(
                data: nil, width: side, height: 768, bitsPerComponent: 8, bytesPerRow: side,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
        else { throw LabError("无法生成字形图集") }
        ctx.setAllowsFontSmoothing(false)
        ctx.setShouldSmoothFonts(false)
        ctx.setShouldSubpixelPositionFonts(false)
        ctx.setShouldSubpixelQuantizeFonts(false)
        ctx.setFillColor(gray: 1, alpha: 1)
        for j in 0..<96 {
            var ch = UniChar(j + 32)
            var glyph = CGGlyph()
            CTFontGetGlyphsForCharacters(face, &ch, &glyph, 1)
            var pos = CGPoint(x: j % 16 * cell + 8, y: j / 16 * cell + 28)
            CTFontDrawGlyphs(face, &glyph, &pos, 1, ctx)
            let advance = CTFontGetAdvancesForGlyphs(face, .horizontal, &glyph, nil, 1)
            advances.append(Float(advance) / 96)
        }
        let d = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r8Unorm, width: side, height: 768, mipmapped: false)
        d.usage = .shaderRead
        font = device.makeTexture(descriptor: d)!
        font.replace(
            region: MTLRegionMake2D(0, 0, side, 768), mipmapLevel: 0, withBytes: ctx.data!,
            bytesPerRow: side)
        d.pixelFormat = .rgba8Unorm
        d.width = 384
        d.height = 64
        icons = device.makeTexture(descriptor: d)!
        var pixels = [SIMD4<UInt8>]()
        for j in 0..<64 {
            for i in 0..<384 {
                let p = Self.icon(i / 64, (Float(i % 64) + 0.5) / 32 - 1, 1 - (Float(j) + 0.5) / 32)
                pixels.append(SIMD4<UInt8>(p * 255))
            }
        }
        icons.replace(
            region: MTLRegionMake2D(0, 0, 384, 64), mipmapLevel: 0, withBytes: pixels,
            bytesPerRow: 384 * 4)
    }

    static func icon(_ i: Int, _ x: Float, _ y: Float) -> V4 {
        let u = abs(x)
        let v = abs(y)
        let r = hypot(x, y)
        var c = white
        switch i {
        case 0: c.w = max(0, 1 - r) * (1 - min(1, 5 * u * v))
        case 1:
            let fin = 0.7 - 2.2 * abs(u - 0.68)
            if u < 0.43 && u > 0.24 && y < -0.56 && y > -0.95 { return [0.19, 0.88, 1, 1] }
            if y <= -0.64 + 0.32 * u || y >= max(0.94 - 1.85 * u, fin) || u >= 0.98 { return .zero }
            c =
                y < -0.28
                ? [0.25, 0.49, 0.87, 1]
                : u < 0.21 && y < 0.43
                    ? [0.09, 0.23, 0.52, 1] : u > 0.56 ? [1, 0.55, 0.24, 1] : [0.86, 0.98, 1, 1]
        case 2:
            if u >= 0.98 || v >= 0.95 || u + v * 0.41 >= 1.04 { return .zero }
            if u + 0.54 * v > 0.27 {
                let f: Float = y > 0.47 ? 1 : y < -0.47 ? 0.49 : u + 0.24 * y > 0.6 ? 0.68 : 0.84
                c = [f, f, f, 1]
            }
        case 3:
            c = r > 0.82 ? [1, 0.53, 0.12, 1] : r > 0.62 ? [1, 0.83, 0.4, 1] : [1, 1, 0.94, 1]
            c.w = min(1, max(0, (1 - r) * 12))
        case 4:
            if u + v >= 1 { return .zero }
            if min(u, v) > 0.12 { c = [0.08, 0.94, 0.49, 1] }
        default: break
        }
        return c
    }
}

struct Batch {
    var g = Geometry()

    mutating func rect(_ p: V2, _ dimensions: V2, _ uv: V2, _ span: V2, _ tint: V4) {
        let i = UInt32(g.vertices.count)
        for c: V2 in [[0, 0], [1, 0], [1, 1], [0, 1]] {
            let point = 2 * (p + c * dimensions) - V2(repeating: 1)
            g.vertices.append(Vertex(V3(point, 0), tint, uv + V2(c.x, 1 - c.y) * span))
        }
        g.indices += [i, i + 1, i + 2, i, i + 2, i + 3]
    }

    mutating func icon(_ n: Int, _ p: V2, _ dimensions: V2, _ tint: V4 = white) {
        rect(p - dimensions / 2, dimensions, [(Float(n) + 0.01) / 6, 0.01], [0.98 / 6, 0.98], tint)
    }

    mutating func text(
        _ string: String, _ x: Float, _ y: Float, _ size: Float, _ color: V4, _ atlas: Atlas
    ) {
        var left = x
        for byte in string.utf8 where byte >= 32 && byte < 127 {
            let j = Int(byte) - 32
            let start = V2(Float(j % 16) / 16, Float(5 - j / 16) / 6)
            rect(
                [left - size * 4 / 48, y - size * 14 / 48], V2(repeating: size * 64 / 48), start,
                [1 / 16, 1 / 6], color)
            left += atlas.advances[j] * size
        }
    }

    func flush(_ p: Pass, _ texture: MTLTexture, glyph: Bool = false) throws {
        if g.vertices.isEmpty { return }
        try p.use(glyph ? "glyph" : "sprite", blend: .alpha)
        p.textures([texture])
        Mesh(p.studio.device, g).draw(p.encoder)
    }
}
