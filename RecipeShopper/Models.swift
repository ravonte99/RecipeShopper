//
//  Models.swift
//  RecipeShopper
//
//  Created by RecipeShopper on 11/30/25.
//

import Foundation

struct Meal: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var day: String // "Monday", "Tuesday", etc.
    var isUrl: Bool {
        name.lowercased().hasPrefix("http")
    }
}

struct GroceryItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var category: String
    var isChecked: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case name, category
    }
}

struct StorePrice: Identifiable, Codable {
    var id = UUID()
    let storeName: String
    let totalPrice: Double
    let missedItems: [String]
    
    enum CodingKeys: String, CodingKey {
        case storeName = "store_name"
        case totalPrice = "total_price"
        case missedItems = "missed_items"
    }
}

// API Request/Response Models

struct ScrapeRequest: Codable {
    let url: String
}

struct ScrapeResponse: Codable {
    let title: String
    let ingredients: [String]
}

struct GenerateListRequest: Codable {
    let meals: [String]
    let apiKey: String?
    
    enum CodingKeys: String, CodingKey {
        case meals
        case apiKey = "api_key"
    }
}

struct GenerateListResponse: Codable {
    let items: [GroceryItem]
}

struct PriceRequest: Codable {
    let items: [String]
}

struct PriceResponse: Codable {
    let prices: [StorePrice]
}

