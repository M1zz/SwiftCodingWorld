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
                ResourceItem(id: "player", name: "플레이어 (바이트)", category: .character, creator: createCharacterPreview),
                ResourceItem(id: "npc_byte", name: "바이트 🤖 (가이드 AI)", category: .character, creator: { createNPCPreview(npcId: "byte", emoji: "🤖") }),
                ResourceItem(id: "npc_elder", name: "촌장 엘더 👴 (마을 리더)", category: .character, creator: { createNPCPreview(npcId: "elder", emoji: "👴") }),
                ResourceItem(id: "npc_carpenter", name: "목수 카펜터 👨‍🔧 (건축가)", category: .character, creator: { createNPCPreview(npcId: "carpenter", emoji: "👨‍🔧") }),
                ResourceItem(id: "npc_farmer", name: "농부 파머 👩‍🌾 (농장 관리자)", category: .character, creator: { createNPCPreview(npcId: "farmer", emoji: "👩‍🌾") }),
                ResourceItem(id: "npc_explorer", name: "탐험가 익스플로러 🧭 (모험가)", category: .character, creator: { createNPCPreview(npcId: "explorer", emoji: "🧭") }),
                ResourceItem(id: "npc_sage", name: "현자 세이지 🧙‍♂️ (고대 프로그래머)", category: .character, creator: { createNPCPreview(npcId: "sage", emoji: "🧙‍♂️") }),
                ResourceItem(id: "npc_librarian", name: "사서 라이브러리안 📚 (도서관 관리자)", category: .character, creator: { createNPCPreview(npcId: "librarian", emoji: "📚") }),
                ResourceItem(id: "npc_factory", name: "공장장 팩토리 ⚙️ (자동화 전문가)", category: .character, creator: { createNPCPreview(npcId: "factory", emoji: "⚙️") }),
                ResourceItem(id: "npc_guardian", name: "수호자 가디언 🛡️ (버그 헌터)", category: .character, creator: { createNPCPreview(npcId: "guardian", emoji: "🛡️") }),
                ResourceItem(id: "npc_architect", name: "설계자 아키텍트 🏛️ (마스터 코더)", category: .character, creator: { createNPCPreview(npcId: "architect", emoji: "🏛️") }),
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
                    options: [.allowsCameraControl]  // 자동 조명 제거, 수동 조명만 사용
                )
                .frame(height: 200)
                .background(Color.black.opacity(0.3))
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

        // 다크 배경 설정
        newScene.background.contents = NSColor(white: 0.15, alpha: 1.0)

        // 오브젝트 생성 및 추가
        let node = item.creator()
        newScene.rootNode.addChildNode(node)

        // 카메라 설정
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 2, y: 2, z: 2)
        cameraNode.look(at: SCNVector3Zero)
        newScene.rootNode.addChildNode(cameraNode)

        // 메인 조명 (앞쪽에서 비추기)
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.light?.color = NSColor(white: 1.0, alpha: 1.0)
        lightNode.light?.intensity = 1000
        lightNode.position = SCNVector3(x: 2, y: 3, z: 4)  // 카메라 쪽에서 비추기
        newScene.rootNode.addChildNode(lightNode)

        // 뒤쪽 보조 조명 (림라이트)
        let backLight = SCNNode()
        backLight.light = SCNLight()
        backLight.light?.type = .omni
        backLight.light?.intensity = 500
        backLight.light?.color = NSColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 1.0)
        backLight.position = SCNVector3(x: -2, y: 2, z: -2)
        newScene.rootNode.addChildNode(backLight)

        // 앰비언트 라이트 (전체적인 밝기)
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.color = NSColor(white: 0.4, alpha: 1.0)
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
    // 바이트 (Byte) - 기억의 수호자
    // 실제 게임의 캐릭터와 동일한 코드 사용
    let container = SCNNode()

    // 바디 - 고대 유물 느낌의 부드러운 큐브
    let body = SCNBox(width: 0.28, height: 0.32, length: 0.24, chamferRadius: 0.1)
    let bodyMaterial = SCNMaterial()
    bodyMaterial.diffuse.contents = NSColor(red: 0.88, green: 0.85, blue: 0.78, alpha: 1.0)
    bodyMaterial.roughness.contents = 0.55
    bodyMaterial.lightingModel = .physicallyBased
    bodyMaterial.metalness.contents = 0.12

    // 바디에 고대 룬 패턴 셰이더 (간소화 버전 - 프리뷰용)
    bodyMaterial.shaderModifiers = [
        .surface: """
            float time = scn_frame.time;
            float2 uv = _surface.diffuseTexcoord;

            // 기본 표면 질감
            float noise = fract(sin(dot(uv * 50.0, float2(12.9898, 78.233))) * 43758.5453);
            float3 baseColor = float3(0.88, 0.85, 0.78);
            float3 warmTint = float3(0.92, 0.88, 0.82);
            baseColor = mix(baseColor, warmTint, noise * 0.15);

            // 룬 패턴
            float runeH = smoothstep(0.42, 0.5, fract(uv.y * 3.0)) * smoothstep(0.58, 0.5, fract(uv.y * 3.0));
            float runeV = smoothstep(0.42, 0.5, fract(uv.x * 3.0)) * smoothstep(0.58, 0.5, fract(uv.x * 3.0));
            float runePattern = max(runeH, runeV);

            // 에너지 흐름
            float flow = sin(time * 4.0 + uv.x * 6.28 * 2.0) * 0.5 + 0.5;
            float heartbeat = pow(sin(time * 2.5) * 0.5 + 0.5, 1.5) * 0.5 + 0.5;

            // 룬 색상
            float3 runeColor = float3(0.25, 0.9, 0.85);
            float glowIntensity = runePattern * (0.6 + flow * 0.5) * heartbeat;

            _surface.diffuse.rgb = baseColor;
            _surface.emission.rgb = runeColor * glowIntensity * 1.5;
        """
    ]
    body.materials = [bodyMaterial]

    let bodyNode = SCNNode(geometry: body)
    bodyNode.position = SCNVector3(0, 0, 0)
    container.addChildNode(bodyNode)

    // 눈 - 빛나는 청록색 눈
    let eyeGeometry = SCNSphere(radius: 0.048)
    let eyeMaterial = SCNMaterial()
    eyeMaterial.diffuse.contents = NSColor(red: 0.08, green: 0.12, blue: 0.15, alpha: 1.0)
    eyeMaterial.emission.contents = NSColor(red: 0.2, green: 0.75, blue: 0.7, alpha: 1.0)
    eyeMaterial.lightingModel = .physicallyBased
    eyeMaterial.shaderModifiers = [
        .surface: """
            float time = scn_frame.time;
            float pulse = sin(time * 2.5) * 0.2 + 0.8;
            float3 eyeGlow = float3(0.25, 0.95, 0.9);
            _surface.emission.rgb = eyeGlow * pulse;
        """
    ]
    eyeGeometry.materials = [eyeMaterial]

    let leftEye = SCNNode(geometry: eyeGeometry)
    leftEye.position = SCNVector3(-0.065, 0.05, -0.115)
    container.addChildNode(leftEye)

    let rightEye = SCNNode(geometry: eyeGeometry)
    rightEye.position = SCNVector3(0.065, 0.05, -0.115)
    container.addChildNode(rightEye)

    // 코어 크리스탈 - 머리 위의 빛나는 크리스탈
    let crystal = SCNPyramid(width: 0.09, height: 0.14, length: 0.09)
    let crystalMaterial = SCNMaterial()
    crystalMaterial.diffuse.contents = NSColor(red: 0.25, green: 0.9, blue: 0.85, alpha: 1.0)
    crystalMaterial.emission.contents = NSColor(red: 0.2, green: 0.7, blue: 0.65, alpha: 1.0)
    crystalMaterial.transparency = 0.85
    crystalMaterial.lightingModel = .physicallyBased
    crystalMaterial.metalness.contents = 0.2
    crystalMaterial.roughness.contents = 0.05
    crystalMaterial.shaderModifiers = [
        .surface: """
            float time = scn_frame.time;
            float energy = sin(time * 5.0) * 0.5 + 0.5;
            float heartbeat = pow(sin(time * 2.0) * 0.5 + 0.5, 1.5) * 0.5 + 0.5;
            float3 crystalColor = float3(0.2, 0.85, 0.8) * energy * heartbeat;
            _surface.emission.rgb = crystalColor;
        """
    ]
    crystal.materials = [crystalMaterial]

    let crystalNode = SCNNode(geometry: crystal)
    crystalNode.position = SCNVector3(0, 0.25, 0)
    container.addChildNode(crystalNode)

    // 발 - 고대 유물 스타일
    let footGeometry = SCNBox(width: 0.09, height: 0.05, length: 0.11, chamferRadius: 0.02)
    let footMaterial = SCNMaterial()
    footMaterial.diffuse.contents = NSColor(red: 0.7, green: 0.68, blue: 0.6, alpha: 1.0)
    footGeometry.materials = [footMaterial]

    let leftFoot = SCNNode(geometry: footGeometry)
    leftFoot.position = SCNVector3(-0.08, -0.2, 0.02)
    container.addChildNode(leftFoot)

    let rightFoot = SCNNode(geometry: footGeometry)
    rightFoot.position = SCNVector3(0.08, -0.2, 0.02)
    container.addChildNode(rightFoot)

    return container
}

// MARK: - NPC Preview Creators

private func createNPCPreview(npcId: String, emoji: String) -> SCNNode {
    // NPC별로 완전히 다른 로봇 형태
    switch npcId {
    case "byte":
        return createByteRobot(emoji: emoji)
    case "elder":
        return createElderRobot(emoji: emoji)
    case "carpenter":
        return createCarpenterRobot(emoji: emoji)
    case "farmer":
        return createFarmerRobot(emoji: emoji)
    case "explorer":
        return createExplorerRobot(emoji: emoji)
    case "sage":
        return createSageRobot(emoji: emoji)
    case "librarian":
        return createLibrarianRobot(emoji: emoji)
    case "factory":
        return createFactoryRobot(emoji: emoji)
    case "guardian":
        return createGuardianRobot(emoji: emoji)
    case "architect":
        return createArchitectRobot(emoji: emoji)
    default:
        return createBasicRobot(emoji: emoji, color: .gray)
    }
}

// 1. 바이트 - 청록색 AI, 날렵한 형태
private func createByteRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.4, green: 0.8, blue: 0.9, alpha: 1.0)

    // 날렵한 역삼각형 바디
    let body = SCNPyramid(width: 0.3, height: 0.35, length: 0.25)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.metalness.contents = 0.6
    bodyMat.roughness.contents = 0.3
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.05
    bodyNode.eulerAngles.x = .pi  // 뒤집기
    container.addChildNode(bodyNode)

    // 안테나 (AI 느낌)
    let antenna = SCNCapsule(capRadius: 0.02, height: 0.2)
    let antennaMat = SCNMaterial()
    antennaMat.diffuse.contents = color
    antennaMat.emission.contents = NSColor(red: 0.3, green: 0.7, blue: 0.8, alpha: 1.0)
    antenna.materials = [antennaMat]
    let antennaNode = SCNNode(geometry: antenna)
    antennaNode.position = SCNVector3(0, 0.3, 0)
    container.addChildNode(antennaNode)

    // 안테나 끝 구체
    let tip = SCNSphere(radius: 0.04)
    tip.materials = [antennaMat]
    let tipNode = SCNNode(geometry: tip)
    tipNode.position.y = 0.4
    container.addChildNode(tipNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.1)
    return container
}

// 2. 촌장 엘더 - 갈색, 둥글고 안정적인 형태
private func createElderRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.7, green: 0.6, blue: 0.5, alpha: 1.0)

    // 둥근 바디 (안정감)
    let body = SCNSphere(radius: 0.18)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.roughness.contents = 0.7
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.1
    bodyNode.scale = SCNVector3(1.0, 1.2, 0.9)  // 약간 길쭉하게
    container.addChildNode(bodyNode)

    // 지팡이 (촌장의 상징)
    let staff = SCNCapsule(capRadius: 0.015, height: 0.4)
    let staffMat = SCNMaterial()
    staffMat.diffuse.contents = NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)
    staff.materials = [staffMat]
    let staffNode = SCNNode(geometry: staff)
    staffNode.position = SCNVector3(0.22, 0.05, 0)
    staffNode.eulerAngles.z = 0.1
    container.addChildNode(staffNode)

    // 지팡이 손잡이
    let handle = SCNTorus(ringRadius: 0.04, pipeRadius: 0.012)
    handle.materials = [staffMat]
    let handleNode = SCNNode(geometry: handle)
    handleNode.position = SCNVector3(0.22, 0.25, 0)
    handleNode.eulerAngles.x = .pi / 2
    container.addChildNode(handleNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.15)
    return container
}

// 3. 목수 카펜터 - 주황색, 각진 형태 + 도구
private func createCarpenterRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.8, green: 0.5, blue: 0.3, alpha: 1.0)

    // 각진 바디 (장인 느낌)
    let body = SCNBox(width: 0.28, height: 0.32, length: 0.24, chamferRadius: 0.03)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.roughness.contents = 0.8
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.05
    container.addChildNode(bodyNode)

    // 어깨 패드 (작업복 느낌)
    for x: CGFloat in [-0.18, 0.18] {
        let shoulder = SCNBox(width: 0.08, height: 0.06, length: 0.2, chamferRadius: 0.02)
        shoulder.materials = [bodyMat]
        let shoulderNode = SCNNode(geometry: shoulder)
        shoulderNode.position = SCNVector3(x, 0.19, 0)
        container.addChildNode(shoulderNode)
    }

    // 공구 벨트
    let belt = SCNBox(width: 0.32, height: 0.04, length: 0.26, chamferRadius: 0.01)
    let beltMat = SCNMaterial()
    beltMat.diffuse.contents = NSColor(red: 0.4, green: 0.3, blue: 0.2, alpha: 1.0)
    belt.materials = [beltMat]
    let beltNode = SCNNode(geometry: belt)
    beltNode.position.y = -0.05
    container.addChildNode(beltNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.1)
    return container
}

// 4. 농부 파머 - 초록색, 둥글둥글한 형태
private func createFarmerRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.5, green: 0.7, blue: 0.4, alpha: 1.0)

    // 둥근 바디 (부드러운 느낌)
    let body = SCNCapsule(capRadius: 0.14, height: 0.2)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.roughness.contents = 0.75
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.1
    container.addChildNode(bodyNode)

    // 모자 (농부의 밀짚모자)
    let hat = SCNCone(topRadius: 0.02, bottomRadius: 0.22, height: 0.1)
    let hatMat = SCNMaterial()
    hatMat.diffuse.contents = NSColor(red: 0.85, green: 0.75, blue: 0.5, alpha: 1.0)
    hat.materials = [hatMat]
    let hatNode = SCNNode(geometry: hat)
    hatNode.position.y = 0.25
    container.addChildNode(hatNode)

    // 앞치마
    let apron = SCNBox(width: 0.24, height: 0.18, length: 0.02, chamferRadius: 0.01)
    let apronMat = SCNMaterial()
    apronMat.diffuse.contents = NSColor(red: 0.9, green: 0.85, blue: 0.7, alpha: 1.0)
    apron.materials = [apronMat]
    let apronNode = SCNNode(geometry: apron)
    apronNode.position = SCNVector3(0, 0.05, -0.13)
    container.addChildNode(apronNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.15)
    return container
}

// 5. 탐험가 익스플로러 - 황금색, 날렵한 형태 + 배낭
private func createExplorerRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.9, green: 0.7, blue: 0.3, alpha: 1.0)

    // 날렵한 바디
    let body = SCNCapsule(capRadius: 0.12, height: 0.28)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.metalness.contents = 0.4
    bodyMat.roughness.contents = 0.5
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.08
    container.addChildNode(bodyNode)

    // 배낭
    let backpack = SCNBox(width: 0.18, height: 0.22, length: 0.12, chamferRadius: 0.03)
    let packMat = SCNMaterial()
    packMat.diffuse.contents = NSColor(red: 0.6, green: 0.5, blue: 0.3, alpha: 1.0)
    backpack.materials = [packMat]
    let packNode = SCNNode(geometry: backpack)
    packNode.position = SCNVector3(0, 0.1, 0.16)
    container.addChildNode(packNode)

    // 나침반 (가슴에)
    let compass = SCNCylinder(radius: 0.05, height: 0.02)
    let compassMat = SCNMaterial()
    compassMat.diffuse.contents = NSColor(red: 0.7, green: 0.6, blue: 0.4, alpha: 1.0)
    compassMat.metalness.contents = 0.8
    compass.materials = [compassMat]
    let compassNode = SCNNode(geometry: compass)
    compassNode.position = SCNVector3(0, 0.1, -0.13)
    compassNode.eulerAngles.x = .pi / 2
    container.addChildNode(compassNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.18)
    return container
}

// 6. 현자 세이지 - 보라색, 높은 형태 + 마법 모자
private func createSageRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.6, green: 0.4, blue: 0.8, alpha: 1.0)

    // 긴 바디 (현자의 로브)
    let body = SCNCone(topRadius: 0.1, bottomRadius: 0.18, height: 0.35)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.roughness.contents = 0.6
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.075
    container.addChildNode(bodyNode)

    // 높은 마법사 모자
    let hat = SCNCone(topRadius: 0.02, bottomRadius: 0.14, height: 0.25)
    let hatMat = SCNMaterial()
    hatMat.diffuse.contents = NSColor(red: 0.5, green: 0.3, blue: 0.7, alpha: 1.0)
    hat.materials = [hatMat]
    let hatNode = SCNNode(geometry: hat)
    hatNode.position.y = 0.375
    container.addChildNode(hatNode)

    // 마법 구슬 (손에)
    let orb = SCNSphere(radius: 0.06)
    let orbMat = SCNMaterial()
    orbMat.diffuse.contents = NSColor(red: 0.7, green: 0.5, blue: 0.9, alpha: 0.8)
    orbMat.emission.contents = NSColor(red: 0.5, green: 0.3, blue: 0.7, alpha: 1.0)
    orbMat.transparency = 0.7
    orb.materials = [orbMat]
    let orbNode = SCNNode(geometry: orb)
    orbNode.position = SCNVector3(0.2, 0.05, -0.1)
    container.addChildNode(orbNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.2)
    return container
}

// 7. 사서 라이브러리안 - 회청색, 책 모양 요소
private func createLibrarianRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.5, green: 0.5, blue: 0.6, alpha: 1.0)

    // 책처럼 각진 바디
    let body = SCNBox(width: 0.22, height: 0.32, length: 0.28, chamferRadius: 0.02)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.roughness.contents = 0.7
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.06
    container.addChildNode(bodyNode)

    // 책 더미 (손에 들고 있는)
    for i in 0..<3 {
        let book = SCNBox(width: 0.12, height: 0.03, length: 0.16, chamferRadius: 0.005)
        let bookMat = SCNMaterial()
        let bookColors = [
            NSColor(red: 0.7, green: 0.3, blue: 0.3, alpha: 1.0),
            NSColor(red: 0.3, green: 0.6, blue: 0.7, alpha: 1.0),
            NSColor(red: 0.6, green: 0.7, blue: 0.3, alpha: 1.0)
        ]
        bookMat.diffuse.contents = bookColors[i]
        book.materials = [bookMat]
        let bookNode = SCNNode(geometry: book)
        bookNode.position = SCNVector3(-0.18, CGFloat(i) * 0.035 - 0.05, 0)
        bookNode.eulerAngles.y = CGFloat(i) * 0.1
        container.addChildNode(bookNode)
    }

    // 안경
    let glassFrame = SCNTorus(ringRadius: 0.045, pipeRadius: 0.008)
    let glassMat = SCNMaterial()
    glassMat.diffuse.contents = NSColor(white: 0.3, alpha: 1.0)
    glassMat.metalness.contents = 0.7
    glassFrame.materials = [glassMat]
    for x: CGFloat in [-0.06, 0.06] {
        let lens = SCNNode(geometry: glassFrame)
        lens.position = SCNVector3(x, 0.12, -0.12)
        lens.eulerAngles.y = .pi / 2
        container.addChildNode(lens)
    }

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.1)
    return container
}

// 8. 공장장 팩토리 - 은색, 기계적 형태 + 기어
private func createFactoryRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)

    // 각진 기계 바디
    let body = SCNBox(width: 0.3, height: 0.3, length: 0.24, chamferRadius: 0.01)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.metalness.contents = 0.8
    bodyMat.roughness.contents = 0.3
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.05
    container.addChildNode(bodyNode)

    // 회전하는 기어 (어깨에)
    for x: CGFloat in [-0.18, 0.18] {
        let gear = createGear()
        gear.position = SCNVector3(x, 0.18, 0)
        gear.eulerAngles.y = .pi / 2
        container.addChildNode(gear)
    }

    // 배관 (목 부분)
    let pipe = SCNCylinder(radius: 0.03, height: 0.08)
    let pipeMat = SCNMaterial()
    pipeMat.diffuse.contents = NSColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
    pipeMat.metalness.contents = 0.9
    pipe.materials = [pipeMat]
    let pipeNode = SCNNode(geometry: pipe)
    pipeNode.position.y = 0.24
    container.addChildNode(pipeNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.1)
    return container
}

// 9. 수호자 가디언 - 파란색, 각지고 강한 형태 + 방패
private func createGuardianRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.3, green: 0.6, blue: 0.8, alpha: 1.0)

    // 강한 육각형 바디
    let body = SCNCylinder(radius: 0.16, height: 0.32)
    body.radialSegmentCount = 6  // 육각형
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.metalness.contents = 0.7
    bodyMat.roughness.contents = 0.4
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.06
    container.addChildNode(bodyNode)

    // 방패 (왼손에)
    let shield = SCNBox(width: 0.16, height: 0.22, length: 0.04, chamferRadius: 0.02)
    let shieldMat = SCNMaterial()
    shieldMat.diffuse.contents = NSColor(red: 0.4, green: 0.7, blue: 0.9, alpha: 1.0)
    shieldMat.metalness.contents = 0.6
    shield.materials = [shieldMat]
    let shieldNode = SCNNode(geometry: shield)
    shieldNode.position = SCNVector3(-0.2, 0.05, 0)
    shieldNode.eulerAngles.y = .pi / 6
    container.addChildNode(shieldNode)

    // 방패 문양
    let emblem = SCNCylinder(radius: 0.05, height: 0.01)
    let emblemMat = SCNMaterial()
    emblemMat.diffuse.contents = NSColor(red: 0.9, green: 0.8, blue: 0.3, alpha: 1.0)
    emblemMat.metalness.contents = 0.9
    emblem.materials = [emblemMat]
    let emblemNode = SCNNode(geometry: emblem)
    emblemNode.position = SCNVector3(-0.2, 0.05, -0.025)
    emblemNode.eulerAngles = SCNVector3(CGFloat.pi / 2, CGFloat.pi / 6, 0)
    container.addChildNode(emblemNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.15)
    return container
}

// 10. 설계자 아키텍트 - 금색, 웅장한 형태 + 왕관
private func createArchitectRobot(emoji: String) -> SCNNode {
    let container = SCNNode()
    let color = NSColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0)

    // 웅장한 바디
    let body = SCNBox(width: 0.32, height: 0.34, length: 0.28, chamferRadius: 0.05)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.metalness.contents = 0.8
    bodyMat.roughness.contents = 0.2
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0.07
    container.addChildNode(bodyNode)

    // 왕관 (위엄)
    let crownBase = SCNCylinder(radius: 0.14, height: 0.06)
    let crownMat = SCNMaterial()
    crownMat.diffuse.contents = NSColor(red: 0.9, green: 0.7, blue: 0.3, alpha: 1.0)
    crownMat.metalness.contents = 0.9
    crownMat.emission.contents = NSColor(red: 0.3, green: 0.2, blue: 0.1, alpha: 1.0)
    crownBase.materials = [crownMat]
    let crownNode = SCNNode(geometry: crownBase)
    crownNode.position.y = 0.27
    container.addChildNode(crownNode)

    // 왕관 뾰족이들
    for i in 0..<8 {
        let spike = SCNCone(topRadius: 0.01, bottomRadius: 0.025, height: 0.08)
        spike.materials = [crownMat]
        let spikeNode = SCNNode(geometry: spike)
        let angle = CGFloat(i) * CGFloat.pi / 4
        let x = cos(angle) * 0.12
        let z = sin(angle) * 0.12
        spikeNode.position = SCNVector3(x, 0.34, z)
        container.addChildNode(spikeNode)
    }

    // 설계 도면 (손에)
    let blueprint = SCNBox(width: 0.18, height: 0.02, length: 0.22, chamferRadius: 0.005)
    let blueprintMat = SCNMaterial()
    blueprintMat.diffuse.contents = NSColor(red: 0.7, green: 0.8, blue: 0.9, alpha: 1.0)
    blueprint.materials = [blueprintMat]
    let blueprintNode = SCNNode(geometry: blueprint)
    blueprintNode.position = SCNVector3(0.22, 0.05, 0)
    blueprintNode.eulerAngles.z = .pi / 4
    container.addChildNode(blueprintNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.12)
    return container
}

// 기본 로봇 (폴백용)
private func createBasicRobot(emoji: String, color: NSColor) -> SCNNode {
    let container = SCNNode()

    let body = SCNBox(width: 0.24, height: 0.28, length: 0.20, chamferRadius: 0.08)
    let bodyMat = SCNMaterial()
    bodyMat.diffuse.contents = color
    bodyMat.roughness.contents = 0.6
    bodyMat.lightingModel = .physicallyBased
    body.materials = [bodyMat]
    let bodyNode = SCNNode(geometry: body)
    bodyNode.position.y = 0
    container.addChildNode(bodyNode)

    addFaceAndBase(to: container, emoji: emoji, faceY: 0.05)
    return container
}

// 헬퍼: 얼굴과 베이스 추가
private func addFaceAndBase(to container: SCNNode, emoji: String, faceY: CGFloat) {
    // 얼굴
    let faceGeometry = createEmojiTextureForPreview(emoji: emoji)
    let faceNode = SCNNode(geometry: faceGeometry)
    faceNode.position = SCNVector3(0, faceY, -0.14)
    container.addChildNode(faceNode)

    // 베이스
    let base = SCNCylinder(radius: 0.18, height: 0.02)
    let baseMat = SCNMaterial()
    baseMat.diffuse.contents = NSColor(white: 0.3, alpha: 0.4)
    baseMat.transparency = 0.6
    base.materials = [baseMat]
    let baseNode = SCNNode(geometry: base)
    baseNode.position.y = -0.18
    container.addChildNode(baseNode)
}

// 헬퍼: 기어 생성
private func createGear() -> SCNNode {
    let gear = SCNCylinder(radius: 0.08, height: 0.04)
    gear.radialSegmentCount = 8
    let gearMat = SCNMaterial()
    gearMat.diffuse.contents = NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
    gearMat.metalness.contents = 0.8
    gear.materials = [gearMat]
    let gearNode = SCNNode(geometry: gear)

    // 기어 톱니
    for i in 0..<8 {
        let tooth = SCNBox(width: 0.03, height: 0.06, length: 0.02, chamferRadius: 0.005)
        tooth.materials = [gearMat]
        let toothNode = SCNNode(geometry: tooth)
        let angle = CGFloat(i) * CGFloat.pi / 4
        let x = cos(angle) * 0.09
        let z = sin(angle) * 0.09
        toothNode.position = SCNVector3(x, 0, z)
        gearNode.addChildNode(toothNode)
    }

    // 회전 애니메이션
    let rotate = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat.pi * 2, duration: 3.0)
    gearNode.runAction(SCNAction.repeatForever(rotate))

    return gearNode
}

private func npcColor(for npcId: String) -> NSColor {
    switch npcId {
    case "byte":
        return NSColor(red: 0.4, green: 0.8, blue: 0.9, alpha: 1.0)  // 청록색 (AI)
    case "elder":
        return NSColor(red: 0.7, green: 0.6, blue: 0.5, alpha: 1.0)  // 갈색 (촌장)
    case "carpenter":
        return NSColor(red: 0.8, green: 0.5, blue: 0.3, alpha: 1.0)  // 주황색 (목수)
    case "farmer":
        return NSColor(red: 0.5, green: 0.7, blue: 0.4, alpha: 1.0)  // 초록색 (농부)
    case "explorer":
        return NSColor(red: 0.9, green: 0.7, blue: 0.3, alpha: 1.0)  // 황금색 (탐험가)
    case "sage":
        return NSColor(red: 0.6, green: 0.4, blue: 0.8, alpha: 1.0)  // 보라색 (현자)
    case "librarian":
        return NSColor(red: 0.5, green: 0.5, blue: 0.6, alpha: 1.0)  // 회청색 (사서)
    case "factory":
        return NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)  // 은색 (공장장)
    case "guardian":
        return NSColor(red: 0.3, green: 0.6, blue: 0.8, alpha: 1.0)  // 파란색 (수호자)
    case "architect":
        return NSColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0)  // 금색 (설계자)
    default:
        return NSColor(red: 0.6, green: 0.6, blue: 0.7, alpha: 1.0)  // 기본 회색
    }
}

private func createEmojiTextureForPreview(emoji: String) -> SCNPlane {
    let plane = SCNPlane(width: 0.15, height: 0.15)

    // NSImage로 이모지 렌더링
    let size = CGSize(width: 128, height: 128)
    let image = NSImage(size: size)

    image.lockFocus()
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 96),
    ]
    let textSize = emoji.size(withAttributes: attributes)
    let textRect = CGRect(
        x: (size.width - textSize.width) / 2,
        y: (size.height - textSize.height) / 2,
        width: textSize.width,
        height: textSize.height
    )
    emoji.draw(in: textRect, withAttributes: attributes)
    image.unlockFocus()

    let material = SCNMaterial()
    material.diffuse.contents = image
    material.isDoubleSided = true
    material.transparency = 1.0
    plane.materials = [material]

    return plane
}

// MARK: - Helper Extensions

extension GroundType {
    var displayName: String {
        switch self {
        // 🌱 잔디 타일 (12종)
        case .grass: return "잔디 (일반)"
        case .grassShort: return "잔디 (짧은/골프장)"
        case .grassLush: return "잔디 (무성한)"
        case .grassDry: return "잔디 (마른)"
        case .grassMoss: return "잔디 (이끼)"
        case .grassFlowery: return "잔디 (꽃핀)"
        case .grassPatchy: return "잔디 (패치진)"
        case .grassJungle: return "잔디 (정글)"
        case .grassSpring: return "잔디 (봄)"
        case .grassAutumn: return "잔디 (가을)"
        case .grassSwamp: return "잔디 (늪지)"
        case .grassRocky: return "잔디 (바위)"

        // 기본 지형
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


// MARK: - TerrainManager Static Helper

extension TerrainManager {
    static func createGroundMaterialStatic(for groundType: GroundType) -> SCNMaterial {
        let material = SCNMaterial()

        switch groundType {
        case .stonePBR, .woodPBR, .metalTile, .leatherTile:
            return PBRTextureLoader.shared.createPBRMaterial(for: groundType)

        case .grass:
            // 일반 잔디 - 실제 텍스처 (Grass01)
            material.diffuse.contents = NSImage(named: "Grass01")
            material.roughness.contents = 0.85

        case .grassShort:
            // 짧은 잔디 - Grass01 + 밝기 증가
            material.diffuse.contents = NSImage(named: "Grass01")
            material.roughness.contents = 0.7
            material.shaderModifiers = [
                .surface: """
                    // 밝기 증가 (골프장 느낌)
                    _surface.diffuse.rgb *= 1.15;
                """
            ]

        case .grassLush:
            // 무성한 잔디 - Grass02 + 어두운 필터
            material.diffuse.contents = NSImage(named: "Grass02")
            material.roughness.contents = 0.95
            material.shaderModifiers = [
                .surface: """
                    // 어두운 필터 (야생 느낌)
                    _surface.diffuse.rgb *= 0.75;
                """
            ]

        case .grassDry:
            // 마른 잔디 - Grass04 (이미 갈색)
            material.diffuse.contents = NSImage(named: "Grass04")
            material.roughness.contents = 0.95

        case .grassMoss:
            // 이끼 잔디 - Grass02 + 청록색 필터
            material.diffuse.contents = NSImage(named: "Grass02")
            material.roughness.contents = 0.8
            material.metalness.contents = 0.15
            material.shaderModifiers = [
                .surface: """
                    // 청록색 필터 (이끼 느낌)
                    _surface.diffuse.r *= 0.7;
                    _surface.diffuse.g *= 1.0;
                    _surface.diffuse.b *= 1.2;
                    _surface.diffuse.rgb *= 0.8; // 약간 어둡게
                """
            ]

        case .grassFlowery:
            // 꽃핀 잔디 - Grass01 + 꽃 오버레이
            material.diffuse.contents = NSImage(named: "Grass01")
            material.roughness.contents = 0.85
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 꽃 패턴
                    float2 flowerUV = fract(uv * 14.0);
                    float flowerDist = distance(flowerUV, float2(0.5, 0.5));
                    float petalAngle = atan2(flowerUV.y - 0.5, flowerUV.x - 0.5);
                    float petalPattern = sin(petalAngle * 5.0) * 0.08 + 0.12;
                    float isFlower = smoothstep(petalPattern + 0.06, petalPattern - 0.02, flowerDist);
                    float flowerExists = step(0.45, fract(sin(dot(floor(uv * 14.0), float2(12.9898, 78.233))) * 43758.5453));
                    isFlower *= flowerExists;

                    // 꽃 색상
                    float flowerSeed = fract(sin(dot(floor(uv * 14.0), float2(39.346, 11.135))) * 22345.678);
                    float3 flowerColor;
                    if (flowerSeed < 0.25) {
                        flowerColor = float3(0.95, 0.80, 0.15);
                    } else if (flowerSeed < 0.5) {
                        flowerColor = float3(0.95, 0.50, 0.70);
                    } else if (flowerSeed < 0.75) {
                        flowerColor = float3(0.90, 0.90, 0.98);
                    } else {
                        flowerColor = float3(0.75, 0.45, 0.85);
                    }

                    // 꽃 중심부
                    float flowerCore = smoothstep(0.06, 0.02, flowerDist) * flowerExists;
                    float3 coreColor = float3(0.75, 0.55, 0.15);

                    // 최종 합성 (텍스처 위에 꽃 오버레이)
                    _surface.diffuse.rgb = mix(_surface.diffuse.rgb, flowerColor, isFlower * 0.95);
                    _surface.diffuse.rgb = mix(_surface.diffuse.rgb, coreColor, flowerCore * 0.85);
                """
            ]

        case .grassPatchy:
            // 패치진 잔디 - Grass05
            material.diffuse.contents = NSImage(named: "Grass05")
            material.roughness.contents = 0.9

        case .grassJungle:
            // 정글 잔디 - Grass06 + 채도 증가
            material.diffuse.contents = NSImage(named: "Grass06")
            material.roughness.contents = 0.95
            material.shaderModifiers = [
                .surface: """
                    // 진하고 울창한 느낌
                    _surface.diffuse.rgb *= 0.85;
                """
            ]

        case .grassSpring:
            // 봄 잔디 - Grass07 (밝은 연두색)
            material.diffuse.contents = NSImage(named: "Grass07")
            material.roughness.contents = 0.75

        case .grassAutumn:
            // 가을 잔디 - Grass08 + 붉은 필터
            material.diffuse.contents = NSImage(named: "Grass08")
            material.roughness.contents = 0.85
            material.shaderModifiers = [
                .surface: """
                    // 붉은 가을 느낌
                    _surface.diffuse.r *= 1.1;
                    _surface.diffuse.g *= 0.9;
                    _surface.diffuse.b *= 0.7;
                """
            ]

        case .grassSwamp:
            // 늪지 잔디 - Grass09 + 어두운 필터
            material.diffuse.contents = NSImage(named: "Grass09")
            material.roughness.contents = 0.95
            material.metalness.contents = 0.2
            material.shaderModifiers = [
                .surface: """
                    // 어둡고 축축한 느낌
                    _surface.diffuse.rgb *= 0.6;
                    _surface.diffuse.g *= 1.1;
                """
            ]

        case .grassRocky:
            // 바위 잔디 - Grass10 + 밝기 조정
            material.diffuse.contents = NSImage(named: "Grass10")
            material.roughness.contents = 0.8
            material.shaderModifiers = [
                .surface: """
                    // 성긴 잔디 느낌
                    _surface.diffuse.rgb *= 0.95;
                """
            ]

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
