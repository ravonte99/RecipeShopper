//
//  PlanView.swift
//  RecipeShopper
//
//  Created by RecipeShopper on 11/30/25.
//

import SwiftUI

struct PlanView: View {
    @EnvironmentObject var appState: AppState
    @State private var isGenerating = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(appState.days, id: \.self) { day in
                        DayCard(day: day)
                    }
                }
                .padding()
                .padding(.bottom, 60)
            }
            .navigationTitle("Weekly Plan")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: generateList) {
                        if isGenerating {
                            ProgressView()
                        } else {
                            HStack {
                                Image(systemName: "sparkles")
                                Text("Make List")
                            }
                        }
                    }
                    .disabled(isGenerating)
                }
            }
        }
    }
    
    private func generateList() {
        isGenerating = true
        let allMeals = appState.meals.values.flatMap { $0 }.map { $0.name }
        
        Task {
            do {
                let items = try await APIService.shared.generateList(meals: allMeals, apiKey: appState.apiKey.isEmpty ? nil : appState.apiKey)
                DispatchQueue.main.async {
                    appState.groceryList = items
                    isGenerating = false
                    // Could switch tab here if possible, or show alert
                }
            } catch {
                print("Error generating list: \(error)")
                isGenerating = false
            }
        }
    }
}

struct DayCard: View {
    let day: String
    @EnvironmentObject var appState: AppState
    @State private var newMealName = ""
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(day.uppercased())
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .padding(.leading, 4)
            
            VStack {
                if let meals = appState.meals[day], !meals.isEmpty {
                    ForEach(meals) { meal in
                        HStack {
                            if meal.isUrl {
                                Link(meal.name, destination: URL(string: meal.name) ?? URL(string: "https://google.com")!)
                                    .foregroundColor(.blue)
                                    .lineLimit(1)
                            } else {
                                Text(meal.name)
                                    .foregroundColor(.primary)
                            }
                            Spacer()
                            Button(action: {
                                deleteMeal(meal)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.gray.opacity(0.5))
                            }
                        }
                        .padding(.vertical, 4)
                        Divider()
                    }
                } else {
                    Text("No meals planned")
                        .font(.callout)
                        .italic()
                        .foregroundColor(.gray.opacity(0.5))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                }
                
                HStack {
                    TextField("Add recipe URL or name...", text: $newMealName)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.subheadline)
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                        .onSubmit(addMeal)
                    
                    Button(action: addMeal) {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.black)
                            .cornerRadius(8)
                    }
                }
                .padding(.top, 8)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
    
    private func addMeal() {
        guard !newMealName.isEmpty else { return }
        
        // Check if it's a URL to scrape first
        if newMealName.lowercased().hasPrefix("http") {
             let url = newMealName
             // Optimistically add
             appState.addMeal(day: day, name: url)
             newMealName = ""
             
             Task {
                 do {
                     let scraped = try await APIService.shared.scrapeRecipe(url: url)
                     // Update the meal name with the title if desired, or keep URL
                     // For now, we just keep the URL as the ID but maybe store title separately in a real app
                     print("Scraped: \(scraped.title)")
                 } catch {
                     print("Scrape failed: \(error)")
                 }
             }
        } else {
            appState.addMeal(day: day, name: newMealName)
            newMealName = ""
        }
    }
    
    private func deleteMeal(_ meal: Meal) {
        if let index = appState.meals[day]?.firstIndex(where: { $0.id == meal.id }) {
            appState.meals[day]?.remove(at: index)
        }
    }
}

#Preview {
    PlanView().environmentObject(AppState())
}

