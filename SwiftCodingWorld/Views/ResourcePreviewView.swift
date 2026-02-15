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

        // 메인 조명 (밝기 감소)
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.light?.color = NSColor(white: 1.0, alpha: 1.0)
        lightNode.light?.intensity = 400  // 기본 1000에서 400으로 감소
        lightNode.position = SCNVector3(x: 3, y: 3, z: 3)
        newScene.rootNode.addChildNode(lightNode)

        // 앰비언트 라이트 (어둡게)
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.color = NSColor(white: 0.15, alpha: 1.0)  // 0.3에서 0.15로 감소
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

// MARK: - Helper Extensions

extension GroundType {
    var displayName: String {
        switch self {
        // 🌱 잔디 타일 (6종)
        case .grass: return "잔디 (일반)"
        case .grassShort: return "잔디 (짧은/골프장)"
        case .grassLush: return "잔디 (무성한)"
        case .grassDry: return "잔디 (마른)"
        case .grassMoss: return "잔디 (이끼)"
        case .grassFlowery: return "잔디 (꽃핀)"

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

        // 🌱 잔디 타일 (6종) - 개별 풀잎 시뮬레이션
        case .grass:
            material.diffuse.contents = NSColor(red: 0.2, green: 0.45, blue: 0.2, alpha: 1.0)
            material.roughness.contents = 0.85
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // === Voronoi 풀 뭉치 ===
                    float2 gridUV = uv * 8.0;
                    float2 gridID = floor(gridUV);
                    float2 gridFract = fract(gridUV);

                    float minDist = 10.0;
                    float2 clumpCenter;
                    for (float y = -1.0; y <= 1.0; y++) {
                        for (float x = -1.0; x <= 1.0; x++) {
                            float2 neighbor = float2(x, y);
                            float2 point = fract(sin(dot(gridID + neighbor, float2(127.1, 311.7))) * 43758.5453);
                            float dist = length(gridFract - neighbor - point);
                            if (dist < minDist) {
                                minDist = dist;
                                clumpCenter = gridID + neighbor + point;
                            }
                        }
                    }

                    float clumpPattern = smoothstep(0.3, 0.0, minDist);
                    float clumpID = fract(sin(dot(clumpCenter, float2(12.9898, 78.233))) * 43758.5453);

                    // === 개별 풀잎 (방향성 스트로크) ===
                    float angle = clumpID * 6.28318 + sin(uv.x * 20.0) * 0.5;
                    float2 rotUV = float2(
                        cos(angle) * uv.x - sin(angle) * uv.y,
                        sin(angle) * uv.x + cos(angle) * uv.y
                    );

                    // 풀잎 스트라이프 (개별 잎처럼)
                    float bladeFreq = 60.0 + clumpID * 40.0;
                    float blade = fract(rotUV.y * bladeFreq + sin(rotUV.x * 30.0) * 0.3);
                    blade = smoothstep(0.3, 0.5, blade) * smoothstep(0.7, 0.5, blade);
                    blade *= smoothstep(1.0, 0.3, minDist); // 뭉치 경계에서 약해짐

                    // === 그림자 (풀 사이) ===
                    float shadow = smoothstep(0.4, 0.1, minDist) * 0.4;

                    // === 손그림 느낌 (불규칙 노이즈) ===
                    float handDrawn = fract(sin(dot(uv * 100.0, float2(39.346, 11.135))) * 22345.678);

                    // === 색상 합성 ===
                    float3 veryDark = float3(0.12, 0.28, 0.12);   // 그림자
                    float3 dark = float3(0.20, 0.40, 0.18);       // 어두운 잎
                    float3 medium = float3(0.26, 0.50, 0.22);     // 중간 잎
                    float3 bright = float3(0.32, 0.58, 0.26);     // 밝은 잎

                    float3 grassColor = mix(veryDark, dark, clumpPattern);
                    grassColor = mix(grassColor, medium, blade * 0.8);
                    grassColor = mix(grassColor, bright, blade * clumpID * 0.5);
                    grassColor -= shadow;
                    grassColor *= 0.95 + handDrawn * 0.1;

                    _surface.diffuse.rgb = grassColor;

                    // === 노멀 맵 (입체감) ===
                    _surface.normal = normalize(_surface.normal + float3(
                        (blade - 0.5) * 0.4,
                        1.0,
                        (clumpPattern - 0.5) * 0.3
                    ));
                """
            ]

        case .grassShort:
            material.diffuse.contents = NSColor(red: 0.28, green: 0.52, blue: 0.25, alpha: 1.0)
            material.roughness.contents = 0.7
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 잔디깎기 라인 (골프장 느낌)
                    float mowLines = sin(uv.y * 3.14159 * 12.0) * 0.5 + 0.5;
                    mowLines = smoothstep(0.35, 0.65, mowLines);

                    // 부드러운 변화
                    float softWave = sin(uv.x * 3.14159 * 3.0) * sin(uv.y * 3.14159 * 2.5) * 0.5 + 0.5;

                    // 미세 텍스처
                    float microNoise = fract(sin(dot(uv * 150.0, float2(12.9898, 78.233))) * 43758.5453);

                    // 진한 색상 (CoC 스타일)
                    float3 darkGreen = float3(0.24, 0.45, 0.22);
                    float3 mediumGreen = float3(0.30, 0.55, 0.27);
                    float3 brightGreen = float3(0.36, 0.62, 0.32);

                    // 매끄러운 합성
                    float3 grassColor = mix(darkGreen, mediumGreen, mowLines);
                    grassColor = mix(grassColor, brightGreen, softWave * 0.4);
                    grassColor *= 0.92 + microNoise * 0.08;

                    _surface.diffuse.rgb = grassColor;
                    _surface.roughness = 0.65;
                """
            ]

        case .grassLush:
            material.diffuse.contents = NSColor(red: 0.18, green: 0.40, blue: 0.18, alpha: 1.0)
            material.roughness.contents = 0.95
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 큰 풀 덤불 (매우 명확한 뭉치)
                    float2 clumpUV = floor(uv * 7.0);
                    float clumpNoise = fract(sin(dot(clumpUV, float2(12.9898, 78.233))) * 43758.5453);
                    float clumpSize = smoothstep(0.15, 0.85, clumpNoise);

                    // 풀 방향 (랜덤 회전)
                    float angle = clumpNoise * 6.28318;
                    float2 rotUV = float2(
                        uv.x * cos(angle) - uv.y * sin(angle),
                        uv.x * sin(angle) + uv.y * cos(angle)
                    );

                    // 풀잎 스트라이프 (진한 대비)
                    float bladePattern = sin(rotUV.y * 3.14159 * 70.0) * 0.5 + 0.5;
                    bladePattern = pow(bladePattern, 3.0);

                    // 덤불 사이 그림자
                    float shadow = smoothstep(0.25, 0.75, clumpSize);

                    // CoC 스타일: 매우 진한 숲 색상
                    float3 deepShadow = float3(0.12, 0.28, 0.12);
                    float3 darkGreen = float3(0.18, 0.38, 0.18);
                    float3 mediumGreen = float3(0.24, 0.48, 0.22);
                    float3 brightGreen = float3(0.30, 0.56, 0.26);

                    // 강한 대비 레이어링
                    float3 grassColor = mix(deepShadow, darkGreen, shadow);
                    grassColor = mix(grassColor, mediumGreen, clumpSize * 0.6);
                    grassColor = mix(grassColor, brightGreen, clumpSize * bladePattern * 0.3);

                    _surface.diffuse.rgb = grassColor;
                    _surface.normal = normalize(_surface.normal + float3(
                        (clumpSize - 0.5) * 0.5,
                        1.0,
                        (shadow - 0.5) * 0.4
                    ));
                """
            ]

        case .grassDry:
            material.diffuse.contents = NSColor(red: 0.42, green: 0.38, blue: 0.22, alpha: 1.0)
            material.roughness.contents = 0.95
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 죽은 풀 패치 (명확한 경계)
                    float2 patchUV = floor(uv * 10.0);
                    float patchNoise = fract(sin(dot(patchUV, float2(12.9898, 78.233))) * 43758.5453);
                    float deadArea = smoothstep(0.25, 0.75, patchNoise);

                    // 드문드문 남은 풀
                    float sparseGrass = fract(sin(dot(uv * 65.0, float2(39.346, 11.135))) * 22345.678);
                    sparseGrass = step(0.65, sparseGrass);

                    // 노출된 흙
                    float soilPattern = fract(sin(dot(floor(uv * 20.0), float2(73.123, 45.678))) * 12345.678);
                    float soilVisible = step(0.7, soilPattern);

                    // CoC 스타일: 건조한 황갈색
                    float3 darkSoil = float3(0.32, 0.28, 0.16);
                    float3 dryBrown = float3(0.42, 0.36, 0.20);
                    float3 deadYellow = float3(0.48, 0.42, 0.24);
                    float3 paleYellow = float3(0.54, 0.48, 0.28);

                    // 강한 대비
                    float3 grassColor = mix(darkSoil, dryBrown, deadArea);
                    grassColor = mix(grassColor, deadYellow, patchNoise * 0.6);
                    grassColor = mix(grassColor, paleYellow, sparseGrass * 0.3);
                    grassColor = mix(grassColor, darkSoil, soilVisible * 0.4);

                    _surface.diffuse.rgb = grassColor;
                """
            ]

        case .grassMoss:
            material.diffuse.contents = NSColor(red: 0.18, green: 0.42, blue: 0.35, alpha: 1.0)
            material.roughness.contents = 0.8
            material.metalness.contents = 0.15
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 이끼 덩어리 (명확한 스팟)
                    float2 mossUV = floor(uv * 12.0);
                    float mossNoise = fract(sin(dot(mossUV, float2(12.9898, 78.233))) * 43758.5453);
                    float mossArea = smoothstep(0.2, 0.8, mossNoise);

                    // 이끼 스팟 (원형)
                    float2 cellUV = fract(uv * 15.0);
                    float spotDist = distance(cellUV, float2(0.5, 0.5));
                    float spotPattern = smoothstep(0.35, 0.15, spotDist);
                    float hasSpot = step(0.55, fract(sin(dot(floor(uv * 15.0), float2(39.346, 11.135))) * 22345.678));
                    spotPattern *= hasSpot;

                    // 습기 (어두운 영역)
                    float wetness = sin(uv.x * 3.14159 * 4.0) * sin(uv.y * 3.14159 * 3.5) * 0.5 + 0.5;

                    // CoC 스타일: 진한 청록색
                    float3 deepMoss = float3(0.14, 0.32, 0.28);
                    float3 darkMoss = float3(0.18, 0.40, 0.34);
                    float3 mediumMoss = float3(0.22, 0.48, 0.40);
                    float3 brightCyan = float3(0.26, 0.54, 0.45);

                    // 레이어 합성
                    float3 mossColor = mix(deepMoss, darkMoss, mossArea);
                    mossColor = mix(mossColor, mediumMoss, wetness * 0.5);
                    mossColor = mix(mossColor, brightCyan, spotPattern * 0.7);

                    _surface.diffuse.rgb = mossColor;
                    _surface.roughness = mix(0.8, 0.5, wetness * 0.4);
                    _surface.metalness = 0.1 + wetness * 0.15;
                """
            ]

        case .grassFlowery:
            material.diffuse.contents = NSColor(red: 0.22, green: 0.48, blue: 0.20, alpha: 1.0)
            material.roughness.contents = 0.85
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 잔디 베이스 (CoC 스타일 진한 색)
                    float grassPatch = sin(uv.x * 3.14159 * 3.5) * sin(uv.y * 3.14159 * 2.5) * 0.5 + 0.5;
                    float grassNoise = fract(sin(dot(uv * 70.0, float2(12.9898, 78.233))) * 43758.5453);
                    float3 darkGreen = float3(0.18, 0.40, 0.18);
                    float3 mediumGreen = float3(0.24, 0.50, 0.22);
                    float3 brightGreen = float3(0.28, 0.56, 0.24);
                    float3 grassColor = mix(darkGreen, mediumGreen, grassPatch);
                    grassColor = mix(grassColor, brightGreen, grassNoise * 0.4);

                    // 꽃 패턴
                    float2 flowerUV = fract(uv * 14.0);
                    float flowerDist = distance(flowerUV, float2(0.5, 0.5));
                    float petalAngle = atan2(flowerUV.y - 0.5, flowerUV.x - 0.5);
                    float petalPattern = sin(petalAngle * 5.0) * 0.08 + 0.12;
                    float isFlower = smoothstep(petalPattern + 0.06, petalPattern - 0.02, flowerDist);
                    float flowerExists = step(0.45, fract(sin(dot(floor(uv * 14.0), float2(12.9898, 78.233))) * 43758.5453));
                    isFlower *= flowerExists;

                    // 꽃 색상 (밝고 선명하게)
                    float flowerSeed = fract(sin(dot(floor(uv * 14.0), float2(39.346, 11.135))) * 22345.678);
                    float3 flowerColor;
                    if (flowerSeed < 0.25) {
                        flowerColor = float3(0.95, 0.80, 0.15);  // 노란색
                    } else if (flowerSeed < 0.5) {
                        flowerColor = float3(0.95, 0.50, 0.70);  // 분홍색
                    } else if (flowerSeed < 0.75) {
                        flowerColor = float3(0.90, 0.90, 0.98);  // 흰색
                    } else {
                        flowerColor = float3(0.75, 0.45, 0.85);  // 보라색
                    }

                    // 꽃 중심부
                    float flowerCore = smoothstep(0.06, 0.02, flowerDist) * flowerExists;
                    float3 coreColor = float3(0.75, 0.55, 0.15);

                    // 최종 합성
                    float3 finalColor = grassColor;
                    finalColor = mix(finalColor, flowerColor, isFlower * 0.95);
                    finalColor = mix(finalColor, coreColor, flowerCore * 0.85);

                    _surface.diffuse.rgb = finalColor;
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
