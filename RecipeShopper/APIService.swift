//
//  APIService.swift
//  RecipeShopper
//
//  Created by RecipeShopper on 11/30/25.
//

import Foundation

class APIService: ObservableObject {
    static let shared = APIService()
    
    // Replace with your local IP if testing on device, or localhost if simulator
    private let baseURL = "http://127.0.0.1:8000"
    
    func scrapeRecipe(url: String) async throws -> ScrapeResponse {
        let endpoint = "\(baseURL)/scrape"
        guard let urlObj = URL(string: endpoint) else { throw URLError(.badURL) }
        
        var request = URLRequest(url: urlObj)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ScrapeRequest(url: url)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(ScrapeResponse.self, from: data)
    }
    
    func generateList(meals: [String], apiKey: String?) async throws -> [GroceryItem] {
        let endpoint = "\(baseURL)/generate-list"
        guard let urlObj = URL(string: endpoint) else { throw URLError(.badURL) }
        
        var request = URLRequest(url: urlObj)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = GenerateListRequest(meals: meals, apiKey: apiKey)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(GenerateListResponse.self, from: data)
        return response.items
    }
    
    func getPrices(items: [String]) async throws -> [StorePrice] {
        let endpoint = "\(baseURL)/prices"
        guard let urlObj = URL(string: endpoint) else { throw URLError(.badURL) }
        
        var request = URLRequest(url: urlObj)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = PriceRequest(items: items)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(PriceResponse.self, from: data)
        return response.prices
    }
}

