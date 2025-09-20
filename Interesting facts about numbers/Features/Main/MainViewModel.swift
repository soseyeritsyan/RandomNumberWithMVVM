//
//  MainViewModel.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 20.09.25.
//


import Foundation

@MainActor
class MainViewModel {
    var onLoadingChange: ((Bool) -> Void)?
    var onDataUpdated: (() -> Void)?
    var onError: ((String) -> Void)?
    var onShowDetail: ((NumberInfo) -> Void)?

    private(set) var numbersInfo: [NumberInfo] = []

    private let service: NumbersServiceProtocol
    private let persistence: PersistenceServiceProtocol

    init(service: NumbersServiceProtocol, persistence: PersistenceServiceProtocol) {
        self.service = service
        self.persistence = persistence
    }

    func loadStored() {
        numbersInfo = persistence.fetchAll()
        onDataUpdated?()
    }

    // Fetch fact for provided number (creates task internally)
    func fetchFact(for number: Int) {
        onLoadingChange?(true)

        Task { [weak self] in
            guard let self = self else { return }
            defer {
                DispatchQueue.main.async { [weak self] in
                    self?.onLoadingChange?(false)
                }
            }

            do {
                let maybeFact = try await self.service.fetchFact(for: number)
                guard let fact = maybeFact else {
                    DispatchQueue.main.async { [weak self] in
                        self?.onError?("No fact returned")
                    }
                    return
                }

                let numberInfo = NumberInfo(kind: .specific(Int64(number)), fact: fact)
                // persist & update model
                self.persistence.save(numberInfo)
                self.numbersInfo.append(numberInfo)

                DispatchQueue.main.async {
                    self.onDataUpdated?()
                    self.onShowDetail?(numberInfo)
                }
            } catch {
                DispatchQueue.main.async {
                    self.onError?(error.localizedDescription)
                }
            }
        }
    }

    func fetchRandomFact() {
        Task { [weak self] in
            guard let self = self else { return }
            do {
                let randomFact = try await self.service.fetchRandomFact()
                if let fact = randomFact {
                    print("Random Fact: \(fact)")
                    DispatchQueue.main.async {
                        self.onShowDetail?(NumberInfo(kind: .random, fact: fact))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.onError?(error.localizedDescription)
                }
            }
        }
    }
}
