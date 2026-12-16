import SwiftUI
import UIKit

final class PriorityDotView: UIView {
    var dotColor: UIColor = .gray {
        didSet { backgroundColor = dotColor }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.width / 2
    }
}

struct PriorityDot: UIViewRepresentable {
    let color: UIColor
    let diameter: CGFloat

    func makeUIView(context: Context) -> PriorityDotView {
        let view = PriorityDotView()
        view.dotColor = color
        return view
    }

    func updateUIView(_ view: PriorityDotView, context: Context) {
        view.dotColor = color
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: PriorityDotView, context: Context) -> CGSize? {
        CGSize(width: diameter, height: diameter)
    }
}
