import Foundation
import CoreData
import UIKit
import FinanceCore

@MainActor final class CoreDataLedger: LedgerRepository {
    let container: NSPersistentContainer
    init(inMemory: Bool = false) throws {
        let model = NSManagedObjectModel()
        func entity(_ name: String, _ properties: [(String, NSAttributeType)]) -> NSEntityDescription {
            let e = NSEntityDescription(); e.name = name; e.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
            e.properties = properties.map { name, type in
                let a = NSAttributeDescription(); a.name = name; a.attributeType = type; a.isOptional = false; return a
            }
            return e
        }
        model.entities = [
            entity("EntryRecord", [("id", .UUIDAttributeType), ("title", .stringAttributeType), ("cents", .integer64AttributeType), ("category", .stringAttributeType), ("date", .dateAttributeType), ("note", .stringAttributeType)]),
            entity("BudgetRecord", [("id", .UUIDAttributeType), ("category", .stringAttributeType), ("limitCents", .integer64AttributeType), ("month", .dateAttributeType)]),
            entity("SettingsRecord", [("currency", .stringAttributeType)])
        ]
        container = NSPersistentContainer(name: "FinoraLedger", managedObjectModel: model)
        let description = NSPersistentStoreDescription()
        description.shouldAddStoreAsynchronously = false
        if inMemory { description.type = NSInMemoryStoreType }
        else {
            let root = NSPersistentContainer.defaultDirectoryURL()
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true, attributes: nil)
            description.url = root.appendingPathComponent("FinoraLedger.sqlite")
            description.setOption(FileProtectionType.completeUntilFirstUserAuthentication.rawValue as NSString, forKey: NSPersistentStoreFileProtectionKey)
        }
        container.persistentStoreDescriptions = [description]
        var failure: Error?
        container.loadPersistentStores { _, error in failure = error }
        if let failure { throw failure }
        container.viewContext.undoManager = nil
    }
    private var context: NSManagedObjectContext { container.viewContext }
    private func rows(_ entity: String) throws -> [NSManagedObject] {
        try context.fetch(NSFetchRequest<NSManagedObject>(entityName: entity))
    }
    private enum StorageError: Error { case corrupted }
    func load() throws -> LedgerSnapshot {
        let entries = try rows("EntryRecord").map { row -> Entry in
            guard let id = row.value(forKey: "id") as? UUID, let title = row.value(forKey: "title") as? String,
                  let cents = row.value(forKey: "cents") as? NSNumber, let raw = row.value(forKey: "category") as? String,
                  let category = LedgerCategory(rawValue: raw), let date = row.value(forKey: "date") as? Date,
                  let note = row.value(forKey: "note") as? String else { throw StorageError.corrupted }
            return Entry(id: id, title: title, cents: cents.int64Value, category: category, date: date, note: note)
        }
        let budgets = try rows("BudgetRecord").map { row -> Budget in
            guard let id = row.value(forKey: "id") as? UUID, let raw = row.value(forKey: "category") as? String,
                  let category = LedgerCategory(rawValue: raw), let cents = row.value(forKey: "limitCents") as? NSNumber,
                  let month = row.value(forKey: "month") as? Date else { throw StorageError.corrupted }
            return Budget(id: id, category: category, limitCents: cents.int64Value, month: month)
        }
        let savedCurrency = try rows("SettingsRecord").first?.value(forKey: "currency") as? String
        let snapshot = LedgerSnapshot(entries: entries.sorted { $0.date > $1.date }, budgets: budgets, currency: savedCurrency.flatMap(LedgerCurrency.init(rawValue:)) ?? .USD)
        try LedgerRules.validate(snapshot)
        return snapshot
    }
    func save(_ snapshot: LedgerSnapshot) throws {
        try LedgerRules.validate(snapshot)
        do {
            for name in ["EntryRecord", "BudgetRecord", "SettingsRecord"] {
                for row in try rows(name) { context.delete(row) }
            }
            func insert(_ entity: String, _ values: [String: Any]) {
                let row = NSEntityDescription.insertNewObject(forEntityName: entity, into: context)
                for (name, value) in values { row.setValue(value, forKey: name) }
            }
            for e in snapshot.entries {
                insert("EntryRecord", ["id": e.id, "title": e.title, "cents": e.cents, "category": e.category.rawValue, "date": e.date, "note": e.note])
            }
            for b in snapshot.budgets {
                insert("BudgetRecord", ["id": b.id, "category": b.category.rawValue, "limitCents": b.limitCents, "month": b.month])
            }
            insert("SettingsRecord", ["currency": snapshot.currency.rawValue])
            try context.save()
        } catch { context.rollback(); throw error }
    }
}
