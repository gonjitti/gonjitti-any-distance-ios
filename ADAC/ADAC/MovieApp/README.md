# 映画アプリ (Movie App)

このディレクトリには、映画のあらすじ、評価、レビューを閲覧できるアプリのコードが含まれています。

## 構造

### Models
- `Movie.swift` - 映画データモデル
- `Review.swift` - レビューデータモデル

### Services
- `MovieService.swift` - 映画データを取得するサービス層

### Views
- `MovieListView.swift` - 映画一覧画面
- `MovieDetailView.swift` - 映画詳細画面（あらすじ、評価、レビュー）

### App Entry Point
- `MovieApp.swift` - アプリのエントリーポイント

## 機能

1. **映画一覧表示**
   - 人気の映画を一覧表示
   - 各映画のポスター、タイトル、公開年、評価を表示

2. **映画検索**
   - 映画タイトルで検索可能

3. **映画詳細**
   - バックドロップ画像
   - 映画タイトルと基本情報
   - 評価（星の数と評価数）
   - あらすじ
   - ジャンル
   - ユーザーレビュー

## API統合

現在はモックデータを使用していますが、本番環境では[The Movie Database (TMDb) API](https://www.themoviedb.org/documentation/api)を使用できます。

APIキーを取得するには：
1. [TMDb](https://www.themoviedb.org/)でアカウントを作成
2. APIキーを申請
3. `MovieService.swift`の`apiKey`をあなたのAPIキーに置き換える

## 使用方法

アプリを起動すると、映画一覧画面が表示されます。映画をタップすると、詳細画面が表示されます。

## カスタマイズ

- モックデータは`MovieService.swift`の`fetchMockMovies()`と`fetchMockReviews()`で定義されています
- UIのカスタマイズは各Viewファイルで行えます
- 言語設定はAPIリクエストの`language`パラメータで変更できます（現在は日本語：`ja-JP`）
