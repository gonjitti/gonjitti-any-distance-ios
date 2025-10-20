// Licensed under the Any Distance Source-Available License
//
//  MovieService.swift
//  ADAC
//
//  Service for fetching movie data
//

import Foundation

class MovieService: ObservableObject {
    static let shared = MovieService()

    private let baseURL = "https://api.themoviedb.org/3"
    // Note: In production, this should be stored securely and not committed to git
    // For demo purposes, we'll use a mock API key placeholder
    private let apiKey = "TMDB_API_KEY_PLACEHOLDER"

    @Published var isLoading = false
    @Published var errorMessage: String?

    private init() {}

    func fetchPopularMovies() async throws -> [Movie] {
        let endpoint = "\(baseURL)/movie/popular?api_key=\(apiKey)&language=ja-JP&page=1"
        guard let url = URL(string: endpoint) else {
            throw MovieServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MovieServiceError.serverError
        }

        let decoder = JSONDecoder()
        let moviesResponse = try decoder.decode(MoviesResponse.self, from: data)
        return moviesResponse.results
    }

    func fetchMovieDetail(id: Int) async throws -> MovieDetail {
        let endpoint = "\(baseURL)/movie/\(id)?api_key=\(apiKey)&language=ja-JP"
        guard let url = URL(string: endpoint) else {
            throw MovieServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MovieServiceError.serverError
        }

        let decoder = JSONDecoder()
        return try decoder.decode(MovieDetail.self, from: data)
    }

    func fetchMovieReviews(movieId: Int) async throws -> [Review] {
        let endpoint = "\(baseURL)/movie/\(movieId)/reviews?api_key=\(apiKey)&language=en-US&page=1"
        guard let url = URL(string: endpoint) else {
            throw MovieServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MovieServiceError.serverError
        }

        let decoder = JSONDecoder()
        let reviewsResponse = try decoder.decode(ReviewsResponse.self, from: data)
        return reviewsResponse.results
    }

    func searchMovies(query: String) async throws -> [Movie] {
        guard !query.isEmpty else { return [] }

        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let endpoint = "\(baseURL)/search/movie?api_key=\(apiKey)&language=ja-JP&query=\(encodedQuery)&page=1"
        guard let url = URL(string: endpoint) else {
            throw MovieServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MovieServiceError.serverError
        }

        let decoder = JSONDecoder()
        let moviesResponse = try decoder.decode(MoviesResponse.self, from: data)
        return moviesResponse.results
    }

    // Mock data for testing without API key
    func fetchMockMovies() -> [Movie] {
        return [
            Movie(
                id: 1,
                title: "スパイダーマン: ノー・ウェイ・ホーム",
                originalTitle: "Spider-Man: No Way Home",
                overview: "ピーター・パーカーの正体がスパイダーマンであることが明かされ、彼の人生は大きく変わってしまう。魔法の力を借りて時間を巻き戻そうとするが、予期せぬ事態が発生する。",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2021-12-15",
                voteAverage: 8.4,
                voteCount: 15000,
                popularity: 5000.0,
                adult: false,
                genreIds: [28, 12, 878]
            ),
            Movie(
                id: 2,
                title: "トップガン マーヴェリック",
                originalTitle: "Top Gun: Maverick",
                overview: "伝説のパイロット、ピート・マーヴェリック・ミッチェルが、若きエリートパイロットたちを訓練する任務に就く。危険なミッションに挑む中で、過去と向き合うことになる。",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2022-05-27",
                voteAverage: 8.5,
                voteCount: 12000,
                popularity: 4500.0,
                adult: false,
                genreIds: [28, 18]
            ),
            Movie(
                id: 3,
                title: "君の名は。",
                originalTitle: "Your Name",
                overview: "東京の高校生・瀧と田舎町に住む女子高生・三葉。二人は夢の中でお互いの体が入れ替わっていることに気づく。不思議な体験を通じて、二人の運命が複雑に絡み合っていく。",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2016-08-26",
                voteAverage: 8.5,
                voteCount: 9000,
                popularity: 3500.0,
                adult: false,
                genreIds: [16, 18, 10749]
            ),
            Movie(
                id: 4,
                title: "インセプション",
                originalTitle: "Inception",
                overview: "他人の夢に潜入して秘密を盗み出すスペシャリスト、コブ。彼に与えられた最後の任務は、アイデアを植え付けるという前代未聞の「インセプション」だった。",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2010-07-16",
                voteAverage: 8.8,
                voteCount: 30000,
                popularity: 5500.0,
                adult: false,
                genreIds: [28, 878, 53]
            )
        ]
    }

    func fetchMockReviews(for movieId: Int) -> [Review] {
        return [
            Review(
                id: "1",
                author: "映画ファン",
                authorDetails: AuthorDetails(name: "映画ファン", username: "movie_fan", avatarPath: nil, rating: 9.0),
                content: "素晴らしい映画でした！ストーリーが非常に魅力的で、キャストの演技も素晴らしかったです。特にアクションシーンは息をのむほどでした。",
                createdAt: "2024-01-15T10:30:00.000Z",
                updatedAt: nil,
                url: nil
            ),
            Review(
                id: "2",
                author: "シネマ評論家",
                authorDetails: AuthorDetails(name: "シネマ評論家", username: "cinema_critic", avatarPath: nil, rating: 8.5),
                content: "視覚効果とストーリーテリングが見事に融合した作品。監督の才能が光る一作です。ただし、一部のシーンはもう少し短くできたかもしれません。",
                createdAt: "2024-01-20T14:45:00.000Z",
                updatedAt: nil,
                url: nil
            ),
            Review(
                id: "3",
                author: "Movie Lover",
                authorDetails: AuthorDetails(name: "Movie Lover", username: "movielover123", avatarPath: nil, rating: 10.0),
                content: "今年のベスト映画の一つ！感動的で、何度も見返したくなる作品です。友人にも強くおすすめしています。",
                createdAt: "2024-02-01T18:20:00.000Z",
                updatedAt: nil,
                url: nil
            )
        ]
    }
}

struct MoviesResponse: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

enum MovieServiceError: Error, LocalizedError {
    case invalidURL
    case serverError
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "無効なURLです"
        case .serverError:
            return "サーバーエラーが発生しました"
        case .decodingError:
            return "データの解析に失敗しました"
        }
    }
}
