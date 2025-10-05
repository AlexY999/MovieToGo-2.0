import UIKit

class PaginationFooterView: UICollectionReusableView {
    static let reuseIdentifier = "PaginationFooterView"

    weak var delegate: PaginationViewDelegate?

    private let paginationView = PaginationView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .systemBackground

        paginationView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(paginationView)

        NSLayoutConstraint.activate([
            paginationView.leadingAnchor.constraint(equalTo: leadingAnchor),
            paginationView.trailingAnchor.constraint(equalTo: trailingAnchor),
            paginationView.topAnchor.constraint(equalTo: topAnchor),
            paginationView.bottomAnchor.constraint(equalTo: bottomAnchor),
            paginationView.heightAnchor.constraint(equalToConstant: 68)
        ])
    }

    func configure(currentPage: Int, totalPages: Int) {
        paginationView.configure(currentPage: currentPage, totalPages: totalPages)
        paginationView.delegate = delegate
    }
}
