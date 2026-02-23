//
//  ContentView.swift
//  Glance
//
//  Created by Kavindu Dissanayake on 2026-02-23.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    @StateObject private var cameraManager = CameraManager()
    @State private var previewShape: PreviewShape = .rounded
    @State private var previewSize: PreviewSize = .medium

    var body: some View {
        VStack(spacing: 0) {
            previewContent
                .modifier(PreviewFrameModifier(previewSize: previewSize))
                .clipped()
                .clipShape(PreviewShapeClip(style: previewShape))
                .overlay(shapeOverlay)

            HStack(spacing: 16) {
                if cameraManager.availableCameras.count > 1 {
                    Picker("Camera", selection: $cameraManager.selectedCamera) {
                        ForEach(cameraManager.availableCameras, id: \.uniqueID) { camera in
                            Text(camera.localizedName).tag(camera as AVCaptureDevice?)
                        }
                    }
                    .fixedSize()
                    .onChange(of: cameraManager.selectedCamera) { _, _ in
                        cameraManager.setupSession()
                    }
                }

                Picker("View shape", selection: $previewShape) {
                    ForEach(PreviewShape.allCases, id: \.self) { shape in
                        Text(shape.rawValue).tag(shape)
                    }
                }
                .fixedSize()

                Picker("Size", selection: $previewSize) {
                    ForEach(PreviewSize.allCases, id: \.self) { size in
                        Text(size.rawValue).tag(size)
                    }
                }
                .fixedSize()

                Toggle("Mirror", isOn: $cameraManager.isVideoMirrored)
                    .toggleStyle(.switch)
                    .fixedSize(horizontal: true, vertical: false)

                Spacer()
            }
            .padding()
            .background(.ultraThinMaterial)
        }
        .frame(minWidth: 800, minHeight: 600)
        .onAppear {
            cameraManager.checkAuthorization()
        }
    }

    @ViewBuilder
    private var previewContent: some View {
        if !cameraManager.isGranted {
            Rectangle()
                .fill(.black)
                .overlay {
                    VStack(spacing: 12) {
                        Image(systemName: "video.slash")
                            .font(.system(size: 48))
                            .foregroundStyle(.gray)
                        Text("Camera access is needed for the mirror.")
                            .foregroundStyle(.secondary)
                        Text("Enable it in System Settings → Privacy & Security → Camera.")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
        } else if cameraManager.isSessionRunning {
            CameraPreview(session: cameraManager.session, isVideoMirrored: cameraManager.isVideoMirrored)
        } else {
            Rectangle()
                .fill(.black)
                .overlay {
                    VStack(spacing: 12) {
                        Image(systemName: "video.slash")
                            .font(.system(size: 48))
                            .foregroundStyle(.gray)
                        Text("Camera Not Available")
                            .foregroundStyle(.secondary)
                    }
                }
        }
    }

    @ViewBuilder
    private var shapeOverlay: some View {
        PreviewShapeClip(style: previewShape)
            .stroke(.quaternary, lineWidth: 1)
            .allowsHitTesting(false)
    }
}

// MARK: - Preview frame (fixed size vs full screen)

private struct PreviewFrameModifier: ViewModifier {
    let previewSize: PreviewSize

    func body(content: Content) -> some View {
        if previewSize.isFullScreen {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .aspectRatio(4/3, contentMode: .fill)
                .layoutPriority(1)
        } else {
            content
                .frame(width: previewSize.width, height: previewSize.height)
                .aspectRatio(4/3, contentMode: .fit)
        }
    }
}

#Preview {
    ContentView()
}
