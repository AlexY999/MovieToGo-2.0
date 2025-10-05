import SwiftUI

struct MovieDetailsView: View {
    @ObservedObject private var viewModel: MovieDetailsViewModel
    @Environment(\.presentationMode) var presentationMode

    init(movieId: Int) {
        _viewModel = ObservedObject(wrappedValue: MovieDetailsViewModel(movieId: movieId))
    }

    private var bottomInset: CGFloat {
        UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                if #available(iOS 14.0, *) {
                    Color(.appBackground)
                        .ignoresSafeArea()
                } else {
                    Color(.appBackground)
                        .edgesIgnoringSafeArea(.all)
                }

                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {

                            posterView(screenWidth: geometry.size.width)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 4)

                            Text("Rating: \(viewModel.formattedRating)")
                                .font(.roboto(size: 12, weight: .semibold))
                                .foregroundColor(Color(.appText))
                                .frame(maxWidth: .infinity, alignment: .center)

                            if let movie = viewModel.movieDetails {
                                Text(movie.overview)
                                    .font(.roboto(size: 14))
                                    .foregroundColor(Color(.appText))
                                    .lineSpacing(3)
                                    .padding(.horizontal, 16)

                                Text(viewModel.formattedReleaseDate)
                                    .font(.roboto(size: 13))
                                    .foregroundColor(Color(.appText).opacity(0.6))
                                    .padding(.horizontal, 16)
                                    .padding(.top, 4)
                            }

                            FavoriteButton(
                                isFavorite: viewModel.isFavorite,
                                tap: {
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                                        viewModel.toggleFavorite()
                                    }
                                }
                            )
                            .padding(.horizontal, 16)
                            .padding(.bottom, 8 + geometry.safeAreaInsets.bottom)
                            .opacity(viewModel.movieDetails == nil ? 0 : 1)
                        }
                    }
                }
            }
        }
        .onAppear { self.viewModel.loadMovieDetails() }
    }

    @ViewBuilder
    private func posterView(screenWidth: CGFloat) -> some View {
        let corner: CGFloat = 16
        let maxWidth = min(screenWidth - 120, 250)

        if let url = viewModel.backdropURL ?? viewModel.posterURL {
            AsyncImageView(
                url: url,
                placeholder: Image(systemName: "photo"),
                contentMode: .fill
            )
            .aspectRatio(2/3, contentMode: .fit)
            .frame(width: maxWidth, height: 358)
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
        }
    }
}

private struct FavoriteButton: View {
    let isFavorite: Bool
    let tap: () -> Void

    var body: some View {
        Button(action: tap) {
            Text(isFavorite ? "Remove from favorites" : "Add to favorites")
                .font(.roboto(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 56)
        }
        .foregroundColor(isFavorite ? Color(.appText) : Color(.appText))
        .background(isFavorite ? Color(.appBackground) : Color(.appFavorite))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(isFavorite ? Color.primary.opacity(0.25) : .clear, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(isFavorite ? 0 : 0.08), radius: 10, x: 0, y: 6)
        .scaleEffect(1.0)
    }
}


#if DEBUG
import SwiftUI

struct MovieDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationView { MovieDetailsView(movieId: 238) }
                .previewDisplayName("Light")

            NavigationView { MovieDetailsView(movieId: 238) }
                .environment(\.colorScheme, .dark)
                .previewDisplayName("Dark")
        }
    }
}
#endif
