//
//  MyApp.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI

@main
struct MyApp: App {
    // The welcome splash is shown on the FIRST launch only; once the user has
    // seen it, the flag persists and later launches go straight to the app.
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false

    var body: some Scene {
        WindowGroup {
            if hasLaunchedBefore {
//                RootView()
            } else {
                SplashView {
                    hasLaunchedBefore = true
                }
            }
        }
    }
}
