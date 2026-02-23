//
//  CameraManager.swift
//  Glance
//
//  Created by Kavindu Dissanayake on 2026-02-23.
//

import AVFoundation
import Combine
import SwiftUI

/// Manages the camera capture session for live mirror preview only (no recording or photo capture).
final class CameraManager: NSObject, ObservableObject {

    // MARK: - Published Properties

    @Published var isGranted: Bool = false
    @Published var isSessionRunning = false
    @Published var availableCameras: [AVCaptureDevice] = []
    @Published var selectedCamera: AVCaptureDevice?
    /// When true, the preview is mirrored (e.g. for a "mirror" feel). Applied to the preview layer connection.
    @Published var isVideoMirrored: Bool = true

    // MARK: - Public

    let session = AVCaptureSession()

    // MARK: - Private

    private let sessionQueue = DispatchQueue(label: "com.glance.sessionQueue")
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    override init() {
        super.init()
        discoverCameras()
        setupBindings()
    }

    private func setupBindings() {
        $isGranted
            .receive(on: DispatchQueue.main)
            .sink { [weak self] granted in
                if granted {
                    self?.setupSession()
                } else {
                    self?.stopSession()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Authorization

    /// Call once (e.g. on appear) to check camera access and request if needed.
    func checkAuthorization() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isGranted = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.isGranted = granted
                }
            }
        case .denied, .restricted:
            isGranted = false
        @unknown default:
            isGranted = false
        }
    }

    // MARK: - Camera Discovery

    private func discoverCameras() {
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .external],
            mediaType: .video,
            position: .unspecified
        )
        availableCameras = discoverySession.devices
        if selectedCamera == nil {
            selectedCamera = availableCameras.first
        }
    }

    // MARK: - Session Setup

    /// Configures and starts the capture session for live preview only. Called when isGranted becomes true.
    func setupSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, self.isGranted, let camera = self.selectedCamera else { return }

            self.session.beginConfiguration()
            self.session.inputs.forEach { self.session.removeInput($0) }
            self.session.sessionPreset = .high

            guard let input = try? AVCaptureDeviceInput(device: camera) else {
                self.session.commitConfiguration()
                return
            }

            if self.session.canAddInput(input) {
                self.session.addInput(input)
            }

            self.session.commitConfiguration()
            self.session.startRunning()

            DispatchQueue.main.async {
                self.isSessionRunning = self.session.isRunning
            }
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.session.isRunning else { return }
            self.session.stopRunning()
            DispatchQueue.main.async {
                self.isSessionRunning = false
            }
        }
    }
}
