// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit

/// Window peek while the switcher is open: everything behind the switcher
/// dims and the highlighted window is drawn at its real place and size, the
/// way Windows previews a window during Alt-Tab.
///
/// Nothing is raised, moved or activated. Other apps' windows cannot be made
/// transparent from outside their process, so the dimming is an overlay of our
/// own and the window is a fresh full-resolution capture laid on top of it.
final class SwitcherPeek {
    static let shared = SwitcherPeek()

    private var panel: NSPanel?
    private let imageView = NSImageView()
    private var shownWindowID: CGWindowID?
    private var captureTask: Task<Void, Never>?

    private init() {}

    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: DefaultsKey.switcherLivePeek)
    }

    /// Shows `item` peeked, or clears the peek when the item has nothing to
    /// show in place (an app without a window, a minimized window, a window on
    /// another Space).
    func show(_ item: SwitcherItem?, below switcherLevel: NSWindow.Level) {
        guard Self.isEnabled, Permissions.shared.screenRecording,
              let item, let windowID = item.windowID,
              !item.isMinimized, !item.isAppHidden, !item.isOnHiddenSpace,
              item.frame.width > 1, item.frame.height > 1 else {
            hide()
            return
        }
        guard windowID != shownWindowID else { return }
        shownWindowID = windowID
        let panel = ensurePanel(level: switcherLevel)
        imageView.frame = Self.appKitRect(forWindowServerRect: item.frame, in: panel.frame)
        if let cached = WindowPreviewProvider.shared.cachedPreview(for: windowID) {
            imageView.image = NSImage(cgImage: cached, size: imageView.frame.size)
        } else {
            imageView.image = nil
        }
        panel.orderFrontRegardless()

        captureTask?.cancel()
        captureTask = Task { [weak self] in
            let image = await WindowPreviewProvider.captureViaWindowServer(windowID)
            guard !Task.isCancelled, let image else { return }
            DispatchQueue.main.async {
                guard let self, self.shownWindowID == windowID else { return }
                self.imageView.image = NSImage(cgImage: image, size: self.imageView.frame.size)
            }
        }
    }

    func hide() {
        captureTask?.cancel()
        captureTask = nil
        shownWindowID = nil
        imageView.image = nil
        panel?.orderOut(nil)
    }

    private func ensurePanel(level switcherLevel: NSWindow.Level) -> NSPanel {
        let union = NSScreen.screens.reduce(CGRect.null) { $0.union($1.frame) }
        if let panel {
            if panel.frame != union { panel.setFrame(union, display: false) }
            return panel
        }
        let panel = NSPanel(contentRect: union, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.level = NSWindow.Level(rawValue: switcherLevel.rawValue - 1)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.animationBehavior = .none
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        let content = NSView(frame: CGRect(origin: .zero, size: union.size))
        content.wantsLayer = true
        content.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.55).cgColor
        imageView.imageScaling = .scaleAxesIndependently
        imageView.wantsLayer = true
        imageView.layer?.shadowColor = NSColor.black.cgColor
        imageView.layer?.shadowOpacity = 0.5
        imageView.layer?.shadowRadius = 24
        content.addSubview(imageView)
        panel.contentView = content
        self.panel = panel
        return panel
    }

    /// Window-server rects are top-left based on the primary display; AppKit
    /// is bottom-left. Returns the rect inside the overlay's content view.
    static func appKitRect(forWindowServerRect rect: CGRect, in overlay: CGRect) -> CGRect {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? overlay.height
        let global = CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
        return global.offsetBy(dx: -overlay.minX, dy: -overlay.minY)
    }
}
