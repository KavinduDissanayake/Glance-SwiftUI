//
//  CameraPreview.swift
//  Glance
//
//  Created by Kavindu Dissanayake on 2026-02-23.
//

import SwiftUI
import AVFoundation

struct CameraPreview: NSViewRepresentable {
    let session: AVCaptureSession
    var isVideoMirrored: Bool = true

    func makeNSView(context: Context) -> NSView {
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        let view = NSView()

        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        previewLayer.connection?.automaticallyAdjustsVideoMirroring = false
        previewLayer.connection?.isVideoMirrored = isVideoMirrored
        view.layer = previewLayer
        view.wantsLayer = true
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        guard let previewLayer = nsView.layer as? AVCaptureVideoPreviewLayer else { return }
        previewLayer.frame = nsView.bounds
        previewLayer.connection?.isVideoMirrored = isVideoMirrored
    }
}
