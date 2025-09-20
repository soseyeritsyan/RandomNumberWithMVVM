//
//  DetailViewModel.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 20.09.25.
//


import Foundation

final class DetailViewModel {
    private let numberInfo: NumberInfo

    var numberText: String {
        switch numberInfo.kind {
        case .specific(let n):
            return "\(n)"
        case .random:
            return "Random"
        }
    }

    var factText: String {
        return numberInfo.fact
    }

    init(numberInfo: NumberInfo) {
        self.numberInfo = numberInfo
    }
}
