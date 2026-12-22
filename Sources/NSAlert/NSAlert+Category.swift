//
//  NSAlert+Category.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2024/12/24.
//

import Foundation
import AppKit

/// 弹窗的可选配置。按钮序号从 0 开始，未指定时沿用 AppKit 的快捷键。
public struct YLAlertOptions {

    /// 自定义图标
    public var icon: NSImage?
    /// 弹窗样式
    public var style: NSAlert.Style
    /// Esc 对应的按钮
    public var cancelButtonIndex: Int?
    /// Return 对应的按钮，与取消按钮相同时优先保留 Esc
    public var defaultButtonIndex: Int?
    /// 组装完成、展示之前调用一次
    public var configureHandler: ((NSAlert) -> Void)?

    // MARK: 初始化弹窗配置
    public init(icon: NSImage? = nil, style: NSAlert.Style = .warning,
                cancelButtonIndex: Int? = nil, defaultButtonIndex: Int? = nil,
                configureHandler: ((NSAlert) -> Void)? = nil) {
        self.icon = icon
        self.style = style
        self.cancelButtonIndex = cancelButtonIndex
        self.defaultButtonIndex = defaultButtonIndex
        self.configureHandler = configureHandler
    }

    // MARK: 将快捷键从原按钮移到指定按钮，忽略越界的序号
    @MainActor
    private func bind(_ key: String, to index: Int?, in buttons: [NSButton]) {
        guard let index, buttons.indices.contains(index) else { return }
        for button in buttons where button.keyEquivalent == key {
            button.keyEquivalent = ""
        }
        buttons[index].keyEquivalentModifierMask = []
        buttons[index].keyEquivalent = key
    }

    // MARK: 按钮和焦点就绪后再交给调用方调整
    @MainActor
    fileprivate func apply(to alert: NSAlert) {
        if let icon { alert.icon = icon }
        bind("\r", to: defaultButtonIndex, in: alert.buttons)
        bind("\u{1b}", to: cancelButtonIndex, in: alert.buttons)
        configureHandler?(alert)
    }
}

public extension NSAlert {

    // MARK: - 原有接口

    /// 显示alert
    /// - Parameters:
    ///   - modalWindow: 要展示的目标window
    ///   - title: 标题
    ///   - message: 显示内容
    ///   - accessoryView: 插入自定义的view
    ///   - initialFirstResponder: 默认聚焦的视图，省略时尝试聚焦可编辑的附件
    ///   - buttons: 按钮，最多3个，从右到左，或者从上到下
    ///   - handler: 回调，返回点击按钮的序号
    class func show(for modalWindow: NSWindow? = nil,
                    title: String, message: String? = nil,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    buttons: [String],
                    handler: @escaping (Int) -> Void) {
        let alert = makeAlert(title: title,
                              message: message,
                              accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder,
                              buttons: buttons)
        present(alert, for: modalWindow) { response in
            if let index = buttonIndex(for: response) {
                handler(index)
            }
        }
    }

    /// 显示alert
    /// - Parameters:
    ///   - modalWindow: 要展示的目标window
    ///   - title: 标题
    ///   - message: 显示内容
    ///   - accessoryView: 插入自定义的view
    ///   - initialFirstResponder: 默认聚焦的视图，省略时尝试聚焦可编辑的附件
    ///   - checkbox: 插入suppressionButton，复选框
    ///   - buttons: 按钮，最多3个，从右到左，或者从上到下
    ///   - handler: 回调，返回点击按钮的序号，复选框的状态
    class func show(for modalWindow: NSWindow? = nil,
                    title: String,
                    message: String?,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    checkbox: String,
                    buttons: [String],
                    handler: @escaping (Int, Bool) -> Void) {
        let alert = makeAlert(title: title,
                              message: message,
                              accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder,
                              checkbox: checkbox,
                              buttons: buttons)
        present(alert, for: modalWindow) { response in
            if let index = buttonIndex(for: response) {
                handler(index, alert.suppressionButton?.state == .on)
            }
        }
    }

    /// 显示alert
    /// - Parameters:
    ///   - title: 标题
    ///   - message: 显示内容
    ///   - accessoryView: 插入自定义的view
    ///   - initialFirstResponder: 默认聚焦的视图，省略时尝试聚焦可编辑的附件
    ///   - buttons: 按钮，最多3个，从右到左，或者从上到下
    /// - Returns: 按钮序号，其他响应返回 -1
    class func show(title: String,
                    message: String?,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    buttons: [String]) -> Int {
        let alert = makeAlert(title: title,
                              message: message,
                              accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder,
                              buttons: buttons)
        return buttonIndex(for: alert.runModal()) ?? -1
    }


    /// 显示alert
    /// - Parameters:
    ///   - title: 标题
    ///   - message: 显示内容
    ///   - accessoryView: 插入自定义的view
    ///   - initialFirstResponder: 默认聚焦的视图，省略时尝试聚焦可编辑的附件
    ///   - checkbox: 插入suppressionButton，复选框
    ///   - buttons: 按钮，最多3个，从右到左，或者从上到下
    /// - Returns: 按钮序号和复选框状态，其他响应的序号为 -1
    class func show(title: String,
                    message: String?,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    checkbox: String,
                    buttons: [String]) -> (Int, Bool) {
        let alert = makeAlert(title: title,
                              message: message,
                              accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder,
                              checkbox: checkbox,
                              buttons: buttons)
        let index = buttonIndex(for: alert.runModal()) ?? -1
        return (index, alert.suppressionButton?.state == .on)
    }

    // MARK: - 自定义弹窗

    /// 显示自定义弹窗。传入窗口时以 Sheet 展示，否则调用 runModal()。
    /// 按钮序号从 0 开始，非按钮响应也会回调一次，序号为 -1。
    class func show(for modalWindow: NSWindow? = nil,
                    title: String, message: String? = nil,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    buttons: [String], options: YLAlertOptions,
                    handler: @escaping (Int) -> Void) {
        let alert = makeAlert(title: title, message: message, accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder, buttons: buttons, options: options)
        present(alert, for: modalWindow) { response in
            handler(alert.responseIndex(response))
        }
    }

    /// 显示带复选框的自定义弹窗。非按钮响应返回 -1 和当前勾选状态。
    class func show(for modalWindow: NSWindow? = nil,
                    title: String, message: String? = nil,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    checkbox: String, buttons: [String], options: YLAlertOptions,
                    handler: @escaping (Int, Bool) -> Void) {
        let alert = makeAlert(title: title, message: message, accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder, checkbox: checkbox,
                              buttons: buttons, options: options)
        present(alert, for: modalWindow) { response in
            handler(alert.responseIndex(response), alert.suppressionButton?.state == .on)
        }
    }

    /// 同步显示自定义弹窗，非按钮响应返回 -1。
    class func show(title: String, message: String? = nil,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    buttons: [String], options: YLAlertOptions) -> Int {
        let alert = makeAlert(title: title, message: message, accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder, buttons: buttons, options: options)
        return alert.responseIndex(alert.runModal())
    }

    /// 同步显示带复选框的自定义弹窗，返回按钮序号和勾选状态。
    class func show(title: String, message: String? = nil,
                    accessoryView: NSView? = nil,
                    initialFirstResponder: NSView? = nil,
                    checkbox: String, buttons: [String], options: YLAlertOptions) -> (Int, Bool) {
        let alert = makeAlert(title: title, message: message, accessoryView: accessoryView,
                              initialFirstResponder: initialFirstResponder, checkbox: checkbox,
                              buttons: buttons, options: options)
        let index = alert.responseIndex(alert.runModal())
        return (index, alert.suppressionButton?.state == .on)
    }

    // MARK: 展示系统错误，保留原始错误说明、恢复选项和系统响应
    class func showError(_ error: Error, for modalWindow: NSWindow? = nil,
                         handler: ((NSApplication.ModalResponse) -> Void)? = nil) {
        present(NSAlert(error: error), for: modalWindow) { response in
            handler?(response)
        }
    }

    // MARK: 新接口按实际按钮数量映射响应，不把窗口关闭当成某个按钮
    internal func responseIndex(_ response: NSApplication.ModalResponse) -> Int {
        let first = NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
        guard response.rawValue >= first else { return -1 }
        let index = response.rawValue - first
        return buttons.indices.contains(index) ? index : -1
    }

    // MARK: 组装弹窗并设置初始焦点
    internal static func makeAlert(title: String,
                                  message: String?,
                                  accessoryView: NSView?,
                                  initialFirstResponder: NSView?,
                                  checkbox: String? = nil,
                                  buttons: [String],
                                  options: YLAlertOptions? = nil) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = title
        alert.alertStyle = options?.style ?? .warning
        if let message {
            alert.informativeText = message
        }
        alert.accessoryView = accessoryView
        if let checkbox {
            alert.showsSuppressionButton = true
            alert.suppressionButton?.title = checkbox
        }
        for button in buttons {
            alert.addButton(withTitle: button)
        }
        if let initialFirstResponder {
            alert.window.initialFirstResponder = initialFirstResponder
        } else if let input = accessoryView as? NSTextField, input.isEnabled, input.isEditable {
            alert.window.initialFirstResponder = input
        } else if let input = accessoryView as? NSTextView, input.isEditable {
            alert.window.initialFirstResponder = input
        } else if let scroll = accessoryView as? NSScrollView,
                  let textView = scroll.documentView as? NSTextView,
                  textView.isEditable {
            alert.window.initialFirstResponder = textView
        }
        options?.apply(to: alert)
        return alert
    }

    // MARK: 根据是否传入窗口选择展示方式
    private static func present(_ alert: NSAlert,
                                for modalWindow: NSWindow?,
                                completion: @escaping (NSApplication.ModalResponse) -> Void) {
        if let modalWindow {
            alert.beginSheetModal(for: modalWindow, completionHandler: completion)
        } else {
            completion(alert.runModal())
        }
    }

    // MARK: 将系统响应转换为从零开始的按钮序号
    private static func buttonIndex(for response: NSApplication.ModalResponse) -> Int? {
        switch response {
        case .alertFirstButtonReturn: return 0
        case .alertSecondButtonReturn: return 1
        case .alertThirdButtonReturn: return 2
        default: return nil
        }
    }
}
