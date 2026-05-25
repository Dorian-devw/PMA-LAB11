//
//  lab11_SwiftData_SwiftUIApp.swift
//  lab11_SwiftData_SwiftUI
//
//  Created by Tecsup on 25/05/26.
//

import SwiftUI
import SwiftData

@main
struct lab11_SwiftData_SwiftUIApp: App {
    var body: some Scene {
        WindowGroup {
            ProductoView()
        }
        .modelContainer(ModelContainerProvider.shared.container)
    }
}
