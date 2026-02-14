import SwiftUI

// MARK: - Custom Block Store
class CustomBlockStore: ObservableObject {
    @Published var definitions: [CustomBlockDefinition] = []
    
    private let saveKey = "CustomBlockDefinitions"
    
    init() {
        load()
    }
    
    func add(_ definition: CustomBlockDefinition) {
        definitions.append(definition)
        save()
    }
    
    func update(_ definition: CustomBlockDefinition) {
        if let index = definitions.firstIndex(where: { $0.id == definition.id }) {
            definitions[index] = definition
            save()
        }
    }
    
    func delete(_ definition: CustomBlockDefinition) {
        definitions.removeAll { $0.id == definition.id }
        save()
    }
    
    func save() {
        if let data = try? JSONEncoder().encode(definitions) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
    
    func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([CustomBlockDefinition].self, from: data) {
            definitions = decoded
        }
    }
}

// MARK: - Drag State (Shared across views)
class DragState: ObservableObject {
    static let shared = DragState()
    
    @Published var isDragging: Bool = false
    @Published var draggingKind: BlockKind?
    @Published var draggingBlockId: UUID?
    @Published var draggingCustomBlockId: UUID?
    
    func startDragging(kind: BlockKind) {
        isDragging = true
        draggingKind = kind
        draggingBlockId = nil
        draggingCustomBlockId = nil
    }
    
    func startDraggingExisting(id: UUID, kind: BlockKind) {
        isDragging = true
        draggingKind = kind
        draggingBlockId = id
        draggingCustomBlockId = nil
    }
    
    func startDraggingCustom(customId: UUID) {
        isDragging = true
        draggingKind = nil
        draggingBlockId = nil
        draggingCustomBlockId = customId
    }
    
    func endDragging() {
        isDragging = false
        draggingKind = nil
        draggingBlockId = nil
        draggingCustomBlockId = nil
    }
}
