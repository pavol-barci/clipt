import CliptCore
import CoreGraphics
import CoreImage

public enum Backdrop {
    public static let frostExposure: Double = -0.45
    public static let frostSaturation: Double = 1.2
    public static let dimExposure: Double = -0.7

    public static func render(_ image: CGImage, background: SelectionBackground, frost: Int, pixelsPerPoint: CGFloat) -> CGImage? {
        let space = image.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)!
        let source = CIImage(cgImage: image)
        let result: CIImage
        switch background {
        case .frosted:
            var blurred = source
            if frost > 0 {
                blurred = source.clampedToExtent()
                    .applyingGaussianBlur(sigma: Double(CGFloat(frost) * pixelsPerPoint))
                    .cropped(to: source.extent)
            }
            result = blurred
                .applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: frostExposure])
                .applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: frostSaturation])
        case .dimmed:
            result = source.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: dimExposure])
        }
        let context = CIContext(options: [.outputColorSpace: space])
        return context.createCGImage(result, from: source.extent, format: .RGBA8, colorSpace: space)
    }
}
