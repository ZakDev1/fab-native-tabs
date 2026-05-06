import SwiftUI
import UIKit

@available(iOS 26.0, *)
struct FabBarRepresentable<Value: Hashable>: UIViewRepresentable {
    var tabs: [FabBarTab<Value>]
    var action: FabBarAction?  // ← optional

    @Binding var activeTab: Value

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> GlassTabBarView {
        let images = tabs.compactMap { _ in
            UIImage(systemName: "circle")
        }
        let control = TabBarSegmentedControl(items: images)
        control.showsLargeContentViewer = false
        let selectedIndex = tabs.firstIndex { $0.value == activeTab } ?? 0
        control.selectedSegmentIndex = selectedIndex

        configureSegmentContent(on: control)
        control.selectedSegmentTintColor = segmentTintColor(for: control.traitCollection)

        control.addTarget(context.coordinator, action: #selector(context.coordinator.tabSelected(_:)), for: .valueChanged)

        let coordinator = context.coordinator
        control.onReselect = { [weak coordinator] index in
            guard let coordinator else { return }
            if index >= 0 && index < coordinator.parent.tabs.count {
                coordinator.parent.tabs[index].onReselect?()
            }
        }

        let container = GlassTabBarView(
            segmentedControl: control,
            tabCount: tabs.count,
            action: action  // ← pass optional through
        )

        return container
    }

    func updateUIView(_ uiView: GlassTabBarView, context: Context) {
        context.coordinator.parent = self

        let control = uiView.segmentedControl
        control.selectedSegmentTintColor = segmentTintColor(for: uiView.traitCollection)

        let currentTabValues = tabs.map(\.value)
        if currentTabValues != context.coordinator.previousTabValues {
            context.coordinator.previousTabValues = currentTabValues

            control.removeAllSegments()
            for _ in tabs {
                control.insertSegment(
                    with: UIImage(systemName: "circle"),
                    at: control.numberOfSegments,
                    animated: false
                )
            }

            configureSegmentContent(on: control)
            uiView.updateTabCount(tabs.count)
        }

        let newIndex = tabs.firstIndex { $0.value == activeTab } ?? 0
        if control.selectedSegmentIndex != newIndex {
            control.selectedSegmentIndex = newIndex
        }

        if uiView.tintAdjustmentMode == .normal, let tint = uiView.tintColor {
            let concreteAccentColor = UIColor(cgColor: tint.cgColor)
            control.activeTintColor = concreteAccentColor
        }
    }

    private func configureSegmentContent(on control: TabBarSegmentedControl) {
        for (index, tab) in tabs.enumerated() {
            control.setTitle(tab.title, forSegmentAt: index)
        }

        let baseViews = tabs.map(makeContentView)
        let accentViews = tabs.map(makeContentView)
        control.configureContentViews(baseViews, accentViews: accentViews)

        for index in 0..<tabs.count {
            control.setWidth(tabs.count < 3 ? Constants.fewTabsSegmentWidth : 0, forSegmentAt: index)
        }
    }

    private func makeContentView(for tab: FabBarTab<Value>) -> TabItemContentView {
        if let imageName = tab.image {
            TabItemContentView(title: tab.title, imageName: imageName, imageBundle: tab.imageBundle)
        } else {
            TabItemContentView(title: tab.title, symbolName: tab.systemImage ?? "")
        }
    }

    private func segmentTintColor(for traitCollection: UITraitCollection) -> UIColor {
        switch traitCollection.userInterfaceStyle {
        case .dark:
            return .label.withAlphaComponent(0.15)
        default:
            return .label.withAlphaComponent(0.08)
        }
    }

    @MainActor
    class Coordinator: NSObject {
        var parent: FabBarRepresentable<Value>
        var previousTabValues: [Value]

        init(parent: FabBarRepresentable<Value>) {
            self.parent = parent
            self.previousTabValues = parent.tabs.map(\.value)
        }

        @objc func tabSelected(_ control: UISegmentedControl) {
            let index = control.selectedSegmentIndex
            if index >= 0 && index < parent.tabs.count {
                parent.activeTab = parent.tabs[index].value
            }
        }
    }
}
