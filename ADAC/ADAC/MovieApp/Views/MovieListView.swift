// Licensed under the Any Distance Source-Available License
//
//  MovieListView.swift
//  ADAC
//
//  Main movie list view
//

import SwiftUI

struct MovieListView: View {
    @StateObject private var viewModel = MovieListViewModel()
    @State private var searchText = ""

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                if viewModel.isLoading {
                    ProgressView("読み込み中...")
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .foregroundColor(.white)
                } else if let errorMessage = viewModel.errorMessage {
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        Button("再試行") {
                            Task {
                                await viewModel.loadMovies()
                            }
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .padding()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 20) {
                            ForEach(viewModel.movies) { movie in
                                NavigationLink(destination: MovieDetailView(movieId: movie.id)) {
                                    MovieRowView(movie: movie)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("映画")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.loadMovies()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.white)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "映画を検索")
            .onChange(of: searchText) { newValue in
                Task {
                    if newValue.isEmpty {
                        await viewModel.loadMovies()
                    } else {
                        await viewModel.searchMovies(query: newValue)
                    }
                }
            }
        }
        .task {
            await viewModel.loadMovies()
        }
    }
}

struct MovieRowView: View {
    let movie: Movie

    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            // Poster placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 100, height: 150)

                if let posterURL = movie.posterURL {
                    AsyncImage(url: posterURL) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 100, height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    Image(systemName: "film")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.5))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)

                if let year = movie.releaseYear {
                    Text(year)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.system(size: 14))
                    Text(movie.formattedRating)
                        .font(.subheadline)
                        .foregroundColor(.white)
                    Text("(\(movie.voteCount))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Text(movie.overview)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(3)
                    .padding(.top, 4)
            }

            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .cornerRadius(12)
    }
}

@MainActor
class MovieListViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let movieService = MovieService.shared

    func loadMovies() async {
        isLoading = true
        errorMessage = nil

        // Using mock data for demo purposes
        // In production with a valid API key, use:
        // do {
        //     movies = try await movieService.fetchPopularMovies()
        // } catch {
        //     errorMessage = error.localizedDescription
        // }

        // For now, use mock data
        movies = movieService.fetchMockMovies()
        isLoading = false
    }

    func searchMovies(query: String) async {
        guard !query.isEmpty else {
            await loadMovies()
            return
        }

        isLoading = true
        errorMessage = nil

        // Using mock data filtered by query
        let allMovies = movieService.fetchMockMovies()
        movies = allMovies.filter { movie in
            movie.title.localizedCaseInsensitiveContains(query) ||
            (movie.originalTitle?.localizedCaseInsensitiveContains(query) ?? false)
        }

        isLoading = false
    }
}

struct MovieListView_Previews: PreviewProvider {
    static var previews: some View {
        MovieListView()
    }
}
