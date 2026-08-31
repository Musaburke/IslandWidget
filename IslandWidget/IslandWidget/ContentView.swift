//
//  ContentView.swift
//  IslandWidget
//

import SwiftUI
import ActivityKit

struct ContentView: View {
    @State private var currentActivity: Activity<IslandWidgetExtensionAttributes>? = nil

    var body: some View {
        VStack(spacing: 20) {
            Text("Katana Island")
                .font(.title)
                .bold()

            Button("Start Live Activity") {
                startActivity()
            }
            .buttonStyle(.borderedProminent)

            Button("Toggle Sword Glint") {
                toggleSword()
            }
            .buttonStyle(.bordered)

            Button("Toggle Petals") {
                togglePetals()
            }
            .buttonStyle(.bordered)
            .tint(.pink)

            Button("End Live Activity") {
                endActivity()
            }
            .buttonStyle(.bordered)
            .tint(.red)
        }
        .padding()
    }

    func startActivity() {
        let attributes = IslandWidgetExtensionAttributes(name: "Katana Island")
        let initialState = IslandWidgetExtensionAttributes.ContentState(swordActive: false, petalsVisible: false)

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil)
            )
            currentActivity = activity
            print("Started activity: \(activity.id)")
        } catch {
            print("Error starting activity: \(error)")
        }
    }

    func toggleSword() {
        guard let activity = currentActivity else { return }
        Task {
            let current = activity.content.state
            let newState = IslandWidgetExtensionAttributes.ContentState(swordActive: !current.swordActive, petalsVisible: current.petalsVisible)
            await activity.update(.init(state: newState, staleDate: nil))
        }
    }

    func togglePetals() {
        guard let activity = currentActivity else { return }
        Task {
            let current = activity.content.state
            let newState = IslandWidgetExtensionAttributes.ContentState(swordActive: current.swordActive, petalsVisible: !current.petalsVisible)
            await activity.update(.init(state: newState, staleDate: nil))
        }
    }

    func endActivity() {
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }
}

#Preview {
    ContentView()
}
