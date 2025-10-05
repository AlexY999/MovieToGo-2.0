import SwiftUI
import UIKit
import Combine

struct AsyncImageView: View {
    let url: URL?
    let placeholder: Image
    let aspectRatio: CGFloat?
    let contentMode: ContentMode

    @ObservedObject private var loader: ImageLoader

    init(
        url: URL?,
        placeholder: Image = Image(systemName: "photo"),
        aspectRatio: CGFloat? = nil,
        contentMode: ContentMode = .fill
    ) {
        self.url = url
        self.placeholder = placeholder
        self.aspectRatio = aspectRatio
        self.contentMode = contentMode
        self.loader = ImageLoader(url: url)
    }

    var body: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Group {
                            if loader.isLoading {
                                ActivityIndicator(style: .medium)
                            } else {
                                placeholder
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray)
                            }
                        }
                    )
            }
        }
        .if(aspectRatio != nil) { view in
            view.aspectRatio(aspectRatio!, contentMode: .fit)
        }
    }
}

class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var isLoading = false

    private var cancellable: AnyCancellable?
    private let url: URL?

    init(url: URL?) {
        self.url = url
        loadImage()
    }

    deinit {
        cancellable?.cancel()
    }

    private func loadImage() {
        guard let url = url else { return }

        isLoading = true

        cancellable = URLSession.shared.dataTaskPublisher(for: url)
            .map { UIImage(data: $0.data) }
            .replaceError(with: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.image = image
                self?.isLoading = false
            }
    }
}

extension View {
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

struct ActivityIndicator: UIViewRepresentable {
    let style: UIActivityIndicatorView.Style

    func makeUIView(context: Context) -> UIActivityIndicatorView {
        let indicator = UIActivityIndicatorView(style: style)
        indicator.startAnimating()
        return indicator
    }

    func updateUIView(_ uiView: UIActivityIndicatorView, context: Context) {
        uiView.style = style
    }
}
