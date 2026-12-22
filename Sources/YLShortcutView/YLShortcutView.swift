//
//  YLShortcutView.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2025/1/4.
//

import Foundation
import AppKit
import Carbon
import YLHud

/// 录制器外观，独立于 YLShortcutStyle 的明暗配置。
@objc public enum YLShortcutAppearance: UInt8 {
    case standard
    case liquidGlass
}

open class YLShortcutView: NSView {
    
    /// 快捷键
    open var shortcut: YLShortcut? {
        didSet {
            needsDisplay = true
            updateBtnTitle()
            updateActionButtons()
            invalidateIntrinsicContentSize()
        }
    }
    /// 快捷键发生变化
    open var changedHandler: ((YLShortcutView, YLShortcut?) -> Void)?
    /// 默认沿用原生按钮，macOS 26 之前选择液态玻璃时自动回退。
    open var recorderAppearance: YLShortcutAppearance = .standard {
        didSet {
            guard recorderAppearance != oldValue else { return }
            updateRecorderAppearance()
        }
    }
    /// 标准外观是否显示按钮边框。已有外部底板的页面可关闭，内置液态玻璃始终无边框。
    public var isRecorderBordered = true {
        didSet {
            updateRecorderBorder()
        }
    }
    /// 调用方在新快捷键注册成功后自行释放旧绑定时，可关闭录制器的自动注销。
    public var unregistersPreviousShortcut = true
    /// 样式
    open var config: YLShortcutConfig? {
        didSet {
            needsDisplay = true
            updateBtnTitle()
            updateBtnsImage()
            invalidateIntrinsicContentSize()
        }
    }
    private var defaultRestoration: (shortcut: YLShortcut, title: String)?
    private var glassView: NSView?
    /// 标题和操作按钮的间距同时用于计算理想宽度和实际布局。
    private let titleInset: CGFloat = 7
    private let actionSize = NSSize(width: 12, height: 15)
    private let actionInset: CGFloat = 3
    private let actionSpacing: CGFloat = 5

    // MARK: 配置恢复默认快捷键
    /// 空白时点击回箭头会触发 changedHandler，仍由调用方校验并注册。
    public func configureDefaultRestoration(_ shortcut: YLShortcut, title: String) {
        defaultRestoration = (shortcut, title)
        updateActionButtons()
        invalidateIntrinsicContentSize()
    }
    
    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        initialize()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        initialize()
    }
    
    // MARK: - private
    
    // MARK: 初始化
    func initialize() {
        addSubview(shortcutBtn)
        addSubview(recoverBtn)
        addSubview(clearBtn)
        updateBtnTitle()
        updateBtnsImage()
    }
    
    // MARK: 切换底板，沿用同一组录制和操作按钮
    private func updateRecorderAppearance() {
#if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            if recorderAppearance == .liquidGlass {
                let glass = NSGlassEffectView(frame: bounds)
                glass.style = .regular
                glass.contentView = shortcutBtn
                addSubview(glass, positioned: .below, relativeTo: recoverBtn)
                glassView = glass
            } else if let glass = glassView as? NSGlassEffectView {
                glass.contentView = nil
                glass.removeFromSuperview()
                glassView = nil
                addSubview(shortcutBtn, positioned: .below, relativeTo: recoverBtn)
            }
            updateRecorderBorder()
            updateBtnTitle()
            needsDisplay = true
        }
#endif
    }

    // MARK: 内置玻璃与外部自绘底板共用无边框布局
    private func updateRecorderBorder() {
        let bordered = glassView == nil && isRecorderBordered
        shortcutBtn.isBordered = bordered
        shortcutBtn.focusRingType = bordered ? .default : .none
        invalidateIntrinsicContentSize()
        needsLayout = true
    }

    // MARK: 按完整文案和快捷键计算理想尺寸，进入录制时宽度保持稳定
    open override var intrinsicContentSize: NSSize {
        let config = config ?? YLShortcutManager.shared.config
        let font = config.titleFont ?? shortcutBtn.font ?? NSFont.systemFont(ofSize: NSFont.systemFontSize)
        let key = shortcut.map { $0.modifierFlagsString + $0.keyCodeString } ?? ""
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let idleInset = defaultRestoration == nil ? titleInset : actionInset + actionSize.width + actionSpacing
        let idleWidth = config.titleForEmpty.size(withAttributes: attributes).width + idleInset
        let editWidth = max(config.titleForEmptyAndEditing.size(withAttributes: attributes).width,
                            key.size(withAttributes: attributes).width)
        let editInset = actionInset + 2 * actionSize.width + actionSpacing
        let width = ceil(titleInset + max(idleWidth, editWidth + editInset))
        let height = shortcutBtn.intrinsicContentSize.height
        return NSSize(width: width, height: shortcutBtn.isBordered ? height : max(24, height + 8))
    }

    // MARK: 布局录制器与右侧操作按钮
    open override func layout() {
        super.layout()
        let width = frame.size.width
        let height = frame.size.height
        var clearFrame = NSZeroRect
        clearFrame.size = actionSize
        clearFrame.origin.y = (height - actionSize.height) / 2
        clearFrame.origin.x = width - actionSize.width - actionInset
        var recoverFrame = clearFrame
        if !clearBtn.isHidden {
            recoverFrame.origin.x -= actionSize.width
        }
        recoverBtn.frame = recoverFrame
        clearBtn.frame = clearFrame

        // 旧系统的原生按钮左右各延伸 6 点，标题仍以录制器的可见范围为准。
        var offset: CGFloat = 0
        if #unavailable(macOS 26.0), shortcutBtn.isBordered {
            offset = 6
        }
        let titleEnd = recoverBtn.isHidden ? width - titleInset : recoverFrame.minX - actionSpacing
        if let cell = shortcutBtn.cell as? YLShortcutButtonCell {
            cell.titleArea = NSRect(x: titleInset + offset, y: 0, width: max(0, titleEnd - titleInset), height: height)
            updateTitleToolTip()
            shortcutBtn.needsDisplay = true
        }
#if compiler(>=6.2)
        if #available(macOS 26.0, *), let glass = glassView as? NSGlassEffectView {
            glass.frame = bounds
            glass.cornerRadius = bounds.height / 2
            return
        }
#endif
        guard shortcutBtn.isBordered else {
            shortcutBtn.frame = bounds
            return
        }
        let buttonHeight = shortcutBtn.intrinsicContentSize.height
        shortcutBtn.frame = NSRect(x: -offset, y: (height - buttonHeight) / 2,
                                   width: width + 2 * offset, height: buttonHeight)
    }
    
    deinit {
        removeMonitors()
    }
    
    // MARK: - 添加鼠标｜键盘监听
    private func addMonitors() {
        let keyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.flagsChanged, .keyDown]) { [weak self] event in
            guard let self = self, self.recording, let window = self.window,
                  event.window === window || (event.window == nil && window.isKeyWindow) else {
                return event
            }
            return self.handleRecordingEvent(event)
        }
        let localMouseMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            // 点击在app内，其他地方，恢复快捷键
            guard let self = self else { return event }
            if event.window !== self.window || !self.convert(self.bounds, to: nil).contains(event.locationInWindow) {
                self.recoverShortcut()
            }
            return event
        }
        let globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            // 点击在app外，恢复快捷键
            self?.recoverShortcut()
        }
        monitorArr.append(keyMonitor)
        monitorArr.append(localMouseMonitor)
        monitorArr.append(globalMouseMonitor)
        if let shortcut = shortcut, !YLShortcutManager.shared.isMonitorPaused(shortcut) {
            pausedShortcut = shortcut
            YLShortcutManager.shared.pauseMonitor(shortcut)
        }
        if let window = window {
            resignKeyObserver = NotificationCenter.default.addObserver(forName: NSWindow.didResignKeyNotification,
                                                                      object: window, queue: .main) { [weak self] _ in
                self?.recoverShortcut()
            }
        }
    }

    // MARK: 按实际键盘事件更新录制，功能键无需先按修饰键
    private func handleRecordingEvent(_ event: NSEvent) -> NSEvent? {
        let shortcut = YLShortcut(recordingKeyCode: event.keyCode, modifierFlags: event.modifierFlags)
        if event.type == .flagsChanged {
            let modifiers = shortcut.modifierFlagsString
            if modifiers.isEmpty {
                updateBtnTitle()
            } else {
                setShortcutButton(title: modifiers)
            }
            return nil
        }
        guard !event.isARepeat else { return nil }
        switch shortcut.keyCode {
        case UInt16(kVK_Escape):
            // Esc 退出编辑，包括旧版支持的带修饰键组合。
            recoverShortcut()
            return nil
        case UInt16(kVK_Delete), UInt16(kVK_ForwardDelete):
            clearShortcut()
            return nil
        case UInt16(kVK_ANSI_W), UInt16(kVK_ANSI_Q):
            if shortcut.modifierFlags == .command {
                // 退出编辑后继续交给应用处理关闭和退出。
                recoverShortcut()
                return event
            }
        default:
            break
        }

        let manager = YLShortcutManager.shared
        guard !shortcut.keyCodeString.isEmpty, manager.valid(shortcut) else {
            NSSound.beep()
            YLHud.showError(YLShortcutManager.localize("Control keys are unavailable"), to: window)
            return nil
        }
        // 旧版保存的功能键可能带有 Fn，重复录入时仍视为同一个组合。
        if let previous = self.shortcut,
           YLShortcut(recordingKeyCode: previous.keyCode, modifierFlags: previous.modifierFlags) == shortcut {
            recoverShortcut()
            return nil
        }
        guard !manager.alreadyTakenBySystem(shortcut) else {
            NSSound.beep()
            YLHud.showError(YLShortcutManager.localize("Shortcut has been registered by system"), to: window)
            return nil
        }
        guard manager.validWithOptionModifier(shortcut) else {
            // 当前系统的 Option 组合需要辅助功能权限，先结束录制再弹窗。
            recoverShortcut()
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = YLShortcutManager.localize("Kind tips")
            alert.informativeText = YLShortcutManager.localize("Accessibility Tips")
            alert.addButton(withTitle: YLShortcutManager.localize("To Authorize"))
            alert.addButton(withTitle: YLShortcutManager.localize("Cancel"))
            if alert.runModal() == .alertFirstButtonReturn {
                manager.requestAccessibilityPermission()
            }
            return nil
        }
        if unregistersPreviousShortcut, let previous = self.shortcut {
            manager.unregister(previous)
        }
        recording = false
        self.shortcut = shortcut
        changedHandler?(self, shortcut)
        return nil
    }

    // MARK: 移除鼠标｜键盘监听
    private func removeMonitors() {
        monitorArr.forEach { element in
            if let monitor = element {
                NSEvent.removeMonitor(monitor)
            }
        }
        monitorArr.removeAll()
        if let resignKeyObserver = resignKeyObserver {
            NotificationCenter.default.removeObserver(resignKeyObserver)
            self.resignKeyObserver = nil
        }
        if let pausedShortcut = pausedShortcut {
            YLShortcutManager.shared.continueMonitor(pausedShortcut)
            self.pausedShortcut = nil
        }
    }
    
    // MARK: - 更新显示
    
    open override func updateLayer() {
        super.updateLayer()
        updateBtnsImage()
        updateBtnTitle()
    }
    
    private func updateBtnsImage() {
        let style = config?.style ?? YLShortcutManager.shared.config.style
        var dark = true
        switch style {
        case .system:
            dark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        case .light:
            dark = false
        case .dark:
            dark = true
        }
        if dark {
            recoverBtn.image = YLShortcutView.bundleImage("shortcut_recover_white_icon@2x.png")
            clearBtn.image = YLShortcutView.bundleImage("shortcut_close_white_icon@2x.png")
        } else {
            recoverBtn.image = YLShortcutView.bundleImage("shortcut_recover_black_icon@2x.png")
            clearBtn.image = YLShortcutView.bundleImage("shortcut_close_black_icon@2x.png")
        }
    }
    
    // MARK: 自定义提示沿用调用方原文，默认提示按可用宽度选择长短版本
    private func updateBtnTitle() {
        if let shortcut = shortcut {
            let symbol: String?
            switch Int(shortcut.keyCode) {
            case kVK_Space:    symbol = "␣"
            case kVK_Home:     symbol = "↖"
            case kVK_End:      symbol = "↘"
            case kVK_PageUp:   symbol = "⇞"
            case kVK_PageDown: symbol = "⇟"
            default:           symbol = nil
            }
            let modifiers = shortcut.modifierFlagsString
            setShortcutButton(title: modifiers + shortcut.keyCodeString, compactTitle: symbol.map { modifiers + $0 })
            return
        }
        let config = config ?? YLShortcutManager.shared.config
        let title = recording ? config.titleForEmptyAndEditing : config.titleForEmpty
        let defaultTitle = YLShortcutManager.localize(recording ? "Enter shortcut keys" : "Set shortcut keys")
        let compact = title == defaultTitle ? YLShortcutManager.localize(recording ? "Press keys" : "Set keys") : nil
        setShortcutButton(title: title, compactTitle: compact)
    }

    // MARK: 更新录制标题与文字样式
    private func setShortcutButton(title: String, compactTitle: String? = nil) {
        let config = config ?? YLShortcutManager.shared.config
        let editingColor = glassView == nil ? NSColor.placeholderTextColor : NSColor.controlAccentColor
        var attributes: [NSAttributedString.Key : Any] = [.foregroundColor: recording ? editingColor : NSColor.labelColor]
        attributes[.font] = config.titleFont ?? shortcutBtn.font
        (shortcutBtn.cell as? YLShortcutButtonCell)?.compactTitle = compactTitle
        shortcutBtn.attributedTitle = NSAttributedString(string: title, attributes: attributes)
        updateTitleToolTip()
    }

    // MARK: 窄框或录制状态下悬停可查看完整内容
    private func updateTitleToolTip() {
        guard let cell = shortcutBtn.cell as? YLShortcutButtonCell else { return }
        let showTitle = recording || shortcutBtn.attributedTitle.size().width > cell.titleArea.width
        shortcutBtn.toolTip = showTitle ? shortcutBtn.title : YLShortcutManager.localize("Click to edit")
    }

    // MARK: - 操作
    
    @objc func beginEdit(_ button: NSButton) {
        recording = !recording
    }
    
    @objc func recoverShortcut() {
        recording = false
    }

    // MARK: 已有快捷键时取消录制，空白时恢复调用方提供的默认键
    @objc private func pressRecoverButton() {
        if recording {
            recoverShortcut()
        }
        guard shortcut == nil, let defaultShortcut = defaultRestoration?.shortcut else { return }
        shortcut = defaultShortcut
        changedHandler?(self, defaultShortcut)
    }

    // MARK: 更新回箭头的显示和说明
    private func updateActionButtons() {
        let restoresDefault = shortcut == nil && defaultRestoration != nil
        recoverBtn.isHidden = !recording && !restoresDefault
        clearBtn.isHidden = !recording
        let title = restoresDefault ? defaultRestoration?.title : YLShortcutManager.localize("End editing")
        recoverBtn.toolTip = title
        recoverBtn.setAccessibilityLabel(title)
        needsLayout = true
    }
    
    @objc func clearShortcut() {
        if let shortcut = shortcut {
            // 取消注册之前的快捷键
            if unregistersPreviousShortcut {
                YLShortcutManager.shared.unregister(shortcut)
            }
            self.shortcut = nil
            changedHandler?(self, nil)
        }
        recording = false
    }
    
    // MARK: - 内部组件
    
    lazy var shortcutBtn: NSButton = {
        let btn = NSButton(frame: .zero)
        btn.cell = YLShortcutButtonCell(textCell: "")
        btn.bezelStyle = .rounded
        btn.setButtonType(.momentaryPushIn)
        btn.font = NSFont.systemFont(ofSize: NSFont.systemFontSize)
        btn.alignment = .center
        btn.lineBreakMode = .byTruncatingTail
        btn.target = self
        btn.action = #selector(beginEdit(_:))
        btn.state = .off
        return btn
    }()
    lazy var recoverBtn: NSButton = {
        let btn = NSButton(image: YLShortcutView.bundleImage("shortcut_recover_white_icon@2x.png"), target: self, action: #selector(pressRecoverButton))
        btn.toolTip = YLShortcutManager.localize("End editing")
        btn.setAccessibilityLabel(btn.toolTip)
        btn.isBordered = false
        btn.isHidden = true
        return btn
    }()
    lazy var clearBtn: NSButton = {
        let btn = NSButton(image: YLShortcutView.bundleImage("shortcut_close_white_icon@2x.png"), target: self, action: #selector(clearShortcut))
        btn.isBordered = false
        btn.isHidden = true
        btn.toolTip = YLShortcutManager.localize("Delete shortcut")
        btn.setAccessibilityLabel(btn.toolTip)
        return btn
    }()
    lazy var monitorArr: [Any?] = []
    private var pausedShortcut: YLShortcut?
    private var resignKeyObserver: NSObjectProtocol?

    // MARK: 控件离开窗口时结束录制并恢复监听
    open override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil, recording {
            recoverShortcut()
        }
    }

    /// 是否正在编辑
    var recording = false {
        didSet {
            guard recording != oldValue else { return }
            updateBtnTitle()
            updateActionButtons()
            if recording {
                shortcutBtn.state = .on
                window?.makeFirstResponder(shortcutBtn)
                addMonitors()
            } else {
                shortcutBtn.state = .off
                removeMonitors()
                if window?.firstResponder === shortcutBtn {
                    window?.makeFirstResponder(nil)
                }
            }
        }
    }
    
    // MARK: - 获取图片
    
    private static func bundleImage(_ name: String) -> NSImage {
        if let imageUrl = Bundle.module.url(forResource: name, withExtension: ""),
           let image = NSImage(contentsOf: imageUrl) {
            return image
        }
        return NSImage()
    }
    
}
