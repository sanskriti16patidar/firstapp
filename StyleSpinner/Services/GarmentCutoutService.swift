//
//  GarmentCutoutService.swift
//  StyleSpinner
//
//  Uses Apple Vision (iOS 17+) foreground subject lifting to remove backgrounds
//  from user wardrobe photos so real garments pin seamlessly onto flat-lay boards.
//

import CoreImage
import Foundation
import ImageIO
import UIKit
import Vision

enum GarmentCutoutService {
    /// Extracts the foreground garment from raw image data using Vision subject lifting
    /// and returns PNG data with a transparent background cropped tightly to the garment.
    /// Falls back cleanly to a resized transparent-padded PNG if no distinct foreground mask is found.
    static func liftGarmentSubject(from imageData: Data, maxDimension: CGFloat = 512) async -> Data? {
        await Task.detached(priority: .userInitiated) {
            liftGarmentSubjectSync(from: imageData, maxDimension: maxDimension)
        }.value
    }

    nonisolated private static func liftGarmentSubjectSync(from imageData: Data, maxDimension: CGFloat) -> Data? {
        guard let uiImage = UIImage(data: imageData),
              let cgImage = uiImage.cgImage else {
            return nil
        }

        let orientation = cgImagePropertyOrientation(from: uiImage.imageOrientation)
        let context = CIContext(options: [.useSoftwareRenderer: false])

        // Try iOS 17+ foreground instance masking first.
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
        let request = VNGenerateForegroundInstanceMaskRequest()

        if (try? handler.perform([request])) != nil,
           let observation = request.results?.first,
           !observation.allInstances.isEmpty,
           let maskedBuffer = try? observation.generateMaskedImage(
               ofInstances: observation.allInstances,
               from: handler,
               croppedToInstancesExtent: true
           ) {
            let maskedCI = CIImage(cvPixelBuffer: maskedBuffer)
            if let pngData = renderScaledPNG(from: maskedCI, context: context, maxDimension: maxDimension) {
                return pngData
            }
        }

        // Fallback: preserve orientation and resize cleanly so import always succeeds.
        let normalizedCI = CIImage(cgImage: cgImage).oriented(orientation)
        return renderScaledPNG(from: normalizedCI, context: context, maxDimension: maxDimension)
    }

    nonisolated private static func renderScaledPNG(
        from image: CIImage,
        context: CIContext,
        maxDimension: CGFloat
    ) -> Data? {
        let extent = image.extent
        guard extent.width > 0, extent.height > 0 else { return nil }

        let scale = min(maxDimension / extent.width, maxDimension / extent.height, 1.0)
        let scaled = image.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let targetRect = scaled.extent.integral

        guard let outputCG = context.createCGImage(scaled, from: targetRect) else {
            return nil
        }
        return UIImage(cgImage: outputCG).pngData()
    }

    nonisolated private static func cgImagePropertyOrientation(
        from orientation: UIImage.Orientation
    ) -> CGImagePropertyOrientation {
        switch orientation {
        case .up:
            return .up
        case .down:
            return .down
        case .left:
            return .left
        case .right:
            return .right
        case .upMirrored:
            return .upMirrored
        case .downMirrored:
            return .downMirrored
        case .leftMirrored:
            return .leftMirrored
        case .rightMirrored:
            return .rightMirrored
        @unknown default:
            return .up
        }
    }
}
