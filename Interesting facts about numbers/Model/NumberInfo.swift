//
//  NumberInfo.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 16.09.25.
//

import Foundation

enum NumberKind: Equatable {
    case specific(Int64)
    case random
}

struct NumberInfo: Equatable {
    let kind: NumberKind
    let fact: String
}
