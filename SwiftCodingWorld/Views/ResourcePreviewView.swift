import SwiftUI
import SceneKit

/// 앱에서 렌더링 가능한 모든 3D 리소스를 미리 볼 수 있는 뷰
struct ResourcePreviewView: View {
    @State private var selectedCategory: ResourceCategory = .tiles
    @State private var searchText = ""

    var body: some View {
        NavigationSplitView {
            // 카테고리 사이드바
            List(ResourceCategory.allCases, id: \.self, selection: $selectedCategory) { category in
                Label(category.displayName, systemImage: category.icon)
                    .tag(category)
            }
            .navigationTitle("리소스 카탈로그")
            .frame(minWidth: 200)
        } detail: {
            // 선택된 카테고리의 리소스 그리드
            ResourceGridView(category: selectedCategory, searchText: searchText)
                .searchable(text: $searchText, prompt: "리소스 검색")
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}

// MARK: - Resource Categories

enum ResourceCategory: String, CaseIterable {
    case tiles = "타일/지형"
    case decorations = "장식 요소"
    case gameObjects = "게임 오브젝트"
    case structures = "건축물"
    case character = "캐릭터"

    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .tiles: return "square.grid.3x3"
        case .decorations: return "leaf.fill"
        case .gameObjects: return "cube.fill"
        case .structures: return "building.2.fill"
        case .character: return "person.fill"
        }
    }
}

// MARK: - Resource Grid View

struct ResourceGridView: View {
    let category: ResourceCategory
    let searchText: String

    private let columns = [
        GridItem(.adaptive(minimum: 200, maximum: 250), spacing: 16)
    ]

    var filteredItems: [ResourceItem] {
        let items = resourceItems(for: category)
        if searchText.isEmpty {
            return items
        }
        return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(filteredItems) { item in
                    ResourceCard(item: item)
                }
            }
            .padding()
        }
        .navigationTitle(category.displayName)
    }

    private func resourceItems(for category: ResourceCategory) -> [ResourceItem] {
        switch category {
        case .tiles:
            return GroundType.allCases.map { groundType in
                ResourceItem(
                    id: "tile_\(groundType.rawValue)",
                    name: groundType.displayName,
                    category: .tiles,
                    creator: { createTilePreview(groundType) }
                )
            }
        case .decorations:
            return [
                ResourceItem(id: "tree_oak", name: "참나무", category: .decorations, creator: { createTreePreview(isOak: true) }),
                ResourceItem(id: "tree_birch", name: "자작나무", category: .decorations, creator: { createTreePreview(isOak: false) }),
                ResourceItem(id: "grass", name: "풀", category: .decorations, creator: createGrassPreview),
                ResourceItem(id: "rock", name: "바위", category: .decorations, creator: createRockPreview),
                ResourceItem(id: "pebble", name: "조약돌", category: .decorations, creator: createPebblePreview),
                ResourceItem(id: "flower_red", name: "빨간 꽃", category: .decorations, creator: { createFlowerPreview(color: .red) }),
                ResourceItem(id: "flower_yellow", name: "노란 꽃", category: .decorations, creator: { createFlowerPreview(color: .yellow) }),
                ResourceItem(id: "flower_purple", name: "보라 꽃", category: .decorations, creator: { createFlowerPreview(color: .purple) }),
                ResourceItem(id: "mushroom", name: "버섯", category: .decorations, creator: createMushroomPreview),
                ResourceItem(id: "crystal_blue", name: "파란 수정", category: .decorations, creator: { createCrystalPreview(color: .cyan) }),
                ResourceItem(id: "crystal_purple", name: "보라 수정", category: .decorations, creator: { createCrystalPreview(color: .purple) }),
                ResourceItem(id: "reeds", name: "갈대", category: .decorations, creator: createReedsPreview),
                ResourceItem(id: "lily", name: "수련", category: .decorations, creator: createWaterLilyPreview),
                ResourceItem(id: "rune", name: "고대 룬", category: .decorations, creator: createRunePreview),
            ]
        case .gameObjects:
            return [
                ResourceItem(id: "gem", name: "보석", category: .gameObjects, creator: createGemPreview),
                ResourceItem(id: "switch_closed", name: "스위치 (닫힘)", category: .gameObjects, creator: { createSwitchPreview(isOpen: false) }),
                ResourceItem(id: "switch_open", name: "스위치 (열림)", category: .gameObjects, creator: { createSwitchPreview(isOpen: true) }),
                ResourceItem(id: "harvestable_tree", name: "채집 가능 나무", category: .gameObjects, creator: createHarvestableTreePreview),
                ResourceItem(id: "harvestable_rock", name: "채집 가능 바위", category: .gameObjects, creator: createHarvestableRockPreview),
            ]
        case .structures:
            return StructureType.allCases.map { structureType in
                ResourceItem(
                    id: "structure_\(structureType.rawValue)",
                    name: structureType.rawValue,
                    category: .structures,
                    creator: { createStructurePreview(structureType) }
                )
            }
        case .character:
            return [
                ResourceItem(id: "player", name: "플레이어 캐릭터", category: .character, creator: createCharacterPreview),
            ]
        }
    }
}

// MARK: - Resource Item Model

struct ResourceItem: Identifiable {
    let id: String
    let name: String
    let category: ResourceCategory
    let creator: () -> SCNNode
}

// MARK: - Resource Card

struct ResourceCard: View {
    let item: ResourceItem
    @State private var scene: SCNScene?

    var body: some View {
        VStack(spacing: 8) {
            // 3D 프리뷰
            if let scene = scene {
                SceneView(
                    scene: scene,
                    options: [.allowsCameraControl, .autoenablesDefaultLighting]
                )
                .frame(height: 200)
                .background(Color.black.opacity(0.05))
                .cornerRadius(8)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 200)
                    .cornerRadius(8)
                    .overlay {
                        ProgressView()
                    }
            }

            // 이름
            Text(item.name)
                .font(.headline)
                .lineLimit(1)

            // 카테고리 태그
            Text(item.category.displayName)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(radius: 2)
        .onAppear {
            createScene()
        }
    }

    private func createScene() {
        let newScene = SCNScene()

        // 오브젝트 생성 및 추가
        let node = item.creator()
        newScene.rootNode.addChildNode(node)

        // 카메라 설정
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 2, y: 2, z: 2)
        cameraNode.look(at: SCNVector3Zero)
        newScene.rootNode.addChildNode(cameraNode)

        // 조명 설정
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.position = SCNVector3(x: 3, y: 3, z: 3)
        newScene.rootNode.addChildNode(lightNode)

        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.color = NSColor(white: 0.3, alpha: 1.0)
        newScene.rootNode.addChildNode(ambientLight)

        scene = newScene
    }
}

// MARK: - Preview Creators (타일)

private func createTilePreview(_ groundType: GroundType) -> SCNNode {
    let tile = SCNBox(width: 1.0, height: 0.3, length: 1.0, chamferRadius: 0.02)
    tile.materials = [TerrainManager.createGroundMaterialStatic(for: groundType)]
    return SCNNode(geometry: tile)
}

// MARK: - Preview Creators (장식)

private func createTreePreview(isOak: Bool) -> SCNNode {
    let container = SCNNode()

    // 나무 기둥
    let trunk = SCNCylinder(radius: 0.1, height: 0.6)
    let trunkMat = SCNMaterial()
    trunkMat.diffuse.contents = NSColor(red: 0.4, green: 0.25, blue: 0.15, alpha: 1.0)
    trunk.materials = [trunkMat]
    let trunkNode = SCNNode(geometry: trunk)
    trunkNode.position.y = 0.3
    container.addChildNode(trunkNode)

    // 나무 잎
    let foliage = SCNSphere(radius: 0.4)
    let foliageMat = SCNMaterial()
    if isOak {
        foliageMat.diffuse.contents = NSColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
    } else {
        foliageMat.diffuse.contents = NSColor(red: 0.5, green: 0.8, blue: 0.3, alpha: 1.0)
    }
    foliage.materials = [foliageMat]
    let foliageNode = SCNNode(geometry: foliage)
    foliageNode.position.y = 0.8
    container.addChildNode(foliageNode)

    return container
}

private func createGrassPreview() -> SCNNode {
    let grass = SCNBox(width: 0.05, height: 0.3, length: 0.02, chamferRadius: 0.005)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(red: 0.3, green: 0.7, blue: 0.3, alpha: 1.0)
    grass.materials = [mat]
    let node = SCNNode(geometry: grass)
    node.position.y = 0.15
    node.eulerAngles.z = 0.1
    return node
}

private func createRockPreview() -> SCNNode {
    let rock = SCNSphere(radius: 0.25)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(white: 0.5, alpha: 1.0)
    mat.roughness.contents = 0.9
    rock.materials = [mat]
    let node = SCNNode(geometry: rock)
    node.scale = SCNVector3(1.0, 0.6, 0.8)
    return node
}

private func createPebblePreview() -> SCNNode {
    let pebble = SCNSphere(radius: 0.08)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(white: 0.6, alpha: 1.0)
    pebble.materials = [mat]
    return SCNNode(geometry: pebble)
}

private func createFlowerPreview(color: NSColor) -> SCNNode {
    let container = SCNNode()

    // 줄기
    let stem = SCNCylinder(radius: 0.02, height: 0.25)
    let stemMat = SCNMaterial()
    stemMat.diffuse.contents = NSColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
    stem.materials = [stemMat]
    let stemNode = SCNNode(geometry: stem)
    stemNode.position.y = 0.125
    container.addChildNode(stemNode)

    // 꽃
    let petal = SCNSphere(radius: 0.08)
    let petalMat = SCNMaterial()
    petalMat.diffuse.contents = color
    petal.materials = [petalMat]
    let petalNode = SCNNode(geometry: petal)
    petalNode.position.y = 0.3
    container.addChildNode(petalNode)

    return container
}

private func createMushroomPreview() -> SCNNode {
    let container = SCNNode()

    // 줄기
    let stem = SCNCylinder(radius: 0.04, height: 0.15)
    let stemMat = SCNMaterial()
    stemMat.diffuse.contents = NSColor(white: 0.9, alpha: 1.0)
    stem.materials = [stemMat]
    let stemNode = SCNNode(geometry: stem)
    stemNode.position.y = 0.075
    container.addChildNode(stemNode)

    // 갓
    let cap = SCNSphere(radius: 0.12)
    let capMat = SCNMaterial()
    capMat.diffuse.contents = NSColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1.0)
    cap.materials = [capMat]
    let capNode = SCNNode(geometry: cap)
    capNode.position.y = 0.18
    capNode.scale.y = 0.5
    container.addChildNode(capNode)

    return container
}

private func createCrystalPreview(color: NSColor) -> SCNNode {
    let crystal = SCNPyramid(width: 0.15, height: 0.4, length: 0.15)
    let mat = SCNMaterial()
    mat.diffuse.contents = color
    mat.transparency = 0.7
    mat.metalness.contents = 0.8
    crystal.materials = [mat]
    let node = SCNNode(geometry: crystal)
    node.position.y = 0.2
    return node
}

private func createReedsPreview() -> SCNNode {
    let reed = SCNCylinder(radius: 0.02, height: 0.5)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(red: 0.4, green: 0.6, blue: 0.3, alpha: 1.0)
    reed.materials = [mat]
    let node = SCNNode(geometry: reed)
    node.position.y = 0.25
    return node
}

private func createWaterLilyPreview() -> SCNNode {
    let lily = SCNCylinder(radius: 0.15, height: 0.02)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(red: 0.3, green: 0.7, blue: 0.3, alpha: 1.0)
    lily.materials = [mat]
    let node = SCNNode(geometry: lily)

    // 꽃
    let flower = SCNSphere(radius: 0.05)
    let flowerMat = SCNMaterial()
    flowerMat.diffuse.contents = NSColor(red: 1.0, green: 0.8, blue: 0.9, alpha: 1.0)
    flower.materials = [flowerMat]
    let flowerNode = SCNNode(geometry: flower)
    flowerNode.position.y = 0.05
    node.addChildNode(flowerNode)

    return node
}

private func createRunePreview() -> SCNNode {
    let rune = SCNTorus(ringRadius: 0.2, pipeRadius: 0.03)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(red: 0.3, green: 0.5, blue: 0.8, alpha: 1.0)
    mat.emission.contents = NSColor(red: 0.2, green: 0.4, blue: 0.7, alpha: 1.0)
    rune.materials = [mat]
    return SCNNode(geometry: rune)
}

// MARK: - Preview Creators (게임 오브젝트)

private func createGemPreview() -> SCNNode {
    let gem = SCNSphere(radius: 0.15)
    let mat = SCNMaterial()
    mat.diffuse.contents = NSColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
    mat.metalness.contents = 0.9
    mat.roughness.contents = 0.1
    gem.materials = [mat]

    let node = SCNNode(geometry: gem)

    // 회전 애니메이션
    let rotate = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 3.0)
    node.runAction(SCNAction.repeatForever(rotate))

    return node
}

private func createSwitchPreview(isOpen: Bool) -> SCNNode {
    let container = SCNNode()

    // 베이스
    let base = SCNCylinder(radius: 0.15, height: 0.05)
    let baseMat = SCNMaterial()
    baseMat.diffuse.contents = NSColor.darkGray
    base.materials = [baseMat]
    let baseNode = SCNNode(geometry: base)
    baseNode.position.y = 0.025
    container.addChildNode(baseNode)

    // 스위치
    let switchBox = SCNBox(width: 0.1, height: 0.15, length: 0.1, chamferRadius: 0.02)
    let switchMat = SCNMaterial()
    switchMat.diffuse.contents = isOpen ? NSColor.green : NSColor.red
    switchBox.materials = [switchMat]
    let switchNode = SCNNode(geometry: switchBox)
    switchNode.position.y = 0.125
    container.addChildNode(switchNode)

    return container
}

private func createHarvestableTreePreview() -> SCNNode {
    return createTreePreview(isOak: true)
}

private func createHarvestableRockPreview() -> SCNNode {
    return createRockPreview()
}

// MARK: - Preview Creators (건축물)

private func createStructurePreview(_ type: StructureType) -> SCNNode {
    let container = SCNNode()

    switch type {
    case .house:
        // 집 본체
        let house = SCNBox(width: 0.6, height: 0.4, length: 0.5, chamferRadius: 0.02)
        let houseMat = SCNMaterial()
        houseMat.diffuse.contents = NSColor(red: 0.8, green: 0.6, blue: 0.4, alpha: 1.0)
        house.materials = [houseMat]
        let houseNode = SCNNode(geometry: house)
        houseNode.position.y = 0.2
        container.addChildNode(houseNode)

        // 지붕
        let roof = SCNPyramid(width: 0.7, height: 0.3, length: 0.6)
        let roofMat = SCNMaterial()
        roofMat.diffuse.contents = NSColor(red: 0.6, green: 0.3, blue: 0.2, alpha: 1.0)
        roof.materials = [roofMat]
        let roofNode = SCNNode(geometry: roof)
        roofNode.position.y = 0.55
        container.addChildNode(roofNode)

    case .windmill:
        // 타워
        let tower = SCNCylinder(radius: 0.15, height: 0.8)
        let towerMat = SCNMaterial()
        towerMat.diffuse.contents = NSColor(white: 0.9, alpha: 1.0)
        tower.materials = [towerMat]
        let towerNode = SCNNode(geometry: tower)
        towerNode.position.y = 0.4
        container.addChildNode(towerNode)

        // 날개
        let bladeContainer = SCNNode()
        for i in 0..<4 {
            let blade = SCNBox(width: 0.05, height: 0.4, length: 0.02, chamferRadius: 0.01)
            let bladeMat = SCNMaterial()
            bladeMat.diffuse.contents = NSColor(red: 0.55, green: 0.4, blue: 0.25, alpha: 1.0)
            blade.materials = [bladeMat]
            let bladeNode = SCNNode(geometry: blade)
            bladeNode.position.y = 0.2
            bladeNode.eulerAngles.z = CGFloat(i) * CGFloat.pi / 2
            bladeContainer.addChildNode(bladeNode)
        }
        bladeContainer.position = SCNVector3(0.2, 0.6, 0)
        container.addChildNode(bladeContainer)

        // 회전
        let rotate = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat.pi * 2, duration: 4.0)
        bladeContainer.runAction(SCNAction.repeatForever(rotate))

    case .bridge:
        let bridge = SCNBox(width: 0.8, height: 0.1, length: 0.3, chamferRadius: 0.02)
        let bridgeMat = SCNMaterial()
        bridgeMat.diffuse.contents = NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)
        bridge.materials = [bridgeMat]
        let bridgeNode = SCNNode(geometry: bridge)
        bridgeNode.position.y = 0.05
        container.addChildNode(bridgeNode)

    case .well:
        // 우물 링
        let ring = SCNCylinder(radius: 0.2, height: 0.3)
        let ringMat = SCNMaterial()
        ringMat.diffuse.contents = NSColor.gray
        ring.materials = [ringMat]
        let ringNode = SCNNode(geometry: ring)
        ringNode.position.y = 0.15
        container.addChildNode(ringNode)

        // 지붕
        let roof = SCNCone(topRadius: 0.05, bottomRadius: 0.25, height: 0.3)
        let roofMat = SCNMaterial()
        roofMat.diffuse.contents = NSColor(red: 0.6, green: 0.3, blue: 0.2, alpha: 1.0)
        roof.materials = [roofMat]
        let roofNode = SCNNode(geometry: roof)
        roofNode.position.y = 0.45
        container.addChildNode(roofNode)

    case .fence:
        let fence = SCNBox(width: 0.6, height: 0.3, length: 0.05, chamferRadius: 0.01)
        let fenceMat = SCNMaterial()
        fenceMat.diffuse.contents = NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)
        fence.materials = [fenceMat]
        let fenceNode = SCNNode(geometry: fence)
        fenceNode.position.y = 0.15
        container.addChildNode(fenceNode)

    case .tower:
        let tower = SCNCylinder(radius: 0.25, height: 0.8)
        let towerMat = SCNMaterial()
        towerMat.diffuse.contents = NSColor.gray
        tower.materials = [towerMat]
        let towerNode = SCNNode(geometry: tower)
        towerNode.position.y = 0.4
        container.addChildNode(towerNode)

        // 지붕
        let roof = SCNCone(topRadius: 0.05, bottomRadius: 0.3, height: 0.3)
        let roofMat = SCNMaterial()
        roofMat.diffuse.contents = NSColor.darkGray
        roof.materials = [roofMat]
        let roofNode = SCNNode(geometry: roof)
        roofNode.position.y = 0.95
        container.addChildNode(roofNode)
    }

    return container
}

// MARK: - Preview Creators (캐릭터)

private func createCharacterPreview() -> SCNNode {
    let container = SCNNode()

    // 몸통
    let body = SCNBox(width: 0.3, height: 0.4, length: 0.2, chamferRadius: 0.05)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = NSColor(red: 0.3, green: 0.5, blue: 0.8, alpha: 1.0)
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.4
    container.addChildNode(bodyNode)

    // 머리
    let head = SCNSphere(radius: 0.15)
    let headMat = SCNMaterial()
    headMat.diffuse.contents = NSColor(red: 1.0, green: 0.85, blue: 0.7, alpha: 1.0)
    head.materials = [headMat]
    let headNode = SCNNode(geometry: head)
    headNode.position.y = 0.75
    container.addChildNode(headNode)

    // 다리
    for xOffset: Float in [-0.1, 0.1] {
        let leg = SCNBox(width: 0.1, height: 0.3, length: 0.1, chamferRadius: 0.02)
        let legMat = SCNMaterial()
        legMat.diffuse.contents = NSColor(red: 0.2, green: 0.3, blue: 0.6, alpha: 1.0)
        leg.materials = [legMat]
        let legNode = SCNNode(geometry: leg)
        legNode.position = SCNVector3(xOffset, 0.15, 0)
        container.addChildNode(legNode)
    }

    return container
}

// MARK: - Helper Extensions

extension GroundType {
    var displayName: String {
        switch self {
        case .grass: return "잔디"
        case .dirt: return "흙"
        case .stone: return "돌바닥"
        case .path: return "포장길"
        case .water: return "물"
        case .cobblestone: return "자갈길"
        case .brickPath: return "벽돌길"
        case .woodPath: return "나무길"
        case .metalTile: return "금속 타일"
        case .leatherTile: return "가죽 타일"
        case .stonePBR: return "돌 타일 (PBR)"
        case .woodPBR: return "나무 타일 (PBR)"
        }
    }
}

extension GroundType: CaseIterable {}
extension StructureType: CaseIterable {}

// MARK: - TerrainManager Static Helper

extension TerrainManager {
    static func createGroundMaterialStatic(for groundType: GroundType) -> SCNMaterial {
        let material = SCNMaterial()

        switch groundType {
        case .stonePBR, .woodPBR, .metalTile, .leatherTile:
            return PBRTextureLoader.shared.createPBRMaterial(for: groundType)

        case .grass:
            material.diffuse.contents = NSColor(red: 0.35, green: 0.65, blue: 0.3, alpha: 1.0)
            material.roughness.contents = 0.9

        case .dirt:
            material.diffuse.contents = NSColor(red: 0.55, green: 0.4, blue: 0.3, alpha: 1.0)
            material.roughness.contents = 0.95

        case .stone:
            material.diffuse.contents = NSColor(white: 0.55, alpha: 1.0)
            material.roughness.contents = 0.85

        case .path:
            material.diffuse.contents = NSColor(red: 0.75, green: 0.7, blue: 0.6, alpha: 1.0)
            material.roughness.contents = 0.7

        case .cobblestone:
            material.diffuse.contents = NSColor(white: 0.5, alpha: 1.0)
            material.roughness.contents = 0.8

        case .brickPath:
            material.diffuse.contents = NSColor(red: 0.65, green: 0.35, blue: 0.25, alpha: 1.0)
            material.roughness.contents = 0.75

        case .woodPath:
            material.diffuse.contents = NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)
            material.roughness.contents = 0.65

        case .water:
            material.diffuse.contents = NSColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 0.7)
            material.transparency = 0.7
            material.roughness.contents = 0.1
            material.metalness.contents = 0.0
        }

        material.lightingModel = .physicallyBased
        return material
    }
}

// MARK: - Preview

#Preview {
    ResourcePreviewView()
        .frame(width: 1200, height: 800)
}
