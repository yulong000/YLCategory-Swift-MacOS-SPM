//
//  NSImage+Category.swift
//  YLCategory-Swift-MacOS
//
//  Created by 魏宇龙 on 2024/12/23.
//

import Foundation
import AppKit

public extension NSImage {
    
    // MARK: 更改图片的颜色
    func render(color: NSColor) -> NSImage? {
        guard let img = copy() as? NSImage else { return nil }
        img.lockFocus()
        color.setFill()
        let rect = NSRect(origin: .zero, size: size)
        rect.fill(using: .sourceIn)
        img.unlockFocus()
        return img
    }
    
    // MARK: 更改图片的大小
    func resize(_ size: NSSize) -> NSImage {
        let originSize = self.size
        if originSize.width == 0 || originSize.height == 0 || size.width == 0 || size.height == 0 {
            return NSImage(size: size)
        }
        let factor = NSScreen.main?.backingScaleFactor ?? 1.0
        let rect = NSRect(x: 0, y: 0, width: size.width * factor, height: size.height * factor)
        guard let tiffData = tiffRepresentation,
              let source = CGImageSourceCreateWithData(tiffData as CFData, nil),
              let imageRef = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return NSImage(size: size)
        }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(data: nil,
                                      width: Int(rect.width),
                                      height: Int(rect.height),
                                      bitsPerComponent: 8,
                                      bytesPerRow: 0,
                                      space: colorSpace,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue) else { return NSImage(size: size) }
        context.draw(imageRef, in: rect)
        guard let cgImage = context.makeImage() else { return NSImage(size: size) }
        return NSImage(cgImage: cgImage, size: size)
    }

    // MARK: - 显示尺寸

    /// 返回指定显示尺寸（点）的副本，保留图像表示和模板属性，不重绘位图。
    /// 尺寸无效时返回原尺寸的副本。需要改变实际像素时使用 resize(_:)。
    func sized(to size: NSSize) -> NSImage {
        guard let image = copy() as? NSImage, image !== self else { return self }
        guard size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0 else { return image }
        image.size = size
        return image
    }

    // MARK: 指定显示宽度，等比例计算高度
    func sized(width: CGFloat) -> NSImage {
        guard size.width > 0 else { return sized(to: size) }
        return sized(to: NSSize(width: width, height: width * (size.height / size.width)))
    }

    // MARK: 指定显示高度，等比例计算宽度
    func sized(height: CGFloat) -> NSImage {
        guard size.height > 0 else { return sized(to: size) }
        return sized(to: NSSize(width: height * (size.width / size.height), height: height))
    }
}
