import SwiftUI

// MARK: - Drop Target Area (확장되는 드롭 영역)
struct DropTargetArea: View {
    @ObservedObject var dragState = DragState.shared
    @ObservedObject var program: BlockProgram
    let targetChildren: Binding<[CommandBlock]>
    let insertIndex: Int
    let label: String
    var customBlockStore: CustomBlockStore? = nil
    
    @State private var isTargeted = false
    
    var body: some View {
        Group {
            if dragState.isDragging {
                RoundedRectangle(cornerRadius: 8)
                    .fill(isTargeted ? Color.accentColor.opacity(0.3) : Color.secondary.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(
                                style: StrokeStyle(lineWidth: 2, dash: [6, 3])
                            )
                            .foregroundColor(isTargeted ? .accentColor : .secondary.opacity(0.4))
                    )
                    .overlay(
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.down.to.line")
                                .font(.system(size: 12))
                            Text(label)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(isTargeted ? .accentColor : .appTextSecondary)
                    )
                    .frame(height: 50)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .onDrop(of: [.text], isTargeted: $isTargeted) { providers in
                        handleDrop()
                        return true
                    }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: dragState.isDragging)
    }
    
    private func handleDrop() {
        if let existingId = dragState.draggingBlockId {
            if let block = program.findBlock(id: existingId) {
                program.removeBlock(id: existingId)
                var arr = targetChildren.wrappedValue
                arr.insert(block, at: min(insertIndex, arr.count))
                targetChildren.wrappedValue = arr
            }
        } else if let customId = dragState.draggingCustomBlockId,
                  let store = customBlockStore,
                  let definition = store.definitions.first(where: { $0.id == customId }) {
            var arr = targetChildren.wrappedValue
            for codableBlock in definition.blocks {
                arr.insert(codableBlock.toCommandBlock(), at: min(insertIndex, arr.count))
            }
            targetChildren.wrappedValue = arr
        } else if let kind = dragState.draggingKind {
            var arr = targetChildren.wrappedValue
            let newBlock = CommandBlock(kind: kind)
            arr.insert(newBlock, at: min(insertIndex, arr.count))
            targetChildren.wrappedValue = arr
        }
        dragState.endDragging()
    }
}

// MARK: - Command Block View (단일 명령 블록)
struct CommandBlockView: View {
    @ObservedObject var block: CommandBlock
    let onRemove: () -> Void
    @ObservedObject var dragState = DragState.shared
    
    @State private var isHovering = false
    @State private var isDragging = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.6))
                .frame(width: 16)
            
            Image(systemName: block.kind.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
            
            Text(blockDisplayText)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            
            extraInputView
            
            Spacer()
            
            if isHovering {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(block.kind.color)
                .shadow(color: block.kind.color.opacity(0.3), radius: 2, y: 1)
        )
        .opacity(isDragging ? 0.5 : 1.0)
        .onHover { isHovering = $0 }
        .onDrag {
            isDragging = true
            dragState.startDraggingExisting(id: block.id, kind: block.kind)
            return NSItemProvider(object: block.id.uuidString as NSString)
        }
        .onChange(of: dragState.isDragging) { _, newValue in
            if !newValue { isDragging = false }
        }
    }
    
    var blockDisplayText: String {
        switch block.kind {
        case .callFunction:
            return "\(block.functionName)()"
        case .setVariable:
            return "\(block.variableName) ←"
        case .changeVariable:
            let sign = block.variableValue >= 0 ? "+" : ""
            return "\(block.variableName) \(sign)"
        case .randomNumber:
            return "무작위 (1~"
        case .say:
            return "말하기:"
        case .wait:
            return "기다리기"
        case .printMessage:
            return "출력:"
        default:
            return block.kind.displayName
        }
    }
    
    @ViewBuilder
    var extraInputView: some View {
        switch block.kind {
        case .setVariable:
            TextField("값", value: $block.variableValue, format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 50)
        case .changeVariable:
            TextField("±", value: $block.variableValue, format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 50)
        case .randomNumber:
            TextField("최대", value: $block.repeatCount, format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 40)
            Text(")")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
        case .say, .printMessage:
            TextField("메시지", text: $block.message)
                .textFieldStyle(.roundedBorder)
                .frame(width: 100)
        case .wait:
            TextField("초", value: $block.waitSeconds, format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 50)
            Text("초")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.8))
        default:
            EmptyView()
        }
    }
}

// MARK: - Control Block View (반복/조건 - 자식 포함)
struct ControlBlockView: View {
    @ObservedObject var block: CommandBlock
    @ObservedObject var program: BlockProgram
    let onRemove: () -> Void
    @ObservedObject var dragState = DragState.shared
    var customBlockStore: CustomBlockStore? = nil
    
    @State private var isHovering = false
    @State private var isDragging = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 헤더
            HStack(spacing: 8) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 16)
                
                Image(systemName: block.kind.icon)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                
                Text(headerText)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                
                headerInputView
                
                Spacer()
                
                if isHovering {
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(block.kind.color)
            
            // 자식 블록 영역 (then)
            VStack(alignment: .leading, spacing: 4) {
                DropTargetArea(
                    program: program,
                    targetChildren: $block.children,
                    insertIndex: 0,
                    label: "여기에 드롭",
                    customBlockStore: customBlockStore
                )
                
                ForEach(Array(block.children.enumerated()), id: \.element.id) { index, child in
                    if child.kind.isControl {
                        ControlBlockView(block: child, program: program, onRemove: {
                            block.children.removeAll { $0.id == child.id }
                        }, customBlockStore: customBlockStore)
                    } else {
                        CommandBlockView(block: child, onRemove: {
                            block.children.removeAll { $0.id == child.id }
                        })
                    }
                    
                    DropTargetArea(
                        program: program,
                        targetChildren: $block.children,
                        insertIndex: index + 1,
                        label: "여기에 드롭",
                        customBlockStore: customBlockStore
                    )
                }
                
                if block.children.isEmpty && !dragState.isDragging {
                    Text("블록을 여기에 드래그하세요")
                        .font(.system(size: 11))
                        .foregroundColor(.appTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
            }
            .padding(8)
            .background(block.kind.color.opacity(0.15))
            .padding(.leading, 16)
            
            // else 영역
            if block.kind.hasElse {
                HStack {
                    Text("아니면")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(block.kind.color.opacity(0.8))
                
                VStack(alignment: .leading, spacing: 4) {
                    DropTargetArea(
                        program: program,
                        targetChildren: $block.elseChildren,
                        insertIndex: 0,
                        label: "여기에 드롭",
                        customBlockStore: customBlockStore
                    )
                    
                    ForEach(Array(block.elseChildren.enumerated()), id: \.element.id) { index, child in
                        if child.kind.isControl {
                            ControlBlockView(block: child, program: program, onRemove: {
                                block.elseChildren.removeAll { $0.id == child.id }
                            }, customBlockStore: customBlockStore)
                        } else {
                            CommandBlockView(block: child, onRemove: {
                                block.elseChildren.removeAll { $0.id == child.id }
                            })
                        }
                        
                        DropTargetArea(
                            program: program,
                            targetChildren: $block.elseChildren,
                            insertIndex: index + 1,
                            label: "여기에 드롭",
                            customBlockStore: customBlockStore
                        )
                    }
                    
                    if block.elseChildren.isEmpty && !dragState.isDragging {
                        Text("블록을 여기에 드래그하세요")
                            .font(.system(size: 11))
                            .foregroundColor(.appTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                }
                .padding(8)
                .background(block.kind.color.opacity(0.1))
                .padding(.leading, 16)
            }
            
            // 닫는 바
            HStack { Spacer() }
                .frame(height: 6)
                .background(block.kind.color)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(block.kind.color, lineWidth: 2)
        )
        .opacity(isDragging ? 0.5 : 1.0)
        .onHover { isHovering = $0 }
        .onDrag {
            isDragging = true
            dragState.startDraggingExisting(id: block.id, kind: block.kind)
            return NSItemProvider(object: block.id.uuidString as NSString)
        }
        .onChange(of: dragState.isDragging) { _, newValue in
            if !newValue { isDragging = false }
        }
    }
    
    var headerText: String {
        switch block.kind {
        case .defineFunction:
            return "함수"
        default:
            return block.kind.displayName
        }
    }
    
    @ViewBuilder
    var headerInputView: some View {
        switch block.kind {
        case .repeatTimes:
            Stepper(value: $block.repeatCount, in: 1...99) {
                Text("[\(block.repeatCount)번]")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .frame(width: 120)
        case .repeatWhile, .ifThen, .ifElse:
            Picker("", selection: $block.condition) {
                ForEach(ConditionType.allCases, id: \.self) { cond in
                    Text(cond.displayName).tag(cond)
                }
            }
            .labelsHidden()
            .frame(width: 140)
        case .defineFunction:
            TextField("이름", text: $block.functionName)
                .textFieldStyle(.roundedBorder)
                .frame(width: 100)
        default:
            EmptyView()
        }
    }
}

// MARK: - Category Header
struct CategoryHeader: View {
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.appTextSecondary)
        }
    }
}

// MARK: - Palette Block V2 (드래그 가능)
struct PaletteBlockV2: View {
    let kind: BlockKind
    let action: () -> Void
    @ObservedObject var dragState = DragState.shared
    
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: kind.icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(kind.color)
                .cornerRadius(6)
            
            Text(kind.displayName)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            Image(systemName: "plus.circle.fill")
                .foregroundColor(kind.color)
                .opacity(isHovering ? 1 : 0.5)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovering ? kind.color.opacity(0.1) : Color.clear)
        )
        .onHover { isHovering = $0 }
        .onTapGesture { action() }
        .onDrag {
            dragState.startDragging(kind: kind)
            return NSItemProvider(object: kind.rawValue as NSString)
        }
    }
}

// MARK: - Custom Block Palette Item
struct CustomBlockPaletteItem: View {
    let definition: CustomBlockDefinition
    let onTap: () -> Void
    @ObservedObject var dragState = DragState.shared
    
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: definition.icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(definition.colorValue)
                .cornerRadius(6)
            
            Text(definition.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            Text("\(definition.blocks.count)")
                .font(.system(size: 10))
                .foregroundColor(.appTextSecondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.2))
                .cornerRadius(4)
            
            Image(systemName: "plus.circle.fill")
                .foregroundColor(definition.colorValue)
                .opacity(isHovering ? 1 : 0.5)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovering ? definition.colorValue.opacity(0.1) : Color.clear)
        )
        .onHover { isHovering = $0 }
        .onTapGesture { onTap() }
        .onDrag {
            dragState.startDraggingCustom(customId: definition.id)
            return NSItemProvider(object: definition.id.uuidString as NSString)
        }
    }
}
