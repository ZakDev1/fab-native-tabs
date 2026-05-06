import SwiftUI

@available(iOS 26.0, *)
public struct FabBar<Value: Hashable>: View {
    @Binding public var selection: Value
    public let tabs: [FabBarTab<Value>]
    public var action: FabBarAction?

    public init(
        selection: Binding<Value>,
        tabs: [FabBarTab<Value>],
        action: FabBarAction? = nil
    ) {
        self._selection = selection
        self.tabs = tabs
        self.action = action
    }

    public var body: some View {
        if tabs.isEmpty {
            Color.clear
                .frame(height: Constants.barHeight)
                .onAppear {
                    fabBarLogger.warning("FabBar initialized with empty tabs array - nothing will be displayed")
                }
        } else {
            FabBarRepresentable(
                tabs: tabs,
                action: action,
                activeTab: $selection
            )
            .frame(height: Constants.barHeight)
        }
    }
}
