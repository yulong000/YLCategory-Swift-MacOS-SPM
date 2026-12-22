//
//  YLAppKitExtensionTests.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2026/12/22.
//

import AppKit
import Testing
@testable import NSAlert
import NSImage
import NSOpenPanel
import NSSavePanel

@MainActor
@Suite(.serialized)
struct YLAppKitExtensionTests {

    // MARK: 原有方法引用仍使用相同的参数标签
    @Test func originalSignatures() {
        let _ = NSAlert.show(for:title:message:accessoryView:initialFirstResponder:buttons:handler:)
        let _ = NSAlert.show(for:title:message:accessoryView:initialFirstResponder:checkbox:buttons:handler:)
        let _ = NSAlert.show(title:message:accessoryView:initialFirstResponder:buttons:)
        let _ = NSAlert.show(title:message:accessoryView:initialFirstResponder:checkbox:buttons:)
        let _ = NSOpenPanel.open(title:message:prompt:directoryURL:canChooseFiles:canChooseDirectories:allowsMultipleSelection:canCreateDirectories:allowedFileTypes:accessoryView:identifier:)
        let _ = NSOpenPanel.open(for:title:message:prompt:directoryURL:canChooseFiles:canChooseDirectories:allowsMultipleSelection:canCreateDirectories:allowedFileTypes:accessoryView:identifier:handler:)
        let _ = NSSavePanel.save(title:message:prompt:nameFieldLabel:directoryURL:nameFieldStringValue:canCreateDirectories:canSelectHiddenExtension:showsHiddenFiles:isExtensionHidden:accessoryView:identifier:)
        let _ = NSSavePanel.save(for:title:message:prompt:nameFieldLabel:directoryURL:nameFieldStringValue:canCreateDirectories:canSelectHiddenExtension:showsHiddenFiles:isExtensionHidden:accessoryView:identifier:handler:)
        let _: (NSSize) -> NSImage = NSImage().resize
    }

    // MARK: 只组装弹窗，避免测试期间等待用户关闭
    @Test func alertOptions() {
        _ = NSApplication.shared
        let field = NSTextField(string: "")
        let icon = NSImage(size: NSSize(width: 16, height: 16))
        var configured = 0
        let options = YLAlertOptions(icon: icon, style: .informational, cancelButtonIndex: 1, defaultButtonIndex: 2) { alert in
            configured += 1
            #expect(alert.buttons.count == 3)
            #expect(alert.window.initialFirstResponder === field)
            #expect(alert.alertStyle == .informational)
            #expect(alert.icon === icon)
            alert.informativeText = "Updated"
        }
        let alert = NSAlert.makeAlert(title: "Test", message: nil, accessoryView: field,
                                      initialFirstResponder: nil, checkbox: "Remember",
                                      buttons: ["First", "Second", "Third"], options: options)
        #expect(configured == 1)
        #expect(alert.informativeText == "Updated")
        #expect(alert.suppressionButton?.title == "Remember")
        #expect(alert.buttons.map(\.keyEquivalent) == ["", "\u{1b}", "\r"])
        #expect(alert.responseIndex(.alertFirstButtonReturn) == 0)
        #expect(alert.responseIndex(.alertSecondButtonReturn) == 1)
        #expect(alert.responseIndex(.alertThirdButtonReturn) == 2)
        #expect(alert.responseIndex(.cancel) == -1)
        #expect(alert.responseIndex(.abort) == -1)
    }

    // MARK: 无效序号保持默认按键，同一按钮冲突时优先取消
    @Test func alertKeyBounds() {
        _ = NSApplication.shared
        let titles = ["First", "Second"]
        let standard = NSAlert.makeAlert(title: "Test", message: nil, accessoryView: nil,
                                         initialFirstResponder: nil, buttons: titles)
        let invalid = NSAlert.makeAlert(title: "Test", message: nil, accessoryView: nil,
                                        initialFirstResponder: nil, buttons: titles,
                                        options: .init(cancelButtonIndex: -1, defaultButtonIndex: titles.count))
        #expect(invalid.alertStyle == .warning)
        #expect(invalid.buttons.map(\.keyEquivalent) == standard.buttons.map(\.keyEquivalent))
        #expect(invalid.responseIndex(.alertThirdButtonReturn) == -1)
        let conflict = NSAlert.makeAlert(title: "Test", message: nil, accessoryView: nil,
                                         initialFirstResponder: nil, buttons: titles,
                                         options: .init(cancelButtonIndex: 1, defaultButtonIndex: 1))
        #expect(conflict.buttons[1].keyEquivalent == "\u{1b}")
    }

    // MARK: 修改显示尺寸应保留模板、原始尺寸及两套像素表示
    @Test func displaySize() throws {
        let size = NSSize(width: 32, height: 16)
        let source = NSImage(size: size)
        for scale in [1, 2] {
            let rep = try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 32 * scale,
                                                   pixelsHigh: 16 * scale, bitsPerSample: 8, samplesPerPixel: 4,
                                                   hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                                                   bytesPerRow: 0, bitsPerPixel: 0))
            rep.size = size
            source.addRepresentation(rep)
        }
        source.isTemplate = true
        let result = source.sized(to: NSSize(width: 16, height: 16))
        #expect(source !== result)
        #expect(source.size == size)
        #expect(result.size == NSSize(width: 16, height: 16))
        #expect(result.isTemplate)
        #expect(result.representations.map(\.pixelsWide).sorted() == [32, 64])
        #expect(source.sized(width: 14).size == NSSize(width: 14, height: 7))
        #expect(source.sized(height: 6).size == NSSize(width: 12, height: 6))
        for dimension: CGFloat in [0, -1, .infinity, .nan] {
            #expect(source.sized(width: dimension).size == size)
            #expect(source.sized(height: dimension).size == size)
        }
    }
}
