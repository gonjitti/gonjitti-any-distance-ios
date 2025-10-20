// Licensed under the Any Distance Source-Available License
//
//  MovieApp.swift
//  ADAC
//
//  Movie App Entry Point
//

import SwiftUI

@main
struct MovieAppMain: App {
    var body: some Scene {
        WindowGroup {
            MovieListView()
                .preferredColorScheme(.dark)
        }
    }
}
