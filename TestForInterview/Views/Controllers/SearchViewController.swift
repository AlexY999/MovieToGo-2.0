import UIKit
import SwiftUI

class SearchViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var resultsLabel: UILabel!
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        indicator.color = .systemGray
        return indicator
    }()

    private let viewModel = SearchViewModel()
    private let collectionManager = MovieCollectionManager()
        
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupViewModel()
        setupNavigationBar()
    }
        
    private func setupUI() {
        view.backgroundColor = .appBackground

        searchTextField.placeholder = "Search"
        searchTextField.text = ""
        searchTextField.addTarget(self, action: #selector(searchTextDidChange), for: .editingChanged)
        searchTextField.delegate = self
        configureSearchField(searchTextField)

        collectionManager.setupCollectionView(
            collectionView,
            dataProvider: viewModel,
            navigationController: navigationController
        )
        collectionView.keyboardDismissMode = .onDrag

        resultsLabel.text = "Search results (0)"
        resultsLabel.textColor = .appText

        collectionManager.setupLoadingIndicator(loadingIndicator, in: view)
    }
    
    private func configureSearchField(_ tf: UITextField) {
        tf.backgroundColor = UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return UIColor(hex: "1E1E1E")
            default:
                return UIColor(hex: "F5F5F5")
            }
        }
        tf.layer.cornerRadius = 10
        tf.layer.masksToBounds = true
        tf.borderStyle = .none
        tf.textColor = .appText
        tf.font = .roboto(size: 17)
        tf.clearButtonMode = .whileEditing
        tf.returnKeyType = .search

        tf.attributedPlaceholder = NSAttributedString(
            string: tf.placeholder ?? "Search",
            attributes: [.foregroundColor: UIColor.appText.withAlphaComponent(0.5)]
        )

        let iconView = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        iconView.tintColor = .appText.withAlphaComponent(0.5)
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        let leftContainer = UIView()
        leftContainer.translatesAutoresizingMaskIntoConstraints = false
        leftContainer.addSubview(iconView)

        NSLayoutConstraint.activate([
            leftContainer.widthAnchor.constraint(equalToConstant: 40),
            leftContainer.heightAnchor.constraint(equalToConstant: 44),

            iconView.centerYAnchor.constraint(equalTo: leftContainer.centerYAnchor),
            iconView.leadingAnchor.constraint(equalTo: leftContainer.leadingAnchor, constant: 12),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20)
        ])

        tf.leftView = leftContainer
        tf.leftViewMode = .always

        let rightPadding = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
        tf.rightView = rightPadding
        tf.rightViewMode = .always
    }

    @objc private func searchTextDidChange() {
        guard let query = searchTextField.text else { return }
        
        if query.isEmpty || query.count < 3{
            viewModel.clearResults()
            return
        }
        
        showLoadingIndicator()
        viewModel.search(query: query)
    }

    private func setupNavigationBar() {
        title = "Search"
        navigationController?.setNavigationBarHidden(false, animated: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        navigationController?.navigationBar.prefersLargeTitles = false
    }

    private func setupViewModel() {
        viewModel.delegate = self
    }

    private func showLoadingIndicator() {
        collectionManager.showLoading()
    }

    private func hideLoadingIndicator() {
        collectionManager.hideLoading()
    }
}

extension SearchViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

extension SearchViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if viewModel.shouldLoadMore(at: indexPath.item) {
            viewModel.loadMoreResults()
        }
    }
}

extension SearchViewController: SearchViewModelDelegate {

    func didUpdateSearchResults() {
        hideLoadingIndicator()
        collectionView.reloadData()
        resultsLabel.text = "Search results (\(viewModel.totalResults))"
    }

    func didFailWithError(_ error: Error) {
        hideLoadingIndicator()
    }
}
