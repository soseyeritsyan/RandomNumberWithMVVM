//
//  CoreDataManager.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 16.09.25.
//


import CoreData

final class CoreDataManager {
    static let shared = CoreDataManager()
    
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "Interesting_facts_about_numbers")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data error: \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error to save in coredata")
            }
        }
    }
    
    func saveNumber(_ number: NumberInfo) {
        switch number.kind {
        case .specific(let value):
            let entity = NumberInfoEntity(context: context)
            entity.number = value
            entity.fact = number.fact
            saveContext()
        case .random:
            // Do nothing
            break
        }
    }

    
    func fetchData() -> [NumberInfo] {
        let request: NSFetchRequest<NumberInfoEntity> = NumberInfoEntity.fetchRequest()
        do {
            let results = try context.fetch(request)
            return results.map {
                NumberInfo(kind: .specific($0.number), fact: $0.fact ?? "")
            }
        } catch {
            print("Fetch error: \(error)")
            return []
        }
    }
}


extension CoreDataManager: PersistenceServiceProtocol {
    func fetchAll() -> [NumberInfo] {
        return CoreDataManager.shared.fetchData()
    }

    func save(_ numberInfo: NumberInfo) {
        CoreDataManager.shared.saveNumber(numberInfo)
    }
}
