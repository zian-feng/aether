//
//  AetherApp.swift
//  Aether
//
//  Created by Dao Feng on 2026-12-04.
//

import SwiftUI

@main
struct AetherApp: App {
    var body: some Scene {
        MenuBarExtra("Aether", systemImage: "bubble.left.and.bubble.right.fill") {
            Button("Quit Aether") { NSApplication.shared.terminate(nil) }
        }
    }
}
