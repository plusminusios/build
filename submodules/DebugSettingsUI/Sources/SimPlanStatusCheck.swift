import Foundation
import UIKit
import Display
import AccountContext
import ComponentFlow
import AlertComponent

func presentSimPlanStatusCheck(context: AccountContext, present: @escaping (ViewController) -> Void) {
    present(AlertScreen(context: context, content: [
        AnyComponentWithIdentity(id: "title", component: AnyComponent(AlertTitleComponent(title: "SIM Plan Check"))),
        AnyComponentWithIdentity(id: "text", component: AnyComponent(AlertTextComponent(content: .plain("Needs iOS 27 or later. This iPhone runs iOS \(UIDevice.current.systemVersion)."))))
    ], actions: [.init(title: "OK", type: .default)]))
}
