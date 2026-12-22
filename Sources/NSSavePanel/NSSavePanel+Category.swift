//
//  NSSavePanel+Category.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2025/8/6.
//

import AppKit
import UniformTypeIdentifiers

public extension NSSavePanel {

    /// 选择保存路径
    /// - Parameters:
    ///   - modalWindow: 要显示到的window
    ///   - title: 标题
    ///   - message: 显示的信息
    ///   - prompt: 保存按钮
    ///   - nameFieldLabel: 保存的文件名的标题
    ///   - directoryURL: 目标路径
    ///   - nameFieldStringValue: 保存的文件名，modal 前有效
    ///   - canCreateDirectories: 是否可以创建文件夹
    ///   - canSelectHiddenExtension: 是否显示隐藏扩展菜单项
    ///   - showsHiddenFiles: 是否显示隐藏文件
    ///   - isExtensionHidden: 扩展名是否隐藏
    ///   - accessoryView: 自定义view
    ///   - identifier: 标识符
    ///   - handler: 异步回调
    /// - Returns: 返回 savePanel
    @discardableResult
    class func save(for modalWindow: NSWindow? = nil,
                    title: String?,
                    message: String?,
                    prompt: String? = nil,
                    nameFieldLabel: String? = nil,
                    directoryURL: URL? = nil,
                    nameFieldStringValue: String,
                    canCreateDirectories: Bool = true,
                    canSelectHiddenExtension: Bool = false,
                    showsHiddenFiles: Bool = false,
                    isExtensionHidden: Bool = false,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    handler: @escaping (NSApplication.ModalResponse, URL?) -> Void) -> NSSavePanel {
        let panel = makeSavePanel(title: title, message: message, prompt: prompt,
                                  nameFieldLabel: nameFieldLabel, directoryURL: directoryURL,
                                  nameFieldStringValue: nameFieldStringValue,
                                  canCreateDirectories: canCreateDirectories,
                                  canSelectHiddenExtension: canSelectHiddenExtension,
                                  showsHiddenFiles: showsHiddenFiles, isExtensionHidden: isExtensionHidden,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.beginSelection(for: modalWindow, handler: handler)
        return panel
    }

    /// 选择保存路径
    /// - Parameters:
    ///   - title: 标题
    ///   - message: 显示的信息
    ///   - prompt: 保存按钮
    ///   - nameFieldLabel: 保存的文件名的标题
    ///   - directoryURL: 目标路径
    ///   - nameFieldStringValue: 保存的文件名，modal 前有效
    ///   - canCreateDirectories: 是否可以创建文件夹
    ///   - canSelectHiddenExtension: 是否显示隐藏扩展菜单项
    ///   - showsHiddenFiles: 是否显示隐藏文件
    ///   - isExtensionHidden: 扩展名是否隐藏
    ///   - accessoryView: 自定义view
    ///   - identifier: 标识符
    /// - Returns: 返回选择的结果
    @discardableResult
    class func save(title: String?,
                    message: String?,
                    prompt: String? = nil,
                    nameFieldLabel: String? = nil,
                    directoryURL: URL? = nil,
                    nameFieldStringValue: String,
                    canCreateDirectories: Bool = true,
                    canSelectHiddenExtension: Bool = false,
                    showsHiddenFiles: Bool = false,
                    isExtensionHidden: Bool = false,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil) -> (NSApplication.ModalResponse, URL?) {
        let panel = makeSavePanel(title: title, message: message, prompt: prompt,
                                  nameFieldLabel: nameFieldLabel, directoryURL: directoryURL,
                                  nameFieldStringValue: nameFieldStringValue,
                                  canCreateDirectories: canCreateDirectories,
                                  canSelectHiddenExtension: canSelectHiddenExtension,
                                  showsHiddenFiles: showsHiddenFiles, isExtensionHidden: isExtensionHidden,
                                  accessoryView: accessoryView, identifier: identifier)
        return panel.runSelection()
    }

    /// 异步保存，使用扩展名或 UTI 限定类型。nil 或空数组表示不限制类型。
    /// allowsOtherFileTypes 控制能否使用其他扩展名，configureHandler 在展示前调用一次。
    @discardableResult
    class func save(for modalWindow: NSWindow? = nil,
                    title: String?,
                    message: String?,
                    prompt: String? = nil,
                    nameFieldLabel: String? = nil,
                    directoryURL: URL? = nil,
                    nameFieldStringValue: String,
                    canCreateDirectories: Bool = true,
                    canSelectHiddenExtension: Bool = false,
                    showsHiddenFiles: Bool = false,
                    isExtensionHidden: Bool = false,
                    allowedFileTypes: [String]?,
                    allowsOtherFileTypes: Bool = false,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    configureHandler: ((NSSavePanel) -> Void)? = nil,
                    handler: @escaping (NSApplication.ModalResponse, URL?) -> Void) -> NSSavePanel {
        let panel = makeSavePanel(title: title, message: message, prompt: prompt,
                                  nameFieldLabel: nameFieldLabel, directoryURL: directoryURL,
                                  nameFieldStringValue: nameFieldStringValue,
                                  canCreateDirectories: canCreateDirectories,
                                  canSelectHiddenExtension: canSelectHiddenExtension,
                                  showsHiddenFiles: showsHiddenFiles, isExtensionHidden: isExtensionHidden,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.setAllowedTypes(allowedFileTypes)
        panel.allowsOtherFileTypes = allowsOtherFileTypes
        configureHandler?(panel)
        panel.beginSelection(for: modalWindow, handler: handler)
        return panel
    }

    /// 同步保存，使用扩展名或 UTI 限定类型。nil 或空数组表示不限制类型。
    /// allowsOtherFileTypes 控制能否使用其他扩展名，configureHandler 在展示前调用一次。
    @discardableResult
    class func save(title: String?,
                    message: String?,
                    prompt: String? = nil,
                    nameFieldLabel: String? = nil,
                    directoryURL: URL? = nil,
                    nameFieldStringValue: String,
                    canCreateDirectories: Bool = true,
                    canSelectHiddenExtension: Bool = false,
                    showsHiddenFiles: Bool = false,
                    isExtensionHidden: Bool = false,
                    allowedFileTypes: [String]?,
                    allowsOtherFileTypes: Bool = false,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    configureHandler: ((NSSavePanel) -> Void)? = nil) -> (NSApplication.ModalResponse, URL?) {
        let panel = makeSavePanel(title: title, message: message, prompt: prompt,
                                  nameFieldLabel: nameFieldLabel, directoryURL: directoryURL,
                                  nameFieldStringValue: nameFieldStringValue,
                                  canCreateDirectories: canCreateDirectories,
                                  canSelectHiddenExtension: canSelectHiddenExtension,
                                  showsHiddenFiles: showsHiddenFiles, isExtensionHidden: isExtensionHidden,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.setAllowedTypes(allowedFileTypes)
        panel.allowsOtherFileTypes = allowsOtherFileTypes
        configureHandler?(panel)
        return panel.runSelection()
    }

    /// 异步保存，使用 UTType 限定类型。空数组表示不限制类型。
    /// allowsOtherFileTypes 控制能否使用其他扩展名，configureHandler 在展示前调用一次。
    @available(macOS 11.0, *)
    @discardableResult
    class func save(for modalWindow: NSWindow? = nil,
                    title: String?,
                    message: String?,
                    prompt: String? = nil,
                    nameFieldLabel: String? = nil,
                    directoryURL: URL? = nil,
                    nameFieldStringValue: String,
                    canCreateDirectories: Bool = true,
                    canSelectHiddenExtension: Bool = false,
                    showsHiddenFiles: Bool = false,
                    isExtensionHidden: Bool = false,
                    allowedContentTypes: [UTType],
                    allowsOtherFileTypes: Bool = false,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    configureHandler: ((NSSavePanel) -> Void)? = nil,
                    handler: @escaping (NSApplication.ModalResponse, URL?) -> Void) -> NSSavePanel {
        let panel = makeSavePanel(title: title, message: message, prompt: prompt,
                                  nameFieldLabel: nameFieldLabel, directoryURL: directoryURL,
                                  nameFieldStringValue: nameFieldStringValue,
                                  canCreateDirectories: canCreateDirectories,
                                  canSelectHiddenExtension: canSelectHiddenExtension,
                                  showsHiddenFiles: showsHiddenFiles, isExtensionHidden: isExtensionHidden,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.allowedContentTypes = allowedContentTypes
        panel.allowsOtherFileTypes = allowsOtherFileTypes
        configureHandler?(panel)
        panel.beginSelection(for: modalWindow, handler: handler)
        return panel
    }

    /// 同步保存，使用 UTType 限定类型。空数组表示不限制类型。
    /// allowsOtherFileTypes 控制能否使用其他扩展名，configureHandler 在展示前调用一次。
    @available(macOS 11.0, *)
    @discardableResult
    class func save(title: String?,
                    message: String?,
                    prompt: String? = nil,
                    nameFieldLabel: String? = nil,
                    directoryURL: URL? = nil,
                    nameFieldStringValue: String,
                    canCreateDirectories: Bool = true,
                    canSelectHiddenExtension: Bool = false,
                    showsHiddenFiles: Bool = false,
                    isExtensionHidden: Bool = false,
                    allowedContentTypes: [UTType],
                    allowsOtherFileTypes: Bool = false,
                    accessoryView: NSView? = nil,
                    identifier: NSUserInterfaceItemIdentifier? = nil,
                    configureHandler: ((NSSavePanel) -> Void)? = nil) -> (NSApplication.ModalResponse, URL?) {
        let panel = makeSavePanel(title: title, message: message, prompt: prompt,
                                  nameFieldLabel: nameFieldLabel, directoryURL: directoryURL,
                                  nameFieldStringValue: nameFieldStringValue,
                                  canCreateDirectories: canCreateDirectories,
                                  canSelectHiddenExtension: canSelectHiddenExtension,
                                  showsHiddenFiles: showsHiddenFiles, isExtensionHidden: isExtensionHidden,
                                  accessoryView: accessoryView, identifier: identifier)
        panel.allowedContentTypes = allowedContentTypes
        panel.allowsOtherFileTypes = allowsOtherFileTypes
        configureHandler?(panel)
        return panel.runSelection()
    }

    // MARK: 统一配置同步和异步保存面板
    private class func makeSavePanel(title: String?,
                                     message: String?,
                                     prompt: String?,
                                     nameFieldLabel: String?,
                                     directoryURL: URL?,
                                     nameFieldStringValue: String,
                                     canCreateDirectories: Bool,
                                     canSelectHiddenExtension: Bool,
                                     showsHiddenFiles: Bool,
                                     isExtensionHidden: Bool,
                                     accessoryView: NSView?,
                                     identifier: NSUserInterfaceItemIdentifier?) -> NSSavePanel {
        let savePanel = NSSavePanel()
        if let title = title { savePanel.title = title }
        if let message = message { savePanel.message = message }
        if let prompt = prompt { savePanel.prompt = prompt }
        if let nameFieldLabel = nameFieldLabel { savePanel.nameFieldLabel = nameFieldLabel }
        savePanel.nameFieldStringValue = nameFieldStringValue
        savePanel.directoryURL = directoryURL
        savePanel.canCreateDirectories = canCreateDirectories
        savePanel.canSelectHiddenExtension = canSelectHiddenExtension
        savePanel.isExtensionHidden = isExtensionHidden
        savePanel.showsHiddenFiles = showsHiddenFiles
        savePanel.accessoryView = accessoryView
        savePanel.identifier = identifier
        return savePanel
    }

    // MARK: 兼容旧系统和字符串类型，无法完整转换时交给 AppKit 解析原列表
    private func setAllowedTypes(_ types: [String]?) {
        guard let types, !types.isEmpty else { return }
        if #available(macOS 11.0, *) {
            let contentTypes = types.compactMap { type in
                UTType(type) ?? UTType(filenameExtension: type)
            }
            if contentTypes.count == types.count {
                allowedContentTypes = contentTypes
                return
            }
        }
        allowedFileTypes = types
    }

    // MARK: 同步取得保存结果
    private func runSelection() -> (NSApplication.ModalResponse, URL?) {
        let response = runModal()
        return (response, url)
    }

    // MARK: 保留原有回调的响应和 URL
    private func beginSelection(for window: NSWindow?, handler: @escaping (NSApplication.ModalResponse, URL?) -> Void) {
        let completion: (NSApplication.ModalResponse) -> Void = { response in
            handler(response, self.url)
        }
        if let window {
            beginSheetModal(for: window, completionHandler: completion)
        } else {
            begin(completionHandler: completion)
        }
    }
}
