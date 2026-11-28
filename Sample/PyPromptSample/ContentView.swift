//
//  ContentView.swift
//  PyPromptSample
//

import SwiftUI
import SwiftPy
import PyPromptRuntime

struct ContentView: View {
    @State private var name = "Swift"

    var body: some View {
        // src/hello in the app bundle.
        let hello = pyprompt.hello
        Form {
            TextField("Name", text: $name)
            Section("A string from Python") {
                Text(greeting(from: hello))
            }
            Section("A view from Python") {
                if let card: PyObject = try? hello?.card?(name), let view = card.reference.view {
                    view
                } else {
                    Text("hello.card didn't return a view.")
                }
            }
        }
    }

    private func greeting(from hello: PyObject?) -> String {
        guard let greet = hello?.greet else { return "Can't import hello." }
        do {
            return try greet(name)
        } catch {
            return "\(error)"
        }
    }
}
