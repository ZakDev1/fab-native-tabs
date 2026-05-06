import SwiftUI
import ExpoModulesCore
import UIKit

@available(iOS 26.0, *)
public class FabNativeTabsView26: UIView {
    private var onTabChange: EventDispatcher
    private var onFabPress: EventDispatcher
    private var hostingController: UIHostingController<AnyView>?
    private var currentIndex: Int = 0
    private var currentTabs: [[String: String]] = []
    private var currentFabSystemImage: String = "plus"
    private var currentFabAccessibilityLabel: String = "Action"
    private var currentShowFab: Bool = true  // ← stored as property

    init(frame: CGRect, onTabChange: EventDispatcher, onFabPress: EventDispatcher) {
        self.onTabChange = onTabChange
        self.onFabPress = onFabPress
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(
        tabs: [[String: String]],
        selectedIndex: Int,
        fabSystemImage: String,
        fabAccessibilityLabel: String,
        showFab: Bool
    ) {
        currentTabs = tabs
        currentIndex = selectedIndex
        currentFabSystemImage = fabSystemImage
        currentFabAccessibilityLabel = fabAccessibilityLabel
        currentShowFab = showFab  // ← store it
        render()
    }

    private func render() {
        let fabTabs = currentTabs.enumerated().map { index, tab in
            FabBarTab(
                value: index,
                title: tab["title"] ?? "",
                systemImage: tab["systemImage"] ?? "circle"
            )
        }

        guard !fabTabs.isEmpty else { return }

        var activeIndex = currentIndex
        let onTabChangeCopy = onTabChange
        let onFabPressCopy = onFabPress
        let fabImage = currentFabSystemImage
        let fabLabel = currentFabAccessibilityLabel
        let showFab = currentShowFab  // ← read from stored property

        let action: FabBarAction? = showFab
            ? FabBarAction(
                systemImage: fabImage,
                accessibilityLabel: fabLabel
            ) {
                onFabPressCopy()
            }
            : nil

        let view = AnyView(
            FabBar(
                selection: Binding(
                    get: { activeIndex },
                    set: { newIndex in
                        activeIndex = newIndex
                        onTabChangeCopy(["index": newIndex])
                    }
                ),
                tabs: fabTabs,
                action: action
            )
        )

        if let hc = hostingController {
            hc.rootView = view
        } else {
            let hc = UIHostingController(rootView: view)
            hc.view.backgroundColor = UIColor.clear  // ← explicit UIColor
            addSubview(hc.view)
            hc.view.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                hc.view.leadingAnchor.constraint(equalTo: leadingAnchor),
                hc.view.trailingAnchor.constraint(equalTo: trailingAnchor),
                hc.view.topAnchor.constraint(equalTo: topAnchor),
                hc.view.bottomAnchor.constraint(equalTo: bottomAnchor),
            ])
            hostingController = hc
        }
    }
}
