import UIKit

class MovieCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "MovieCollectionViewCell"

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!

    private var movieId: Int?
    var onFavoriteToggle: ((Int, Bool) -> Void)?
    private var imageLoadTask: URLSessionDataTask?

    override func awakeFromNib() {
        super.awakeFromNib()
        posterImageView.layer.cornerRadius = 15
        favoriteButton.setTitle(nil, for: .normal)
    }

    @IBAction private func favoriteButtonTapped() {
        guard let movieId = movieId else { return }

        let isFavorite = LocalStorageService.shared.toggleFavorite(movieId: movieId)
        updateFavoriteButton(isFavorite: isFavorite)

        onFavoriteToggle?(movieId, isFavorite)
    }

    func configure(with movie: Movie, isFavorite: Bool) {
        self.movieId = movie.id

        titleLabel.text = movie.title
        ratingLabel.text = "Rating: \(movie.formattedRating)"
        
        if let posterURL = movie.posterURL {
            loadImage(from: posterURL)
        } else {
            posterImageView.image = nil
            posterImageView.backgroundColor = .systemGray5
        }

        updateFavoriteButton(isFavorite: isFavorite)
    }

    private func updateFavoriteButton(isFavorite: Bool) {
        let name = isFavorite ? "Star.Full" : "Star.Empty"
        let image = UIImage(named: name)?.withRenderingMode(.alwaysTemplate)
        favoriteButton.setImage(image, for: .normal)
        favoriteButton.tintColor = isFavorite ? .systemYellow : .white
    }

    private func loadImage(from url: URL) {
        imageLoadTask?.cancel()

        posterImageView.image = nil
        posterImageView.backgroundColor = .systemGray5

        imageLoadTask = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }

            guard let data = data,
                  let image = UIImage(data: data),
                  error == nil else {
                return
            }

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }

                UIView.transition(with: self.posterImageView,
                                  duration: 0.3,
                                  options: .transitionCrossDissolve,
                                  animations: {
                    self.posterImageView.image = image
                }, completion: nil)
            }
        }
        imageLoadTask?.resume()
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        imageLoadTask?.cancel()
        imageLoadTask = nil
        
        posterImageView.image = nil
        titleLabel.text = nil
        ratingLabel.text = nil
        movieId = nil
        posterImageView.backgroundColor = .systemGray5
    }
}
