//
//  PreviewShape.swift
//  Glance
//
//  Created by Kavindu Dissanayake on 2026-02-23.
//

import SwiftUI

/// Size of the camera preview view.
enum PreviewSize: String, CaseIterable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
    case full = "Full"

    var isFullScreen: Bool { self == .full }

    var width: CGFloat {
        switch self {
        case .small: return 480
        case .medium: return 640
        case .large: return 800
        case .full: return 0
        }
    }

    var height: CGFloat {
        switch self {
        case .small: return 360
        case .medium: return 480
        case .large: return 600
        case .full: return 0
        }
    }
}

/// Shape of the camera preview view.
enum PreviewShape: String, CaseIterable {
    case rectangle = "Rectangle"
    case rounded = "Rounded"
    case circle = "Circle"
    case ellipse = "Ellipse"
    case capsule = "Capsule"
}

/// A single Shape type that draws according to PreviewShape (for type-unified clipping).
struct PreviewShapeClip: Shape {
    var style: PreviewShape

    func path(in rect: CGRect) -> Path {
        let cornerRadius: CGFloat = 32
        switch style {
        case .rectangle:
            return Path(rect)
        case .rounded:
            return Path(roundedRect: rect, cornerRadius: cornerRadius)
        case .circle:
            let side = min(rect.width, rect.height)
            let origin = CGPoint(x: rect.midX - side / 2, y: rect.midY - side / 2)
            return Path(ellipseIn: CGRect(origin: origin, size: CGSize(width: side, height: side)))
        case .ellipse:
            return Path(ellipseIn: rect)
        case .capsule:
            return Path(roundedRect: rect, cornerSize: CGSize(width: rect.height / 2, height: rect.height / 2))
        }
    }
}
