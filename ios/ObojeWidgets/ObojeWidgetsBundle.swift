import SwiftUI
import WidgetKit

@main
struct ObojeWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ObojeNextDateWidget()
        ObojeUpcomingWidget()
        ObojeQuickExpenseWidget()
        ObojeShoppingWidget()
    }
}
