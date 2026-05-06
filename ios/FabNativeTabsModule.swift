import ExpoModulesCore

public class FabNativeTabsModule: Module {
    public func definition() -> ModuleDefinition {
        Name("FabNativeTabs")

        View(FabNativeTabsViewCompat.self) {
            Prop("tabs") { (view: FabNativeTabsViewCompat, value: [[String: String]]) in
                view.tabs = value
            }
            Prop("selectedIndex") { (view: FabNativeTabsViewCompat, value: Int) in
                view.selectedIndex = value
            }
            Prop("fabSystemImage") { (view: FabNativeTabsViewCompat, value: String) in
                view.fabSystemImage = value
            }
            Prop("fabAccessibilityLabel") { (view: FabNativeTabsViewCompat, value: String) in
                view.fabAccessibilityLabel = value
            }
            Prop("showFab") { (view: FabNativeTabsViewCompat, value: Bool) in
                view.showFab = value
            }
            Prop("accentColor") { (view: FabNativeTabsViewCompat, value: String?) in
                view.accentColor = value
            }

            Events("onTabChange", "onFabPress")
        }
    }
}

// Compat wrapper that only renders FabBar on iOS 26+
public class FabNativeTabsViewCompat: ExpoView {
    var tabs: [[String: String]] = [] { didSet { update() } }
    var selectedIndex: Int = 0 { didSet { update() } }
    var fabSystemImage: String = "plus" { didSet { update() } }
    var fabAccessibilityLabel: String = "Action" { didSet { update() } }
    var accentColor: String? { didSet { update() } }

    let onTabChange = EventDispatcher()
    let onFabPress = EventDispatcher()

    private var iOS26View: UIView?
    var showFab: Bool = true { didSet { update() } }

    public override func didMoveToWindow() {
        super.didMoveToWindow()
        update()
    }

    private func update() {
        guard window != nil else { return }

        if #available(iOS 26.0, *) {
            if iOS26View == nil {
                let view = FabNativeTabsView26(
                    frame: bounds,
                    onTabChange: onTabChange,
                    onFabPress: onFabPress
                )
                view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                addSubview(view)
                iOS26View = view
            }
            (iOS26View as? FabNativeTabsView26)?.update(
                tabs: tabs,
                selectedIndex: selectedIndex,
                fabSystemImage: fabSystemImage,
                fabAccessibilityLabel: fabAccessibilityLabel,
                showFab: showFab
            )
        }
    }
}
