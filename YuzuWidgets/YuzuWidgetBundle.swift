import WidgetKit
import SwiftUI

@main
struct YuzuWidgetBundle: WidgetBundle {
    var body: some Widget {
        YuzuHomeWidget()
        YuzuLiveActivity()
        #if canImport(WidgetKit) && compiler(>=6.0)
        if #available(iOS 18.0, *) {
            YuzuControlCenterWidget()
        }
        #endif
    }
}
