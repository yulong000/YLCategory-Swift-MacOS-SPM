//
//  NSOpenPanel+Category.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2025/8/6.
//

import AppKit
import UniformTypeIdentifiers

public extension NSOpenPanel {

    /// 选择文件（夹）路径
    /// - Parameters:
    ///   - modalWindow: 要显示到的window
    ///   - title: 标题
    ///   - message: 显示的信息
    ///   - prompt: 选择按钮
    ///   - directoryURL: 目标路径
    ///   - canChooseFiles: 是否可以选择文件
    ///   - canChooseDirectories: 是否可以选择文件夹
    ///   - allowsMultipleSelection: 是否可以多选
    ///   - canCreateDirectories: 是否可以创建文件夹
    ///   - allowedFileTypes: 允许的文件类型
    ///   - accessoryView: 自定义显示的view
    ///   - identifier: 标识符
    ///   - handler: 异步回调
    /// - Returns: 返回 openPanel
    @discardableResult
    class func open(for modalWindow: NSWindow? = nil,
                    title: String?,
                    message: String?,
                    prompt: String? = nil,
                    directoryURL: URL? = nil,
                    canChooseFiles: Bool,
                    canChooseDirectories: Bool,
                    allowsMultipleSelection: Bool = false,
                    canCreateDirectories: Bool = true,
                    allowedFileTypes: [String]? = nil,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    handler: @escaping ((NSApplication.ModalResponse, [URL]?)) -> Void) -> NSOpenPanel {
        let panel = makeOpenPanel(title: title, message: message, prompt: prompt,
                                  directoryURL: directoryURL, canChooseFiles: canChooseFiles,
                                  canChooseDirectories: canChooseDirectories,
                                  allowsMultipleSelection: allowsMultipleSelection,
                                  canCreateDirectories: canCreateDirectories, allowedFileTypes: allowedFileTypes,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.beginSelection(for: modalWindow, handler: handler)
        return panel
    }

    /// 选择文件（夹）路径
    /// - Parameters:
    ///   - title: 标题
    ///   - message: 显示的信息
    ///   - prompt: 选择按钮
    ///   - directoryURL: 目标路径
    ///   - canChooseFiles: 是否可以选择文件
    ///   - canChooseDirectories: 是否可以选择文件夹
    ///   - allowsMultipleSelection: 是否可以多选
    ///   - canCreateDirectories: 是否可以创建文件夹
    ///   - allowedFileTypes: 允许的文件类型
    ///   - accessoryView: 自定义显示的view
    ///   - identifier: 标识符
    /// - Returns: 返回选择的结果
    @discardableResult
    class func open(title: String? = nil,
                    message: String?,
                    prompt: String? = nil,
                    directoryURL: URL? = nil,
                    canChooseFiles: Bool,
                    canChooseDirectories: Bool,
                    allowsMultipleSelection: Bool = false,
                    canCreateDirectories: Bool = true,
                    allowedFileTypes: [String]? = nil,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil) -> (NSApplication.ModalResponse, [URL]?) {
        let panel = makeOpenPanel(title: title, message: message, prompt: prompt,
                                  directoryURL: directoryURL, canChooseFiles: canChooseFiles,
                                  canChooseDirectories: canChooseDirectories,
                                  allowsMultipleSelection: allowsMultipleSelection,
                                  canCreateDirectories: canCreateDirectories, allowedFileTypes: allowedFileTypes,
                                  accessoryView: accessoryView, identifier: identifier)
        return panel.runSelection()
    }

    /// 异步选择文件或目录，支持自定义面板。
    /// configureHandler 在所有参数设置完成后、展示前调用一次。
    @discardableResult
    class func open(for modalWindow: NSWindow? = nil,
                    title: String?,
                    message: String?,
                    prompt: String? = nil,
                    directoryURL: URL? = nil,
                    canChooseFiles: Bool,
                    canChooseDirectories: Bool,
                    allowsMultipleSelection: Bool = false,
                    canCreateDirectories: Bool = true,
                    allowedFileTypes: [String]? = nil,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    configureHandler: ((NSOpenPanel) -> Void)?,
                    handler: @escaping ((NSApplication.ModalResponse, [URL]?)) -> Void) -> NSOpenPanel {
        let panel = makeOpenPanel(title: title, message: message, prompt: prompt,
                                  directoryURL: directoryURL, canChooseFiles: canChooseFiles,
                                  canChooseDirectories: canChooseDirectories,
                                  allowsMultipleSelection: allowsMultipleSelection,
                                  canCreateDirectories: canCreateDirectories, allowedFileTypes: allowedFileTypes,
                                  accessoryView: accessoryView, identifier: identifier)
        configureHandler?(panel)
        panel.beginSelection(for: modalWindow, handler: handler)
        return panel
    }

    /// 同步选择文件或目录。配置参数放在必填参数之前，避免匹配旧异步调用的尾随闭包。
    /// configureHandler 在所有参数设置完成后、展示前调用一次。
    @discardableResult
    class func open(title: String? = nil,
                    message: String?,
                    prompt: String? = nil,
                    directoryURL: URL? = nil,
                    configureHandler: ((NSOpenPanel) -> Void)?,
                    canChooseFiles: Bool,
                    canChooseDirectories: Bool,
                    allowsMultipleSelection: Bool = false,
                    canCreateDirectories: Bool = true,
                    allowedFileTypes: [String]? = nil,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil) -> (NSApplication.ModalResponse, [URL]?) {
        let panel = makeOpenPanel(title: title, message: message, prompt: prompt,
                                  directoryURL: directoryURL, canChooseFiles: canChooseFiles,
                                  canChooseDirectories: canChooseDirectories,
                                  allowsMultipleSelection: allowsMultipleSelection,
                                  canCreateDirectories: canCreateDirectories, allowedFileTypes: allowedFileTypes,
                                  accessoryView: accessoryView, identifier: identifier)
        configureHandler?(panel)
        return panel.runSelection()
    }

    /// 异步选择文件，使用 UTType 限定类型。空数组表示不限制类型。
    /// configureHandler 在所有参数设置完成后、展示前调用一次。
    @available(macOS 11.0, *)
    @discardableResult
    class func open(for modalWindow: NSWindow? = nil,
                    title: String?,
                    message: String?,
                    prompt: String? = nil,
                    directoryURL: URL? = nil,
                    canChooseFiles: Bool,
                    canChooseDirectories: Bool,
                    allowsMultipleSelection: Bool = false,
                    canCreateDirectories: Bool = true,
                    allowedContentTypes: [UTType],
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    configureHandler: ((NSOpenPanel) -> Void)? = nil,
                    handler: @escaping ((NSApplication.ModalResponse, [URL]?)) -> Void) -> NSOpenPanel {
        let panel = makeOpenPanel(title: title, message: message, prompt: prompt,
                                  directoryURL: directoryURL, canChooseFiles: canChooseFiles,
                                  canChooseDirectories: canChooseDirectories,
                                  allowsMultipleSelection: allowsMultipleSelection,
                                  canCreateDirectories: canCreateDirectories,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.allowedContentTypes = allowedContentTypes
        configureHandler?(panel)
        panel.beginSelection(for: modalWindow, handler: handler)
        return panel
    }

    /// 同步选择文件，使用 UTType 限定类型。空数组表示不限制类型。
    /// configureHandler 在所有参数设置完成后、展示前调用一次。
    @available(macOS 11.0, *)
    @discardableResult
    class func open(title: String? = nil,
                    message: String?,
                    prompt: String? = nil,
                    directoryURL: URL? = nil,
                    configureHandler: ((NSOpenPanel) -> Void)? = nil,
                    canChooseFiles: Bool,
                    canChooseDirectories: Bool,
                    allowsMultipleSelection: Bool = false,
                    canCreateDirectories: Bool = true,
                    allowedContentTypes: [UTType],
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil) -> (NSApplication.ModalResponse, [URL]?) {
        let panel = makeOpenPanel(title: title, message: message, prompt: prompt,
                                  directoryURL: directoryURL, canChooseFiles: canChooseFiles,
                                  canChooseDirectories: canChooseDirectories,
                                  allowsMultipleSelection: allowsMultipleSelection,
                                  canCreateDirectories: canCreateDirectories,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.allowedContentTypes = allowedContentTypes
        configureHandler?(panel)
        return panel.runSelection()
    }

    // MARK: 统一配置同步和异步打开面板
    private class func makeOpenPanel(title: String?,
                                     message: String?,
                                     prompt: String?,
                                     directoryURL: URL?,
                                     canChooseFiles: Bool,
                                     canChooseDirectories: Bool,
                                     allowsMultipleSelection: Bool,
                                     canCreateDirectories: Bool,
                                     allowedFileTypes: [String]? = nil,
                                     accessoryView: NSView?,
                                     identifier: NSUserInterfaceItemIdentifier?) -> NSOpenPanel {
        let openPanel = NSOpenPanel()
        if let title = title { openPanel.title = title }
        if let message = message { openPanel.message = message }
        if let prompt = prompt { openPanel.prompt = prompt }
        openPanel.directoryURL = directoryURL
        openPanel.canChooseFiles = canChooseFiles
        openPanel.canChooseDirectories = canChooseDirectories
        openPanel.allowsMultipleSelection = allowsMultipleSelection
        openPanel.canCreateDirectories = canCreateDirectories
        // 保留旧接口对扩展名和 UTI 的系统解析规则，避免传入空数组。
        if let allowedFileTypes, !allowedFileTypes.isEmpty {
            openPanel.allowedFileTypes = allowedFileTypes
        }
        openPanel.accessoryView = accessoryView
        openPanel.identifier = identifier
        return openPanel
    }

    // MARK: 同步选择保留原有的空数组语义
    private func runSelection() -> (NSApplication.ModalResponse, [URL]?) {
        let response = runModal()
        return (response, response == .OK ? urls : nil)
    }

    // MARK: 异步选择在取消或没有选中项时返回 nil
    private func beginSelection(for window: NSWindow?, handler: @escaping ((NSApplication.ModalResponse, [URL]?)) -> Void) {
        let completion: (NSApplication.ModalResponse) -> Void = { response in
            let selection = response == .OK ? self.urls : []
            handler((response, selection.isEmpty ? nil : selection))
        }
        if let window {
            beginSheetModal(for: window, completionHandler: completion)
        } else {
            begin(completionHandler: completion)
        }
    }
}
