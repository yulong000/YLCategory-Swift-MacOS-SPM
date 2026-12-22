//
//  YLShortcutTests.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2026/12/22.
//

import AppKit
import Carbon
import Testing
@testable import YLShortcutView

@MainActor
@Suite(.serialized)
struct YLShortcutTests {

    // MARK: 旧项目直接引用注册方法时仍匹配双参数版本
    @Test func registrationCompatibility() {
        let register = YLShortcutManager.shared.register
        let _: (YLShortcut, @escaping () -> Void) -> Bool = register
        let _ = YLShortcutManager.shared.register(_:exclusive:action:)
    }

    // MARK: 功能键录制不带系统 Fn 标记，已有快捷键的序列化保持不变
    @Test func functionKeys() {
        let codes = [
            kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10,
            kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20
        ]
        for (index, code) in codes.enumerated() {
            let key = YLShortcut(recordingKeyCode: UInt16(code), modifierFlags: .function)
            #expect(key.modifierFlags.isEmpty)
            #expect(key.keyCodeString == "F\(index + 1)")
            #expect(key.keyCodeStringForKeyEquivalent == key.keyCodeString)
            #expect(YLShortcutManager.shared.valid(key))
        }
        let saved = YLShortcut(keyCode: UInt16(kVK_F4), modifierFlags: [.function, .command])
        #expect(saved.modifierFlags.contains(.function))
        #expect(YLShortcut(json: saved.toJson()) == saved)
        let arrow = YLShortcut(recordingKeyCode: UInt16(kVK_LeftArrow), modifierFlags: [.function, .command])
        #expect(arrow.modifierFlags == saved.modifierFlags)
    }

    // MARK: 只恢复本次录制暂停的监听
    @Test func recordingPause() {
        let manager = YLShortcutManager.shared
        let key = YLShortcut(keyCode: UInt16(kVK_F4), modifierFlags: [])
        let other = YLShortcut(keyCode: UInt16(kVK_F8), modifierFlags: [])
        let view = YLShortcutView()
        view.shortcut = key
        manager.pauseMonitor(other)
        defer {
            manager.continueMonitor([key, other])
        }

        view.beginEdit(view.shortcutBtn)
        #expect(view.shortcutBtn.title == "F4")
        #expect(manager.isMonitorPaused(key))
        view.recoverShortcut()
        #expect(!manager.isMonitorPaused(key))
        #expect(manager.isMonitorPaused(other))

        manager.pauseMonitor(key)
        view.beginEdit(view.shortcutBtn)
        view.recoverShortcut()
        #expect(manager.isMonitorPaused(key))
        #expect(view.monitorArr.isEmpty)
    }

    // MARK: 默认按钮、恢复回调和玻璃外观切换
    @Test func recorderAppearance() throws {
        let view = YLShortcutView(frame: NSRect(x: 0, y: 0, width: 160, height: 24))
        let key = YLShortcut(keyCode: UInt16(kVK_Space), modifierFlags: [.control, .shift])
        #expect(view.recorderAppearance == .standard)
        #expect(view.unregistersPreviousShortcut)
        #expect(view.isRecorderBordered)
        #expect(view.shortcutBtn.isBordered)
        #expect(view.recoverBtn.isHidden)
        var changes: [YLShortcut?] = []
        view.changedHandler = { _, value in
            changes.append(value)
        }
        view.configureDefaultRestoration(key, title: "Restore")
        view.layoutSubtreeIfNeeded()
        #expect(!view.recoverBtn.isHidden)
        #expect(view.clearBtn.isHidden)
        #expect(view.recoverBtn.frame.maxX == view.bounds.maxX - 3)
        view.recoverBtn.performClick(nil)
        #expect(view.shortcut == key)
        #expect(view.shortcutBtn.title == "⌃⇧Space")
        #expect(view.recoverBtn.isHidden)
        view.unregistersPreviousShortcut = false
        view.clearShortcut()
        #expect(changes == [key, nil])
        #expect(view.shortcutBtn.title == YLShortcutManager.shared.config.titleForEmpty)

        view.beginEdit(view.shortcutBtn)
        view.recorderAppearance = .liquidGlass
        view.layoutSubtreeIfNeeded()
#if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            let glass = try #require(view.subviews.compactMap { $0 as? NSGlassEffectView }.first)
            #expect(glass.contentView === view.shortcutBtn)
            #expect(!view.shortcutBtn.isBordered)
            #expect(glass.cornerRadius == 12)
            #expect(glass.frame == view.bounds)
            let title = view.shortcutBtn.attributedTitle
            #expect(title.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? NSColor == .controlAccentColor)
        } else {
            #expect(view.shortcutBtn.isBordered)
        }
#endif
        view.recorderAppearance = .standard
        view.layoutSubtreeIfNeeded()
        #expect(view.shortcutBtn.isBordered)
        #expect(view.shortcutBtn.superview === view)
        #expect(view.recording)
        view.recoverShortcut()
        #expect(changes.count == 2)

        // 旧项目给录制器单独套底板时仍可关闭按钮边框。
        view.isRecorderBordered = false
        view.layoutSubtreeIfNeeded()
        #expect(!view.shortcutBtn.isBordered)
        #expect(view.shortcutBtn.frame == view.bounds)
        view.recorderAppearance = .liquidGlass
        view.recorderAppearance = .standard
        #expect(!view.shortcutBtn.isBordered)
    }

    // MARK: 两种外观在窄框内都要给按钮留出空间，加宽后恢复完整标题
    @Test func recorderTitleLayout() throws {
        for style in [YLShortcutAppearance.standard, .liquidGlass] {
            let view = YLShortcutView(frame: NSRect(x: 0, y: 0, width: 120, height: 30))
            view.recorderAppearance = style
            let key = YLShortcut(keyCode: UInt16(kVK_Space), modifierFlags: [.command, .control, .shift, .option])
            view.configureDefaultRestoration(key, title: "Restore")
            view.layoutSubtreeIfNeeded()
            let button = view.shortcutBtn
            let cell = try #require(button.cell as? YLShortcutButtonCell)
            let idle = button.convert(cell.titleRect(forBounds: button.bounds), to: view)
            #expect(idle.maxX < view.recoverBtn.frame.minX)
            let size = view.intrinsicContentSize
            button.performClick(nil)
            defer {
                view.recoverShortcut()
            }
            view.layoutSubtreeIfNeeded()
            #expect(view.recording)
            #expect(view.intrinsicContentSize == size)
            let editing = button.convert(cell.titleRect(forBounds: button.bounds), to: view)
            #expect(editing.width < idle.width)
            #expect(editing.maxX < view.recoverBtn.frame.minX)
            #expect(view.recoverBtn.frame.maxX <= view.clearBtn.frame.minX)
            #expect(cell.displayTitle(button.attributedTitle, width: editing.width).size().width <= editing.width)
            #expect(button.toolTip == button.title)

            view.setFrameSize(size)
            view.layoutSubtreeIfNeeded()
            #expect(cell.titleArea.width >= button.attributedTitle.size().width)
            #expect(cell.displayTitle(button.attributedTitle, width: cell.titleArea.width).string == button.title)
            view.setFrameSize(NSSize(width: 120, height: 30))
            view.shortcut = key
            view.layoutSubtreeIfNeeded()
            #expect(cell.displayTitle(button.attributedTitle, width: cell.titleArea.width).string == "⌃⌥⇧⌘␣")
            #expect(button.title == "⌃⌥⇧⌘Space")
            #expect(view.shortcut == key)
        }
    }

    // MARK: 自定义长提示保留原文，理想尺寸包含字体宽度和操作区域
    @Test func customRecorderSize() throws {
        let view = YLShortcutView(frame: NSRect(x: 0, y: 0, width: 120, height: 36))
        let config = YLShortcutConfig()
        config.titleFont = NSFont.systemFont(ofSize: 15)
        config.titleForEmpty = "Choose a shortcut for this operation"
        config.titleForEmptyAndEditing = "Press a new keyboard shortcut for this operation"
        view.config = config
        view.layoutSubtreeIfNeeded()
        let button = view.shortcutBtn
        let cell = try #require(button.cell as? YLShortcutButtonCell)
        #expect(button.toolTip == config.titleForEmpty)
        #expect(button.frame.height == button.intrinsicContentSize.height)
        #expect(button.frame.midY == view.bounds.midY)
        view.beginEdit(button)
        defer {
            view.recoverShortcut()
        }
        view.layoutSubtreeIfNeeded()
        #expect(cell.compactTitle == nil)
        #expect(button.toolTip == config.titleForEmptyAndEditing)
        view.setFrameSize(view.intrinsicContentSize)
        view.layoutSubtreeIfNeeded()
        #expect(cell.titleArea.width >= button.attributedTitle.size().width)
        #expect(button.title == config.titleForEmptyAndEditing)
    }
}
