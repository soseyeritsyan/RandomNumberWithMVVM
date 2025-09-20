//
//  NumbersServiceProtocol.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 20.09.25.
//


import Foundation

protocol NumbersServiceProtocol {
    func fetchFact(for number: Int) async throws -> String?
    func fetchRandomFact() async throws -> String?
}
