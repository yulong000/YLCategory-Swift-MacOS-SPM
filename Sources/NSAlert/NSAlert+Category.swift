//
//  NSAlert+Category.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2024/12/24.
//

import Foundation
import AppKit

public extension NSAlert {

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
    /// - Returns: 按钮序号和复选框状态，其他响应的序号为 -1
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

    // MARK: 组装弹窗并设置初始焦点
    private static func makeAlert(title: String,
                                  message: String?,
                                  accessoryView: NSView?,
                                  initialFirstResponder: NSView?,
                                  checkbox: String? = nil,
                                  buttons: [String]) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = title
        alert.alertStyle = .warning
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
