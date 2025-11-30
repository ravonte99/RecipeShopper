//
//  SettingsView.swift
//  RecipeShopper
//
//  Created by RecipeShopper on 11/30/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("OpenAI Connection")) {
                    SecureField("API Key", text: $appState.apiKey)
                        .textContentType(.password)
                    
                    HStack {
                        Circle()
                            .fill(appState.apiKey.isEmpty ? Color.red : Color.green)
                            .frame(width: 10, height: 10)
                        Text(appState.apiKey.isEmpty ? "Not Configured" : "Ready")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Section(header: Text("Store Preferences")) {
                    HStack {
                        Text("Preferred Chain")
                        Spacer()
                        Text("Kroger")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Budget Limit")
                        Spacer()
                        Text("$150.00")
                            .foregroundColor(.gray)
                    }
                }
                
                Section {
                    Link("View Source Code", destination: URL(string: "https://github.com")!)
                    Text("Version 1.0.0")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView().environmentObject(AppState())
}

