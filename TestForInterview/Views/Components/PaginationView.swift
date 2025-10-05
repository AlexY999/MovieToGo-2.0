import UIKit

protocol PaginationViewDelegate: AnyObject {
    func paginationView(_ view: PaginationView, didSelectPage page: Int)
}

class PaginationView: UIView {

    weak var delegate: PaginationViewDelegate?

    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 20
        stack.alignment = .center
        stack.distribution = .equalSpacing
        return stack
    }()

    private var currentPage: Int = 1
    private var totalPages: Int = 1
    private var pageButtons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            stackView.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    func configure(currentPage: Int, totalPages: Int) {
        self.currentPage = currentPage
        self.totalPages = totalPages

        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        pageButtons.removeAll()

        let pagesToShow = getPagesToShow()

        for pageNumber in pagesToShow {
            if pageNumber == -1 {
                let label = UILabel()
                label.text = "..."
                label.font = .systemFont(ofSize: 16, weight: .medium)
                label.textColor = .secondaryLabel
                label.textAlignment = .center
                label.translatesAutoresizingMaskIntoConstraints = false
                stackView.addArrangedSubview(label)

                NSLayoutConstraint.activate([
                    label.widthAnchor.constraint(equalToConstant: 14),
                    label.heightAnchor.constraint(equalToConstant: 48)
                ])
            } else {
                let button = createPageButton(for: pageNumber)
                stackView.addArrangedSubview(button)
                pageButtons.append(button)
            }
        }
    }

    private func getPagesToShow() -> [Int] {
        if totalPages <= 5 {
            return Array(1...totalPages)
        }

        if currentPage <= 2 {
            return [1, 2, 3, 4, -1, totalPages]
        } else if currentPage >= totalPages - 1 {
            return [1, -1, totalPages - 3, totalPages - 2, totalPages - 1, totalPages]
        } else if currentPage == 3 {
            return [1, 2, 3, 4, -1, totalPages]
        } else if currentPage == totalPages - 2 {
            return [1, -1, totalPages - 3, totalPages - 2, totalPages - 1, totalPages]
        } else {
            return [1, -1, currentPage - 1, currentPage, currentPage + 1, -1, totalPages]
        }
    }


    private func createPageButton(for page: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("\(page)", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.tag = page

        let isSelected = page == currentPage

        if isSelected {
            button.backgroundColor = .systemYellow
            button.setTitleColor(.black, for: .normal)
        } else {
            button.backgroundColor = .systemBackground
            button.setTitleColor(.label, for: .normal)
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor.separator.cgColor
        }

        button.layer.cornerRadius = 24
        button.clipsToBounds = true

        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 48),
            button.heightAnchor.constraint(equalToConstant: 48)
        ])

        button.addTarget(self, action: #selector(pageButtonTapped(_:)), for: .touchUpInside)

        return button
    }

    @objc private func pageButtonTapped(_ sender: UIButton) {
        let page = sender.tag

        guard page != currentPage else { return }
        
        delegate?.paginationView(self, didSelectPage: page)
        configure(currentPage: page, totalPages: totalPages)

        UIView.animate(withDuration: 0.2) {
            sender.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        } completion: { _ in
            UIView.animate(withDuration: 0.2) {
                sender.transform = .identity
            }
        }
    }
}
