//
//  MirrorPopoverContent.swift
//  Glance
//
//  Created by Kavindu Dissanayake on 2026-02-23.
//

import AppKit
import SwiftUI
import AVFoundation

struct MirrorPopoverContent: View {
    var onClose: () -> Void

    @StateObject private var cameraManager = CameraManager()

    private let popoverWidth: CGFloat = 380
    private let popoverHeight: CGFloat = 300

    var body: some View {
        VStack(spacing: 0) {
            previewContent
                .frame(width: popoverWidth, height: popoverHeight - 44)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack {
                Toggle("Mirror", isOn: $cameraManager.isVideoMirrored)
                    .toggleStyle(.switch)
                Spacer()
                Button("Close", action: onClose)
                    .keyboardShortcut(.cancelAction)
                Button("Quit Glance") {
                    NSApplication.shared.terminate(nil)
                }
                .foregroundStyle(.red)
                .keyboardShortcut("q", modifiers: .command)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
        }
        .frame(width: popoverWidth, height: popoverHeight)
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
                    VStack(spacing: 8) {
                        Image(systemName: "video.slash")
                            .font(.system(size: 32))
                            .foregroundStyle(.gray)
                        Text("Camera access needed")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
        } else if cameraManager.isSessionRunning {
            CameraPreview(session: cameraManager.session, isVideoMirrored: cameraManager.isVideoMirrored)
        } else {
            Rectangle()
                .fill(.black)
                .overlay {
                    Text("Camera Not Available")
                        .foregroundStyle(.secondary)
                }
        }
    }
}

#Preview {
    MirrorPopoverContent(onClose: {})
}
