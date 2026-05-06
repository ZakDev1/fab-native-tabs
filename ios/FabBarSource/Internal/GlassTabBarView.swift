import UIKit

@available(iOS 26.0, *)
final class GlassTabBarView: UIView {
    let containerEffectView: UIVisualEffectView
    let segmentedGlassView: UIVisualEffectView
    let segmentedControl: TabBarSegmentedControl
    let fabGlassView: UIVisualEffectView?
    let fabButton: UIButton?

    private let spacing: CGFloat = Constants.fabSpacing
    private let contentPadding: CGFloat = Constants.contentPadding

    private(set) var tabCount: Int
    private var segmentedTrailingConstraint: NSLayoutConstraint?

    init(
        segmentedControl: TabBarSegmentedControl,
        tabCount: Int,
        action: FabBarAction? = nil  // ← optional
    ) {
        self.segmentedControl = segmentedControl
        self.tabCount = tabCount

        let containerEffect = UIGlassContainerEffect()
        containerEffect.spacing = Constants.fabSpacing
        containerEffectView = UIVisualEffectView(effect: containerEffect)

        let segmentedGlassEffect = UIGlassEffect()
        segmentedGlassEffect.isInteractive = true
        segmentedGlassView = UIVisualEffectView(effect: segmentedGlassEffect)

        // Only create FAB views if action is provided
        if let action = action {
            let fabGlassEffect = UIGlassEffect()
            fabGlassEffect.isInteractive = true
            fabGlassEffect.tintColor = .tintColor
            let glassView = UIVisualEffectView(effect: fabGlassEffect)

            let button = UIButton(type: .system)
            let config = UIImage.SymbolConfiguration(
                pointSize: Constants.fabIconPointSize, weight: .medium)
            let buttonImage = UIImage(systemName: action.systemImage, withConfiguration: config)
            button.setImage(buttonImage, for: .normal)
            button.tintColor = .white
            button.accessibilityLabel = action.accessibilityLabel
            button.accessibilityTraits = .button
            fabGlassView = glassView
            fabButton = button
        } else {
            fabGlassView = nil
            fabButton = nil
        }

        super.init(frame: .zero)

        tintAdjustmentMode = .automatic
        fabGlassView?.tintAdjustmentMode = .automatic
        fabButton?.tintAdjustmentMode = .automatic

        setupViews(action: action)
    }

    private func setupViews(action: FabBarAction?) {
        addSubview(containerEffectView)
        containerEffectView.translatesAutoresizingMaskIntoConstraints = false
        containerEffectView.contentView.addSubview(segmentedGlassView)
        segmentedGlassView.translatesAutoresizingMaskIntoConstraints = false
        segmentedGlassView.contentView.addSubview(segmentedControl)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        let segmentedControlBottomInsetAdjustment: CGFloat = 1

        var constraints: [NSLayoutConstraint] = []

        // Container constraints differ based on whether FAB exists
        if action != nil {
            constraints += [
                containerEffectView.leadingAnchor.constraint(equalTo: leadingAnchor),
                containerEffectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            ]
        } else {
            constraints += [
                containerEffectView.centerXAnchor.constraint(equalTo: centerXAnchor),
                containerEffectView.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor),
            ]
        }

        constraints += [
            containerEffectView.topAnchor.constraint(equalTo: topAnchor),
            containerEffectView.bottomAnchor.constraint(equalTo: bottomAnchor),

            segmentedGlassView.leadingAnchor.constraint(
                equalTo: containerEffectView.contentView.leadingAnchor),
            segmentedGlassView.topAnchor.constraint(
                equalTo: containerEffectView.contentView.topAnchor),
            segmentedGlassView.bottomAnchor.constraint(
                equalTo: containerEffectView.contentView.bottomAnchor),

            segmentedControl.leadingAnchor.constraint(
                equalTo: segmentedGlassView.contentView.leadingAnchor, constant: contentPadding),
            segmentedControl.trailingAnchor.constraint(
                equalTo: segmentedGlassView.contentView.trailingAnchor, constant: -contentPadding),
            segmentedControl.topAnchor.constraint(
                equalTo: segmentedGlassView.contentView.topAnchor, constant: contentPadding),
            segmentedControl.bottomAnchor.constraint(
                equalTo: segmentedGlassView.contentView.bottomAnchor,
                constant: -contentPadding - segmentedControlBottomInsetAdjustment),
        ]

        if let action = action, let fabGlassView = fabGlassView, let fabButton = fabButton {
            containerEffectView.contentView.addSubview(fabGlassView)
            fabGlassView.translatesAutoresizingMaskIntoConstraints = false
            fabGlassView.contentView.addSubview(fabButton)
            fabButton.translatesAutoresizingMaskIntoConstraints = false
            fabButton.addAction(UIAction { _ in action.action() }, for: .touchUpInside)

            constraints += [
                fabGlassView.trailingAnchor.constraint(
                    equalTo: containerEffectView.contentView.trailingAnchor),
                fabGlassView.topAnchor.constraint(
                    equalTo: containerEffectView.contentView.topAnchor),
                fabGlassView.bottomAnchor.constraint(
                    equalTo: containerEffectView.contentView.bottomAnchor),
                fabGlassView.widthAnchor.constraint(equalTo: fabGlassView.heightAnchor),
                fabButton.leadingAnchor.constraint(equalTo: fabGlassView.contentView.leadingAnchor),
                fabButton.trailingAnchor.constraint(
                    equalTo: fabGlassView.contentView.trailingAnchor),
                fabButton.topAnchor.constraint(equalTo: fabGlassView.contentView.topAnchor),
                fabButton.bottomAnchor.constraint(equalTo: fabGlassView.contentView.bottomAnchor),
            ]
        } else {
            constraints.append(
                segmentedGlassView.trailingAnchor.constraint(
                    equalTo: containerEffectView.contentView.trailingAnchor)
            )
        }

        NSLayoutConstraint.activate(constraints)
        segmentedTrailingConstraint = makeSegmentedTrailingConstraint()
        segmentedTrailingConstraint?.isActive = true
    }

    private func makeSegmentedTrailingConstraint() -> NSLayoutConstraint? {
        guard let fabGlassView = fabGlassView else { return nil }
        if tabCount >= 3 {
            return segmentedGlassView.trailingAnchor.constraint(
                equalTo: fabGlassView.leadingAnchor, constant: -spacing)
        } else {
            return segmentedGlassView.trailingAnchor.constraint(
                lessThanOrEqualTo: fabGlassView.leadingAnchor, constant: -spacing)
        }
    }

    func updateTabCount(_ newCount: Int) {
        guard newCount != tabCount else { return }
        tabCount = newCount
        segmentedTrailingConstraint?.isActive = false
        segmentedTrailingConstraint = makeSegmentedTrailingConstraint()
        segmentedTrailingConstraint?.isActive = true
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        segmentedGlassView.cornerConfiguration = .capsule()
        fabGlassView?.cornerConfiguration = .capsule()
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        guard let fabGlassView = fabGlassView else { return }
        let newEffect = UIGlassEffect()
        newEffect.isInteractive = true
        newEffect.tintColor = tintColor
        fabGlassView.effect = newEffect
    }
}
