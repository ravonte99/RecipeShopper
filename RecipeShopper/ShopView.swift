//
//  ShopView.swift
//  RecipeShopper
//
//  Created by RecipeShopper on 11/30/25.
//

import SwiftUI

struct ShopView: View {
    @EnvironmentObject var appState: AppState
    @State private var shoppingStatus: ShoppingStatus = .idle
    @State private var logs: [String] = []
    
    enum ShoppingStatus {
        case idle, connecting, browsing, adding, complete
    }
    
    var body: some View {
        NavigationView {
            if shoppingStatus != .idle {
                ShoppingSimulationView(status: $shoppingStatus, logs: $logs)
            } else {
                VStack {
                    if appState.groceryList.isEmpty {
                        EmptyStateView()
                    } else {
                        List {
                            ForEach(appState.groceryList) { item in
                                HStack {
                                    Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(item.isChecked ? .green : .gray)
                                        .onTapGesture {
                                            appState.toggleItem(id: item.id)
                                        }
                                    
                                    Text(item.name)
                                        .strikethrough(item.isChecked)
                                        .foregroundColor(item.isChecked ? .gray : .primary)
                                    
                                    Spacer()
                                    
                                    Text(item.category)
                                        .font(.caption2)
                                        .padding(4)
                                        .background(Color.gray.opacity(0.1))
                                        .cornerRadius(4)
                                }
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                        
                        Button(action: startShopping) {
                            HStack {
                                Image(systemName: "cart.fill")
                                Text("Shop at Store Near Me")
                                Spacer()
                                Image(systemName: "arrow.right")
                            }
                            .padding()
                            .foregroundColor(.white)
                            .background(Color.blue)
                            .cornerRadius(12)
                            .padding()
                        }
                    }
                }
                .navigationTitle("Grocery List")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: shareList) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }
    
    private func startShopping() {
        shoppingStatus = .connecting
        logs = ["Initializing Shopping Agent...", "Locating nearest store..."]
        
        // Simulation Logic
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            shoppingStatus = .browsing
            logs.append(contentsOf: ["Connected to Kroger API...", "Searching for items..."])
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
            shoppingStatus = .adding
            logs.append(contentsOf: ["Found: Pasta ($1.99)", "Adding to Cart...", "Found: Sauce ($3.50)"])
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) {
            Task {
                do {
                    let items = appState.groceryList.map { $0.name }
                    let prices = try await APIService.shared.getPrices(items: items)
                    DispatchQueue.main.async {
                        appState.storePrices = prices
                        logs.append("Comparison Complete.")
                        shoppingStatus = .complete
                    }
                } catch {
                    print("Price fetch failed: \(error)")
                    shoppingStatus = .idle // Revert on error
                }
            }
        }
    }
    
    private func shareList() {
        let text = appState.groceryList.map { "- \($0.name)" }.joined(separator: "\n")
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(av, animated: true, completion: nil)
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            Text("Your list is empty")
                .font(.headline)
                .foregroundColor(.gray)
            Text("Plan some meals to get started!")
                .font(.subheadline)
                .foregroundColor(.gray.opacity(0.8))
        }
        .padding()
    }
}

struct ShoppingSimulationView: View {
    @Binding var status: ShopView.ShoppingStatus
    @Binding var logs: [String]
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(status == .complete ? Color.green.opacity(0.1) : Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: iconForStatus(status))
                    .font(.system(size: 50))
                    .foregroundColor(status == .complete ? .green : .blue)
            }
            .padding(.bottom, 20)
            
            Text(status == .complete ? "Comparison Ready!" : "AI Agent Shopping")
                .font(.title2)
                .bold()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(logs, id: \.self) { log in
                        Text("> \(log)")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.green)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .frame(height: 200)
            .background(Color.black.opacity(0.9))
            .cornerRadius(12)
            .padding()
            
            if status == .complete {
                VStack(spacing: 12) {
                    ForEach(appState.storePrices) { price in
                        HStack {
                            Text(price.storeName)
                                .bold()
                            Spacer()
                            Text(String(format: "$%.2f", price.totalPrice))
                                .foregroundColor(.green)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(radius: 2)
                    }
                }
                .padding()
                
                Button("Back to List") {
                    status = .idle
                }
                .padding()
            }
            
            Spacer()
        }
    }
    
    private func iconForStatus(_ status: ShopView.ShoppingStatus) -> String {
        switch status {
        case .connecting: return "network"
        case .browsing: return "magnifyingglass"
        case .adding: return "cart.badge.plus"
        case .complete: return "checkmark"
        default: return "cart"
        }
    }
}

