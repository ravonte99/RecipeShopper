//
//  AppState.swift
//  RecipeShopper
//
//  Created by RecipeShopper on 11/30/25.
//

import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var meals: [String: [Meal]] = [
        "Monday": [], "Tuesday": [], "Wednesday": [], "Thursday": [],
        "Friday": [], "Saturday": [], "Sunday": []
    ]
    @Published var groceryList: [GroceryItem] = []
    @Published var apiKey: String = ""
    @Published var storePrices: [StorePrice] = []
    
    let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    
    func addMeal(day: String, name: String) {
        guard !name.isEmpty else { return }
        meals[day]?.append(Meal(name: name, day: day))
    }
    
    func removeMeal(day: String, at offsets: IndexSet) {
        meals[day]?.remove(atOffsets: offsets)
    }
    
    func toggleItem(id: UUID) {
        if let index = groceryList.firstIndex(where: { $0.id == id }) {
            groceryList[index].isChecked.toggle()
        }
    }
}

