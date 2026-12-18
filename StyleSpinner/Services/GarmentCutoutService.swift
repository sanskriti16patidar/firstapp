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

/// Normalized body-zone landmarks (in SwiftUI top-left [0, 1] coordinates) for placing
/// personal wardrobe cutouts directly onto a studio model lookbook photo.
struct ModelBodyAnchors: Equatable, Sendable {
    let upperCenter: CGPoint
    let fullCenter: CGPoint
    let lowerCenter: CGPoint
    let sideCenter: CGPoint
    let shoulderWidthRatio: CGFloat

    static let studioDefault = ModelBodyAnchors(
        upperCenter: CGPoint(x: 0.50, y: 0.365),
        fullCenter: CGPoint(x: 0.50, y: 0.53),
        lowerCenter: CGPoint(x: 0.50, y: 0.65),
        sideCenter: CGPoint(x: 0.65, y: 0.56),
        shoulderWidthRatio: 0.28
    )

    func defaultPlacement(for zone: ModelFitZone) -> ModelOverlayPlacement {
        switch zone {
        case .upper:
            return ModelOverlayPlacement(
                xRatio: upperCenter.x,
                yRatio: upperCenter.y,
                scale: max(0.85, min(1.20, shoulderWidthRatio / 0.28)),
                zone: .upper
            )
        case .full:
            return ModelOverlayPlacement(
                xRatio: fullCenter.x,
                yRatio: fullCenter.y,
                scale: max(1.18, min(1.55, (shoulderWidthRatio / 0.28) * 1.32)),
                zone: .full
            )
        case .lower:
            return ModelOverlayPlacement(
                xRatio: lowerCenter.x,
                yRatio: lowerCenter.y,
                scale: max(0.90, min(1.25, (shoulderWidthRatio / 0.28) * 1.04)),
                zone: .lower
            )
        case .side:
            return ModelOverlayPlacement(
                xRatio: sideCenter.x,
                yRatio: sideCenter.y,
                scale: 0.72,
                zone: .side
            )
        }
    }
}

private actor ModelAnchorCache {
    static let shared = ModelAnchorCache()
    private var storage: [String: ModelBodyAnchors] = [:]

    func anchors(for assetName: String) -> ModelBodyAnchors? {
        storage[assetName]
    }

    func store(_ anchors: ModelBodyAnchors, for assetName: String) {
        storage[assetName] = anchors
    }
}

enum GarmentCutoutService {
    /// Extracts the foreground garment from raw image data using Vision subject lifting
    /// and returns PNG data with a transparent background cropped tightly to the garment.
    /// Falls back cleanly to a resized transparent-padded PNG if no distinct foreground mask is found.
    static func liftGarmentSubject(from imageData: Data, maxDimension: CGFloat = 768) async -> Data? {
        await Task.detached(priority: .userInitiated) {
            liftGarmentSubjectSync(from: imageData, maxDimension: maxDimension)
        }.value
    }

    /// Infers the most natural starting fit zone on the model from a lifted garment cutout's proportions.
    static func suggestedFitZone(for image: UIImage?) -> ModelFitZone {
        guard let image, image.size.width > 0, image.size.height > 0 else {
            return .upper
        }
        let aspect = image.size.height / image.size.width
        if aspect >= 1.38 {
            return .full
        }
        if aspect <= 0.74 {
            return .side
        }
        return .upper
    }

    /// Detects body pose landmarks on a bundled studio model portrait via Vision,
    /// caching results per asset name and falling back to calibrated studio defaults.
    static func detectModelBodyAnchors(forAssetName assetName: String) async -> ModelBodyAnchors {
        if let cached = await ModelAnchorCache.shared.anchors(for: assetName) {
            return cached
        }

        let image = await MainActor.run { UIImage(named: assetName) }
        guard let cgImage = image?.cgImage else {
            return .studioDefault
        }

        let detected = await Task.detached(priority: .userInitiated) {
            detectBodyAnchorsSync(in: cgImage)
        }.value
        await ModelAnchorCache.shared.store(detected, for: assetName)
        return detected
    }

    nonisolated private static func detectBodyAnchorsSync(in cgImage: CGImage) -> ModelBodyAnchors {
        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        guard (try? handler.perform([request])) != nil,
              let observation = request.results?.first else {
            return .studioDefault
        }

        func swiftUIPoint(_ joint: VNHumanBodyPoseObservation.JointName) -> CGPoint? {
            guard let recognized = try? observation.recognizedPoint(joint),
                  recognized.confidence >= 0.2 else {
                return nil
            }
            return CGPoint(
                x: min(max(recognized.location.x, 0.2), 0.8),
                y: min(max(1.0 - recognized.location.y, 0.12), 0.92)
            )
        }

        let neck = swiftUIPoint(.neck)
        let leftShoulder = swiftUIPoint(.leftShoulder)
        let rightShoulder = swiftUIPoint(.rightShoulder)
        let root = swiftUIPoint(.root)
        let leftHip = swiftUIPoint(.leftHip)
        let rightHip = swiftUIPoint(.rightHip)
        let leftAnkle = swiftUIPoint(.leftAnkle)
        let rightAnkle = swiftUIPoint(.rightAnkle)
        let leftWrist = swiftUIPoint(.leftWrist)
        let rightWrist = swiftUIPoint(.rightWrist)

        let shoulderMid: CGPoint? = {
            if let l = leftShoulder, let r = rightShoulder {
                return CGPoint(x: (l.x + r.x) * 0.5, y: (l.y + r.y) * 0.5)
            }
            return neck
        }()

        let hipMid: CGPoint? = {
            if let l = leftHip, let r = rightHip {
                return CGPoint(x: (l.x + r.x) * 0.5, y: (l.y + r.y) * 0.5)
            }
            return root
        }()

        let ankleMid: CGPoint? = {
            if let l = leftAnkle, let r = rightAnkle {
                return CGPoint(x: (l.x + r.x) * 0.5, y: (l.y + r.y) * 0.5)
            }
            return leftAnkle ?? rightAnkle
        }()

        let upperCenter: CGPoint = {
            if let top = shoulderMid, let hips = hipMid {
                return CGPoint(
                    x: (top.x + hips.x) * 0.5,
                    y: min(max(top.y * 0.48 + hips.y * 0.52, 0.24), 0.46)
                )
            }
            return ModelBodyAnchors.studioDefault.upperCenter
        }()

        let lowerCenter: CGPoint = {
            if let hips = hipMid {
                let bottomY = ankleMid?.y ?? min(hips.y + 0.34, 0.88)
                return CGPoint(
                    x: hips.x,
                    y: min(max(hips.y * 0.48 + bottomY * 0.52, 0.52), 0.78)
                )
            }
            return ModelBodyAnchors.studioDefault.lowerCenter
        }()

        let fullCenter: CGPoint = {
            if let top = shoulderMid {
                let bottomY = ankleMid?.y ?? ((hipMid?.y ?? 0.50) + 0.32)
                return CGPoint(
                    x: upperCenter.x,
                    y: min(max(top.y * 0.35 + bottomY * 0.65 - 0.03, 0.40), 0.62)
                )
            }
            return ModelBodyAnchors.studioDefault.fullCenter
        }()

        let sideCenter: CGPoint = {
            if let wrist = rightWrist ?? leftWrist {
                let offsetX: CGFloat = wrist.x >= upperCenter.x ? 0.04 : -0.04
                return CGPoint(
                    x: min(max(wrist.x + offsetX, 0.22), 0.78),
                    y: min(max(wrist.y + 0.04, 0.40), 0.72)
                )
            }
            return ModelBodyAnchors.studioDefault.sideCenter
        }()

        let shoulderWidthRatio: CGFloat = {
            if let l = leftShoulder, let r = rightShoulder {
                return min(max(abs(l.x - r.x) * 1.45, 0.20), 0.40)
            }
            return ModelBodyAnchors.studioDefault.shoulderWidthRatio
        }()

        return ModelBodyAnchors(
            upperCenter: upperCenter,
            fullCenter: fullCenter,
            lowerCenter: lowerCenter,
            sideCenter: sideCenter,
            shoulderWidthRatio: shoulderWidthRatio
        )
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
