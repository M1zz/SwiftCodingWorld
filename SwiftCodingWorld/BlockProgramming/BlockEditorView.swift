import SwiftUI

// MARK: - Block Palette V2
struct BlockPaletteV2: View {
    let availableBlocks: [BlockKind]
    let onBlockTap: (BlockKind) -> Void
    var customBlockStore: CustomBlockStore? = nil
    var onCustomBlockTap: ((CustomBlockDefinition) -> Void)? = nil
    var onCreateCustomBlock: (() -> Void)? = nil
    @ObservedObject var dragState = DragState.shared
    
    var body: some View {
        VStack(spacing: 0) {
            // 헤더
            HStack {
                Text("블록")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // 블록 목록 (스크롤)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    // 🌟 내 블록 (최상단)
                    if let store = customBlockStore {
                        HStack {
                            CategoryHeader(title: "내 블록", color: .teal)
                            Spacer()
                            if let onCreate = onCreateCustomBlock {
                                Button(action: onCreate) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.teal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        if store.definitions.isEmpty {
                            Text("블록을 조합해 나만의 블록을 만들어보세요")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(store.definitions) { definition in
                                CustomBlockPaletteItem(
                                    definition: definition,
                                    onTap: { onCustomBlockTap?(definition) }
                                )
                            }
                        }
                        
                        Divider().padding(.vertical, 4)
                    }
                    
                    // 동작 블록
                    let actionBlocks = availableBlocks.filter { $0.category == .action }
                    if !actionBlocks.isEmpty {
                        CategoryHeader(title: "동작", color: .blue)
                        ForEach(actionBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 제어 블록
                    let controlBlocks = availableBlocks.filter { $0.category == .control }
                    if !controlBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "제어", color: .orange)
                        ForEach(controlBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 함수 블록
                    let functionBlocks = availableBlocks.filter { $0.category == .function }
                    if !functionBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "함수", color: .pink)
                        ForEach(functionBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 변수 블록
                    let variableBlocks = availableBlocks.filter { $0.category == .variable }
                    if !variableBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "변수", color: .indigo)
                        ForEach(variableBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 기타 블록
                    let utilityBlocks = availableBlocks.filter { $0.category == .utility }
                    if !utilityBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "기타", color: .mint)
                        ForEach(utilityBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                }
                .padding(10)
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
    }
}

// MARK: - Block Code Area V2
struct BlockCodeAreaV2: View {
    @ObservedObject var program: BlockProgram
    @ObservedObject var dragState = DragState.shared
    var customBlockStore: CustomBlockStore? = nil
    
    @State private var isTargeted = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("코드")
                    .font(.system(size: 13, weight: .bold))
                
                Spacer()
                
                if !program.blocks.isEmpty {
                    Button(action: { program.clear() }) {
                        Label("전체 삭제", systemImage: "trash")
                            .font(.system(size: 11))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    DropTargetArea(
                        program: program,
                        targetChildren: $program.blocks,
                        insertIndex: 0,
                        label: "여기에 드롭",
                        customBlockStore: customBlockStore
                    )
                    
                    if program.blocks.isEmpty && !dragState.isDragging {
                        VStack(spacing: 12) {
                            Image(systemName: "square.stack.3d.up.slash")
                                .font(.system(size: 32))
                                .foregroundColor(.secondary.opacity(0.5))
                            
                            Text("블록을 클릭하거나 드래그하세요")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        ForEach(Array(program.blocks.enumerated()), id: \.element.id) { index, block in
                            if block.kind.isControl {
                                ControlBlockView(block: block, program: program, onRemove: {
                                    program.removeBlock(id: block.id)
                                }, customBlockStore: customBlockStore)
                            } else {
                                CommandBlockView(block: block, onRemove: {
                                    program.removeBlock(id: block.id)
                                })
                            }
                            
                            DropTargetArea(
                                program: program,
                                targetChildren: $program.blocks,
                                insertIndex: index + 1,
                                label: "여기에 드롭",
                                customBlockStore: customBlockStore
                            )
                        }
                    }
                }
                .padding(12)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .onDrop(of: [.text], isTargeted: $isTargeted) { providers in
                handleDrop()
                return true
            }
        }
    }
    
    private func handleDrop() {
        if let existingId = dragState.draggingBlockId {
            if let block = program.findBlock(id: existingId) {
                program.removeBlock(id: existingId)
                program.blocks.append(block)
            }
        } else if let customId = dragState.draggingCustomBlockId,
                  let store = customBlockStore,
                  let definition = store.definitions.first(where: { $0.id == customId }) {
            for codableBlock in definition.blocks {
                program.blocks.append(codableBlock.toCommandBlock())
            }
        } else if let kind = dragState.draggingKind {
            program.addBlock(kind)
        }
        dragState.endDragging()
    }
}

// MARK: - Block Editor V2
struct BlockEditorV2: View {
    @ObservedObject var program: BlockProgram
    let availableBlocks: [BlockKind]
    let isRunning: Bool
    var customBlockStore: CustomBlockStore? = nil
    var onCreateCustomBlock: (() -> Void)? = nil
    
    init(program: BlockProgram, availableBlocks: [BlockKind] = [.moveForward, .turnLeft, .collectGem], isRunning: Bool = false, customBlockStore: CustomBlockStore? = nil, onCreateCustomBlock: (() -> Void)? = nil) {
        self.program = program
        self.availableBlocks = availableBlocks
        self.isRunning = isRunning
        self.customBlockStore = customBlockStore
        self.onCreateCustomBlock = onCreateCustomBlock
    }
    
    var body: some View {
        HSplitView {
            BlockPaletteV2(
                availableBlocks: availableBlocks,
                onBlockTap: { kind in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        program.addBlock(kind)
                    }
                },
                customBlockStore: customBlockStore,
                onCustomBlockTap: { definition in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        program.addCustomBlock(definition)
                    }
                },
                onCreateCustomBlock: onCreateCustomBlock
            )
            .frame(minWidth: 160, idealWidth: 200, maxWidth: 250)
            .disabled(isRunning)
            .opacity(isRunning ? 0.5 : 1)
            
            BlockCodeAreaV2(program: program, customBlockStore: customBlockStore)
                .frame(minWidth: 200)
                .disabled(isRunning)
                .opacity(isRunning ? 0.7 : 1)
        }
    }
}

// MARK: - Preview
#Preview {
    let program = BlockProgram()
    program.addBlock(.moveForward)
    program.addBlock(.repeatTimes)
    
    return BlockEditorV2(
        program: program,
        availableBlocks: [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .repeatWhile, .ifThen, .ifElse, .defineFunction, .callFunction, .setVariable, .wait, .printMessage],
        customBlockStore: CustomBlockStore()
    )
    .frame(width: 550, height: 500)
}
