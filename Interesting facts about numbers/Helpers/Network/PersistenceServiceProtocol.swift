//
//  PersistenceServiceProtocol.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 20.09.25.
//

import Foundation

protocol PersistenceServiceProtocol {
    func fetchAll() -> [NumberInfo]
    func save(_ numberInfo: NumberInfo)
}
