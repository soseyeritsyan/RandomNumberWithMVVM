//
//  NumbersApiManager.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 16.09.25.
//

import Foundation

class NumbersApiManager {
    
    private let baseURL = "http://numbersapi.com"
    private let randomPath = "random/math"
    static let shared = NumbersApiManager()
    
    private init() {}
    
    func fetchFactFor(number: Int) async throws -> String? {
        let urlString = "\(baseURL)/\(number)"
        guard let url = URL(string: urlString) else { return nil }
        let (data, _) = try await URLSession.shared.data(from: url)
        return String(data: data, encoding: .utf8)
    }
    
    func fetchRandom() async throws -> String? {
        let urlString = "\(baseURL)/\(randomPath)"
        guard let url = URL(string: urlString) else { return nil }
        let (data, _) = try await URLSession.shared.data(from: url)
        return String(data: data, encoding: .utf8)
    }
}

extension NumbersApiManager: NumbersServiceProtocol {
    func fetchFact(for number: Int) async throws -> String? {
        return try await NumbersApiManager.shared.fetchFactFor(number: number)
    }
    func fetchRandomFact() async throws -> String? {
        return try await NumbersApiManager.shared.fetchRandom()
    }
}
