import UIKit

struct MultiColorTextStyle {
    var textColor: UIColor
    var accentTextColor: UIColor
    var font: UIFont
}

struct AccentTextModel {
    let text: String
    let accents: [String]
}

extension UILabel {
    func bind(
        model: AccentTextModel,
        with style: MultiColorTextStyle
    ) {
        let attributedString = NSAttributedString(
            string: model.text,
            attributes: [.foregroundColor: style.textColor,
                         .font: style.font]
        )

        let highlightingAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: style.accentTextColor
        ]

        let decorators = model.accents.map {
            HighlightingAttributedStringDecorator(
                pattern: $0,
                attributes: highlightingAttributes,
                includeSeparator: true
            )
        }

        attributedText = CompoundAttributedStringDecorator(decorators: decorators)
            .decorate(attributedString: attributedString)
    }

    func bindLearnMore(
        learnMoreText: String,
        in text: String? = nil,
        style: Style,
        showsChevron: Bool = true
    ) {
        let text = text ?? learnMoreText

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let attributedString = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: style.font,
                .paragraphStyle: paragraphStyle,
                .foregroundColor: style.textColor
            ]
        )

        if let range = text.range(of: learnMoreText) {
            let nsRange = NSRange(range, in: text)
            var nsRangeLength = nsRange.length

            if showsChevron {
                let attachment = createChevronAttachment(font: font)
                attributedString.append(attachment)
                nsRangeLength += 1
            }

            attributedString.addAttribute(
                .foregroundColor,
                value: R.color.colorButtonTextAccent(),
                range: NSRange(location: nsRange.location, length: nsRangeLength)
            )
        }

        attributedText = attributedString
    }

    private func createChevronAttachment(font: UIFont) -> NSAttributedString {
        let size = CGSize(width: font.lineHeight, height: font.lineHeight)
        let imageAttachment = NSTextAttachment()
        imageAttachment.image = R.image.iconLinkChevron()

        let centerImageY = 2 * font.descender - size.height / 2 + font.capHeight
        imageAttachment.bounds = CGRect(origin: .init(x: 0, y: centerImageY), size: size)

        return NSAttributedString(attachment: imageAttachment)
    }
}
