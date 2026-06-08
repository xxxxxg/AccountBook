//
//  CoreDataStack.swift
//  AccountBook
//

import CoreData

/// CoreData 栈：加载模型、提供主线程上下文与保存入口
final class CoreDataStack {

    static let shared = CoreDataStack()

    let persistentContainer: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    private init() {
        persistentContainer = NSPersistentContainer(name: "AccountBook")
        persistentContainer.loadPersistentStores { _, error in
            if let error = error as NSError? {
                assertionFailure("CoreData load error: \(error), \(error.userInfo)")
            }
        }
        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func saveIfNeeded() {
        let context = viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("CoreData save error: \(error)")
        }
    }
}
