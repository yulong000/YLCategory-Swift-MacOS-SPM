//
//  YLShortcutButtonCell.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2026/12/22.
//

import AppKit

/// 保留原生按钮的边框和点击范围，只调整标题绘制区域。
final class YLShortcutButtonCell: NSButtonCell {

    /// 录制器为标题预留的水平范围，坐标相对按钮。
    var titleArea: NSRect = .zero
    /// 只有默认提示和具备标准键盘符号的按键才提供紧凑显示。
    var compactTitle: String?

    // MARK: 沿用系统的垂直对齐方式，避开右侧操作按钮
    override func titleRect(forBounds rect: NSRect) -> NSRect {
        var frame = super.titleRect(forBounds: rect)
        frame.origin.x = titleArea.minX
        frame.size.width = titleArea.width
        return frame
    }

    // MARK: 宽度不足时只替换绘制内容，原始标题仍供辅助功能读取
    func displayTitle(_ title: NSAttributedString, width: CGFloat) -> NSAttributedString {
        guard let compactTitle = compactTitle, title.length > 0, title.size().width > width else {
            return title
        }
        return NSAttributedString(string: compactTitle, attributes: title.attributes(at: 0, effectiveRange: nil))
    }

    // MARK: 使用原生按钮绘制标题
    override func drawTitle(_ title: NSAttributedString, withFrame frame: NSRect, in controlView: NSView) -> NSRect {
        guard frame.width > 0 else { return .zero }
        return super.drawTitle(displayTitle(title, width: frame.width), withFrame: frame, in: controlView)
    }
}
