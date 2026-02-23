//
//  AppDelegate.swift
//  Glance
//
//  Created by Kavindu Dissanayake on 2026-02-23.
//

import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {

    private var statusItem: NSStatusItem?
    private var popover: NSPopover?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusBarItem()
    }

    private func setupStatusBarItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        guard let button = statusItem?.button else { return }

        button.image = NSImage(systemSymbolName: "camera.viewfinder", accessibilityDescription: "Glance")
        button.image?.isTemplate = true
        button.action = #selector(togglePopover)
        button.target = self

        popover = NSPopover()
        popover?.contentSize = NSSize(width: 380, height: 300)
        popover?.behavior = .transient
        popover?.animates = true
        popover?.delegate = self
        popover?.contentViewController = NSHostingController(
            rootView: MirrorPopoverContent(onClose: { [weak self] in
                self?.popover?.performClose(nil)
            })
        )
    }

    @objc private func togglePopover() {
        guard let button = statusItem?.button, let popover = popover else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}
