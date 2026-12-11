import Foundation
import UIKit
import Display
import ComponentFlow
import MeshTransform

private let backdropLayerClass: NSObject? = {
    let name = ("CA" as NSString).appendingFormat("BackdropLayer")
    if let cls = NSClassFromString(name as String) as AnyObject as? NSObject {
        return cls
    }
    return nil
}()

@inline(__always)
private func getMethod<T>(object: NSObject, selector: String) -> T? {
    guard let method = object.method(for: NSSelectorFromString(selector)) else {
        return nil
    }
    return unsafeBitCast(method, to: T.self)
}

private var cachedBackdropLayerAllocMethod: (@convention(c) (AnyObject, Selector) -> NSObject?, Selector)?
private func invokeBackdropLayerCreateMethod() -> NSObject? {
    guard let backdropLayerClass = backdropLayerClass else {
        return nil
    }
    if let cachedBackdropLayerAllocMethod {
        return cachedBackdropLayerAllocMethod.0(backdropLayerClass, cachedBackdropLayerAllocMethod.1)
    } else {
        let method: (@convention(c) (AnyObject, Selector) -> NSObject?)? = getMethod(object: backdropLayerClass, selector: "alloc")
        if let method {
            let selector = NSSelectorFromString("alloc")
            cachedBackdropLayerAllocMethod = (method, selector)
            return method(backdropLayerClass, selector)
        } else {
            return nil
        }
    }
}

private var cachedBackdropLayerInitMethod: (@convention(c) (NSObject, Selector) -> NSObject?, Selector)?
private func invokeBackdropLayerInitMethod(object: NSObject) -> NSObject? {
    if let cachedBackdropLayerInitMethod {
        return cachedBackdropLayerInitMethod.0(object, cachedBackdropLayerInitMethod.1)
    } else {
        let method: (@convention(c) (AnyObject, Selector) -> NSObject?)? = getMethod(object: object, selector: "init")
        if let method {
            let selector = NSSelectorFromString("init")
            cachedBackdropLayerInitMethod = (method, selector)
            return method(object, selector)
        } else {
            return nil
        }
    }
}

public func createBackdropLayer() -> CALayer? {
    return invokeBackdropLayerCreateMethod().flatMap(invokeBackdropLayerInitMethod) as? CALayer
}


private var cachedBackdropLayerSetScaleMethod: (@convention(c) (NSObject, Selector, Double) -> Void, Selector)?
private func invokeBackdropLayerSetScaleMethod(object: NSObject, scale: Double) {
    if let cachedBackdropLayerSetScaleMethod {
        cachedBackdropLayerSetScaleMethod.0(object, cachedBackdropLayerSetScaleMethod.1, scale)
    } else {
        let method: (@convention(c) (AnyObject, Selector, Double) -> Void)? = getMethod(object: object, selector: "setScale:")
        if let method {
            let selector = NSSelectorFromString("setScale:")
            cachedBackdropLayerSetScaleMethod = (method, selector)
            return method(object, selector, scale)
        }
    }
}

private final class BackdropLayerDelegate: NSObject, CALayerDelegate {
    func action(for layer: CALayer, forKey event: String) -> CAAction? {
        return nullAction
    }
}

final class LegacyGlassView: UIView {
    enum Style {
        case normal
        case clear
    }
    
    private struct Params: Equatable {
        let size: CGSize
        let shape: GlassBackgroundView.Shape
        let style: Style
        let isDark: Bool
        
        init(size: CGSize, shape: GlassBackgroundView.Shape, style: Style, isDark: Bool) {
            self.size = size
            self.shape = shape
            self.style = style
            self.isDark = isDark
        }
    }
    
    /// Russia Edition: the classic 12.0 style backdrop needs to know which palette to use. It is set by the owner
    /// right before `update` and never animates by itself, so a value change alone is not part of `Params`.
    var isDark: Bool = false
    
    private var params: Params?
    private var maskLayer: CAShapeLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.layer.cornerCurve = .circular
        self.clipsToBounds = true
        self.backgroundColor = UIColor(rgb: 0x14161f, alpha: 0.94)
        self.layer.borderWidth = 0.5
        self.layer.borderColor = UIColor(rgb: 0xd4af37, alpha: 0.30).cgColor
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var russiaBackgroundColor: UIColor {
        if self.isDark {
            return UIColor(rgb: 0x14161f, alpha: 0.94)
        } else {
            return UIColor(rgb: 0xf8fafc, alpha: 0.95)
        }
    }
    
    private var russiaBorderColor: UIColor {
        if self.isDark {
            return UIColor(rgb: 0xd4af37, alpha: 0.30)
        } else {
            return UIColor(rgb: 0x0039a6, alpha: 0.20)
        }
    }
    
    func update(size: CGSize, cornerRadius: CGFloat, style: Style, transition: ComponentTransition) {
        self.update(size: size, shape: .roundedRect(cornerRadius: cornerRadius), style: style, transition: transition)
    }
    
    func update(size: CGSize, shape: GlassBackgroundView.Shape, style: Style, transition: ComponentTransition) {
        let params = Params(size: size, shape: shape, style: style, isDark: self.isDark)
        let previousParams = self.params
        self.params = params
        
        // Liquid Glass is fully replaced by the flat classic backdrop here: no `CABackdropLayer`, no blur filters,
        // no refraction mesh, no specular highlights. Only a solid fill and a hairline border are drawn, which is
        // what Telegram 12.0 did and what keeps A9-A11 devices smooth.
        transition.setBackgroundColor(view: self, color: self.russiaBackgroundColor)
        self.layer.borderWidth = 0.5
        self.layer.borderColor = self.russiaBorderColor.cgColor
        
        if previousParams?.shape != shape || previousParams?.size != size {
            switch shape {
            case let .roundedRect(cornerRadius):
                self.maskLayer = nil
                self.layer.mask = nil
                transition.setCornerRadius(layer: self.layer, cornerRadius: cornerRadius)
            case let .customRoundedRect(cornerRadii):
                transition.setCornerRadius(layer: self.layer, cornerRadius: 0.0)
                
                let maskLayer: CAShapeLayer
                if let current = self.maskLayer {
                    maskLayer = current
                } else {
                    maskLayer = CAShapeLayer()
                    maskLayer.fillColor = UIColor.black.cgColor
                    self.maskLayer = maskLayer
                    self.layer.mask = maskLayer
                }
                transition.setFrame(layer: maskLayer, frame: CGRect(origin: CGPoint(), size: size))
                transition.setShapeLayerPath(layer: maskLayer, path: GlassBackgroundView.generateRoundedRectPath(size: size, cornerRadii: cornerRadii))
            }
        }
    }
}
