import MetalKit
import ImageIO
import UniformTypeIdentifiers

struct Capture {
    let side:Int
    let pixels:[UInt8]
    let passes:[String]
    init(_ studio:Studio, time:Float, side:Int=320)throws {
        self.side=side
        guard let command=studio.queue.makeCommandBuffer(),
              let read=studio.device.makeBuffer(length:side*side*4,options:.storageModeShared)
        else {throw LabError("GPU 读回缓冲分配失败")}
        let texture=studio.texture("capture",side)
        try Frame(s:studio,command:command,output:texture,t:time).draw()
        guard let blit=command.makeBlitCommandEncoder() else {throw LabError("无法编码读回")}
        blit.copy(from:texture,sourceSlice:0,sourceLevel:0,sourceOrigin:MTLOrigin(),sourceSize:MTLSize(width:side,height:side,depth:1),to:read,destinationOffset:0,destinationBytesPerRow:side*4,destinationBytesPerImage:side*side*4)
        blit.endEncoding()
        command.commit()
        command.waitUntilCompleted()
        guard command.status == .completed else {throw command.error ?? LabError("GPU 执行失败")}
        passes=studio.passNames
        pixels=Array(UnsafeBufferPointer(start:read.contents().assumingMemoryBound(to:UInt8.self),count:read.length))
    }
    func save(_ url:URL)throws {
        let data=CGDataProvider(data:Data(pixels) as CFData)!
        let info=CGBitmapInfo(rawValue:CGImageAlphaInfo.noneSkipFirst.rawValue).union(.byteOrder32Little)
        guard let image=CGImage(width:side,height:side,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:side*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:info,provider:data,decode:nil,shouldInterpolate:false,intent:.defaultIntent),
              let writer=CGImageDestinationCreateWithURL(url as CFURL,UTType.png.identifier as CFString,1,nil) else {throw LabError("无法生成 PNG")}
        CGImageDestinationAddImage(writer,image,nil)
        guard CGImageDestinationFinalize(writer) else {throw LabError("无法保存 PNG")}
    }
}
