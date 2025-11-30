//
//  ContentView.swift
//  RecipeShopper
//
//  Created by Ravonte Campbell on 11/29/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()
    
    var body: some View {
        TabView {
            PlanView()
                .environmentObject(appState)
                .tabItem {
                    Label("Plan", systemImage: "calendar")
                }
            
            ShopView()
                .environmentObject(appState)
                .tabItem {
                    Label("Shop", systemImage: "cart")
                }
            
            SettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
}
