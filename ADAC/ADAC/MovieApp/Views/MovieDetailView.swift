// Licensed under the Any Distance Source-Available License
//
//  MovieDetailView.swift
//  ADAC
//
//  Movie detail view with synopsis, ratings, and reviews
//

import SwiftUI

struct MovieDetailView: View {
    let movieId: Int
    @StateObject private var viewModel: MovieDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(movieId: Int) {
        self.movieId = movieId
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(movieId: movieId))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Backdrop Image
                if let movie = viewModel.movie {
                    ZStack(alignment: .bottom) {
                        if let backdropURL = movie.backdropURL {
                            AsyncImage(url: backdropURL) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                            }
                            .frame(height: 250)
                            .clipped()
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 250)
                        }

                        LinearGradient(
                            gradient: Gradient(colors: [.clear, .black]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 250)
                    }

                    // Movie Info
                    VStack(alignment: .leading, spacing: 16) {
                        // Title
                        Text(movie.title)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)

                        // Rating and Release Info
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(movie.formattedRating)
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }

                            if let year = movie.releaseYear {
                                Text(year)
                                    .foregroundColor(.gray)
                            }

                            if let detail = viewModel.movieDetail, let runtime = detail.runtime {
                                Text("\(runtime)分")
                                    .foregroundColor(.gray)
                            }
                        }

                        // Vote Count
                        Text("\(movie.voteCount)件の評価")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Divider()
                            .background(Color.gray)
                            .padding(.vertical, 8)

                        // Synopsis Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("あらすじ")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Text(movie.overview)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(4)
                        }

                        // Genres
                        if let detail = viewModel.movieDetail, let genres = detail.genres, !genres.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("ジャンル")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.top, 8)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(genres) { genre in
                                            Text(genre.name)
                                                .font(.caption)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color.blue.opacity(0.3))
                                                .foregroundColor(.white)
                                                .cornerRadius(16)
                                        }
                                    }
                                }
                            }
                        }

                        Divider()
                            .background(Color.gray)
                            .padding(.vertical, 16)

                        // Reviews Section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("レビュー")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)

                                Spacer()

                                Text("\(viewModel.reviews.count)件")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            if viewModel.isLoadingReviews {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else if viewModel.reviews.isEmpty {
                                Text("レビューはまだありません")
                                    .font(.body)
                                    .foregroundColor(.gray)
                                    .padding(.vertical, 20)
                            } else {
                                ForEach(viewModel.reviews) { review in
                                    ReviewCardView(review: review)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .background(Color.black)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadMovieDetails()
        }
    }
}

struct ReviewCardView: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // Author Avatar
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 40, height: 40)

                    if let avatarURL = review.authorDetails?.avatarURL {
                        AsyncImage(url: avatarURL) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Image(systemName: "person.fill")
                                .foregroundColor(.white)
                        }
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                    } else {
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.author)
                        .font(.headline)
                        .foregroundColor(.white)

                    if let date = review.formattedDate {
                        Text(date)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

                if let rating = review.authorDetails?.rating {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", rating))
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                }
            }

            Text(review.content)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(10)
                .lineSpacing(4)
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .cornerRadius(12)
    }
}

@MainActor
class MovieDetailViewModel: ObservableObject {
    @Published var movie: Movie?
    @Published var movieDetail: MovieDetail?
    @Published var reviews: [Review] = []
    @Published var isLoadingReviews = false
    @Published var errorMessage: String?

    private let movieId: Int
    private let movieService = MovieService.shared

    init(movieId: Int) {
        self.movieId = movieId
    }

    func loadMovieDetails() async {
        // Load basic movie info from mock data
        let mockMovies = movieService.fetchMockMovies()
        movie = mockMovies.first { $0.id == movieId }

        // Load reviews
        isLoadingReviews = true
        reviews = movieService.fetchMockReviews(for: movieId)
        isLoadingReviews = false

        // In production with API:
        // do {
        //     movieDetail = try await movieService.fetchMovieDetail(id: movieId)
        //     reviews = try await movieService.fetchMovieReviews(movieId: movieId)
        // } catch {
        //     errorMessage = error.localizedDescription
        // }
    }
}

struct MovieDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            MovieDetailView(movieId: 1)
        }
    }
}
