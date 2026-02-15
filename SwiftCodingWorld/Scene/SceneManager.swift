import SceneKit
import SwiftUI

class SceneManager: ObservableObject {
    let scene: SCNScene
    private var world: WorldModel
    
    private var characterNode: SCNNode!
    private var speechBubbleNode: SCNNode?
    private var gemNodes: [String: SCNNode] = [:]
    private var switchNodes: [String: SCNNode] = [:]
    private var switchLightNodes: [String: SCNNode] = [:]
    
    private let tileSize: Float = 1.0
    private let tileHeight: Float = 0.3
    private let waterLevel: Float = -0.5
    
    // MARK: - PBR 텍스처 캐시
    private var textureCache: [String: NSImage] = [:]
    
    /// PBR 텍스처 세트
    struct PBRTextureSet {
        var color: NSImage?
        var normal: NSImage?
        var roughness: NSImage?
        var metalness: NSImage?
        var ao: NSImage?
    }
    private var pbrTextureCache: [String: PBRTextureSet] = [:]
    
    init(world: WorldModel) {
        self.scene = SCNScene()
        self.world = world
        setupScene()
    }
    
    // MARK: - Scene Setup (CodeRuins 세계관)
    private func setupScene() {
        // 고대 유적 하늘 - 새벽녘의 신비로운 색감
        setupSkyGradient()
        
        // 안개 - 신비로운 분위기
        scene.fogStartDistance = 10
        scene.fogEndDistance = 25
        scene.fogColor = NSColor(red: 0.4, green: 0.5, blue: 0.55, alpha: 1.0)
        scene.fogDensityExponent = 1.5
        
        setupCamera()
        setupLighting()
        setupWater()
        setupTiles()
        setupGems()
        setupSwitches()
        setupCharacter()
        setupFloatingIslands()
        setupTrees()
        setupGrassBlades()
        setupRocks()
        setupFlowers()
        setupMushrooms()
        setupCrystals()
        setupWaterPlants()
        setupAncientRunes()
        setupParticles()
    }
    
    // MARK: - Sky (CodeRuins)
    private func setupSkyGradient() {
        let skySize: CGFloat = 512
        let skyImage = NSImage(size: NSSize(width: skySize, height: skySize))
        
        skyImage.lockFocus()
        // 새벽녘 하늘 그라데이션 - 청록/금색/보라
        let gradient = NSGradient(colors: [
            NSColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0),   // 상단: 깊은 남색
            NSColor(red: 0.25, green: 0.4, blue: 0.5, alpha: 1.0),   // 중상단: 청록
            NSColor(red: 0.5, green: 0.45, blue: 0.4, alpha: 1.0),   // 중간: 따뜻한 회색
            NSColor(red: 0.7, green: 0.55, blue: 0.4, alpha: 1.0),   // 하단: 새벽 금빛
        ])
        gradient?.draw(in: NSRect(origin: .zero, size: NSSize(width: skySize, height: skySize)), angle: 90)
        skyImage.unlockFocus()
        
        scene.background.contents = skyImage
    }
    
    // MARK: - Camera
    private func setupCamera() {
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.usesOrthographicProjection = true
        cameraNode.camera?.orthographicScale = 4.0
        cameraNode.camera?.zNear = 0.1
        cameraNode.camera?.zFar = 100
        
        // 더 위에서 내려다보는 각도 (수평선 아래로 안 보이게)
        let distance: Float = 12.0
        cameraNode.position = SCNVector3(distance * 0.5, distance * 1.2, distance * 0.5)
        cameraNode.look(at: SCNVector3(Float(world.width) / 2.0, 0.3, Float(world.depth) / 2.0))
        
        scene.rootNode.addChildNode(cameraNode)
    }
    
    // MARK: - Lighting (고대 유적 분위기)
    private func setupLighting() {
        // 메인 라이트 - 새벽 햇살 (따뜻한 금빛)
        let sunNode = SCNNode()
        sunNode.light = SCNLight()
        sunNode.light?.type = .directional
        sunNode.light?.color = NSColor(red: 1.0, green: 0.9, blue: 0.7, alpha: 1.0)
        sunNode.light?.intensity = 800
        sunNode.light?.temperature = 4500 // 따뜻한 톤
        sunNode.light?.castsShadow = true
        sunNode.light?.shadowMapSize = CGSize(width: 4096, height: 4096)
        sunNode.light?.shadowMode = .deferred
        sunNode.light?.shadowSampleCount = 16
        sunNode.light?.shadowRadius = 4
        sunNode.light?.shadowColor = NSColor(red: 0.1, green: 0.15, blue: 0.2, alpha: 0.5)
        sunNode.eulerAngles = SCNVector3(-Float.pi / 4, Float.pi / 5, 0)
        scene.rootNode.addChildNode(sunNode)
        
        // 앰비언트 - 청록빛 (고대 회로의 잔광)
        let ambientNode = SCNNode()
        ambientNode.light = SCNLight()
        ambientNode.light?.type = .ambient
        ambientNode.light?.color = NSColor(red: 0.3, green: 0.45, blue: 0.5, alpha: 1.0)
        ambientNode.light?.intensity = 400
        scene.rootNode.addChildNode(ambientNode)
        
        // 필 라이트 - 신비로운 청록빛 (반대편에서)
        let fillNode = SCNNode()
        fillNode.light = SCNLight()
        fillNode.light?.type = .directional
        fillNode.light?.color = NSColor(red: 0.4, green: 0.7, blue: 0.8, alpha: 1.0)
        fillNode.light?.intensity = 250
        fillNode.eulerAngles = SCNVector3(-Float.pi / 6, -Float.pi / 2, 0)
        scene.rootNode.addChildNode(fillNode)
        
        // 림 라이트 - 금빛 가장자리 (신성한 느낌)
        let rimNode = SCNNode()
        rimNode.light = SCNLight()
        rimNode.light?.type = .directional
        rimNode.light?.color = NSColor(red: 1.0, green: 0.85, blue: 0.5, alpha: 1.0)
        rimNode.light?.intensity = 150
        rimNode.eulerAngles = SCNVector3(Float.pi / 5, Float.pi, 0)
        scene.rootNode.addChildNode(rimNode)
    }
    
    // MARK: - Water (고대 마법의 물)
    private func setupWater() {
        let waterGeometry = SCNPlane(width: 30, height: 30)
        waterGeometry.widthSegmentCount = 48
        waterGeometry.heightSegmentCount = 48
        
        let waterMaterial = SCNMaterial()
        waterMaterial.diffuse.contents = NSColor(red: 0.1, green: 0.3, blue: 0.35, alpha: 1.0)
        waterMaterial.specular.contents = NSColor(red: 0.8, green: 0.9, blue: 0.95, alpha: 1.0)
        waterMaterial.shininess = 0.95
        waterMaterial.transparency = 0.7
        waterMaterial.isDoubleSided = true
        waterMaterial.writesToDepthBuffer = true
        waterMaterial.readsFromDepthBuffer = true
        waterMaterial.blendMode = .alpha
        waterMaterial.lightingModel = .physicallyBased
        waterMaterial.metalness.contents = 0.15
        waterMaterial.roughness.contents = 0.15
        
        // 고대 마법의 물 - 청록빛 + 신비로운 빛
        waterMaterial.shaderModifiers = [
            .geometry: """
                float2 uv = _geometry.texcoords[0];
                float time = scn_frame.time;
                
                // 느린 파도 (고요하지만 살아있는 느낌)
                float wave1 = sin(uv.x * 6.0 + time * 1.2) * 0.02;
                float wave2 = sin(uv.y * 5.0 + time * 1.0) * 0.015;
                float wave3 = sin((uv.x + uv.y) * 4.0 + time * 0.8) * 0.01;
                
                _geometry.position.y += wave1 + wave2 + wave3;
                
                float dx = cos(uv.x * 6.0 + time * 1.2) * 0.12;
                float dz = cos(uv.y * 5.0 + time * 1.0) * 0.09;
                _geometry.normal = normalize(float3(-dx, 1.0, -dz));
            """,
            
            .surface: """
                float time = scn_frame.time;
                float2 uv = _surface.diffuseTexcoord;
                
                float3 viewDir = normalize(_surface.view);
                float fresnel = pow(1.0 - saturate(dot(_surface.normal, viewDir)), 3.0);
                
                // 고대 물 색상 (깊은 청록)
                float3 deepColor = float3(0.02, 0.12, 0.18);
                float3 shallowColor = float3(0.1, 0.35, 0.4);
                float3 glowColor = float3(0.2, 0.7, 0.65); // 마법의 청록빛
                
                float3 waterColor = mix(deepColor, shallowColor, fresnel * 0.6 + 0.2);
                
                float spec = pow(saturate(dot(_surface.normal, normalize(float3(0.3, 0.8, 0.4) + viewDir))), 64.0);
                
                _surface.diffuse.rgb = waterColor;
                _surface.emission.rgb = glowColor * fresnel * 0.2;
                _surface.transparent = float4(0.0, 0.0, 0.0, mix(0.35, 0.2, fresnel));
            """
        ]
        
        waterGeometry.materials = [waterMaterial]
        
        let waterNode = SCNNode(geometry: waterGeometry)
        waterNode.eulerAngles.x = -.pi / 2
        waterNode.position = SCNVector3(Float(world.width) / 2.0, waterLevel, Float(world.depth) / 2.0)
        waterNode.castsShadow = false
        waterNode.renderingOrder = 100
        scene.rootNode.addChildNode(waterNode)
    }
    
    // MARK: - Tiles
    private func setupTiles() {
        print("🛠️ setupTiles - showcaseMode: \(world.showcaseMode)")
        
        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }
                
                // 🛠️ 쇼케이스 모드: 다양한 타일 타입 표시
                let tile: Tile
                if world.showcaseMode == .tiles {
                    tile = getShowcaseTile(x: x, z: z)
                    print("🎨 Showcase tile at (\(x),\(z)): \(tile.ground)")
                } else if let customMap = world.groundTypeMap, z < customMap.count, x < customMap[z].count {
                    tile = Tile(ground: customMap[z][x], object: .none)
                } else {
                    tile = Tile.from(legacy: world.tiles[z][x])
                }
                
                createTile(x: x, z: z, height: world.heights[z][x], tile: tile)
            }
        }
        
        // 섬 가장자리 경사면 추가
        setupIslandEdges()
    }
    
    // 🛠️ 타일 쇼케이스용 - X,Z 좌표에 따라 다른 바닥 타입
    private func getShowcaseTile(x: Int, z: Int) -> Tile {
        // 열(x)과 행(z)에 따라 다른 GroundType 적용
        // z=1: 기본 타일 (grass, dirt, stone, path)
        // z=2: 길 타일 (cobblestone, brickPath, woodPath)
        // z=3: PBR 타일 (metalTile, leatherTile, stonePBR, woodPBR)
        let groundType: GroundType
        
        switch z {
        case 1: // 기본 타일
            switch x {
            case 1: groundType = .grass
            case 2: groundType = .dirt
            case 3: groundType = .stone
            case 4: groundType = .path
            default: groundType = .grass
            }
        case 2: // 길 타일
            switch x {
            case 1: groundType = .cobblestone
            case 2: groundType = .brickPath
            case 3: groundType = .woodPath
            case 4: groundType = .path
            default: groundType = .cobblestone
            }
        case 3: // 🆕 PBR 텍스처 타일
            switch x {
            case 1: groundType = .metalTile
            case 2: groundType = .leatherTile
            case 3: groundType = .stonePBR
            case 4: groundType = .woodPBR
            default: groundType = .stonePBR
            }
        default:
            groundType = .grass
        }
        return Tile(ground: groundType, object: .none)
    }
    
    // MARK: - 섬 가장자리 (부드럽게 물로 이어짐)
    private func setupIslandEdges() {
        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }
                
                // 각 방향으로 빈 공간이 있는지 확인하고 경사면 추가
                let neighbors: [(dx: Int, dz: Int, rotY: CGFloat)] = [
                    (0, -1, 0),           // North
                    (1, 0, CGFloat.pi / 2),   // East
                    (0, 1, CGFloat.pi),       // South
                    (-1, 0, -CGFloat.pi / 2)  // West
                ]
                
                for (dx, dz, rotY) in neighbors {
                    let nx = x + dx
                    let nz = z + dz
                    
                    // 범위 밖이거나 빈 공간이면 경사면 추가
                    let isEmpty = nx < 0 || nx >= world.width || nz < 0 || nz >= world.depth || world.tiles[nz][nx] == .empty
                    
                    if isEmpty {
                        createIslandSlope(x: x, z: z, rotation: rotY, direction: (dx, dz))
                    }
                }
            }
        }
    }
    
    private func createIslandSlope(x: Int, z: Int, rotation: CGFloat, direction: (Int, Int)) {
        // 경사면 위치 (타일 가장자리)
        let slopeWidth: CGFloat = 0.45
        let slopeHeight: CGFloat = CGFloat(tileHeight) + 0.25
        let slopeDepth: CGFloat = 0.35
        
        // 삼각형 경사면 생성 (직접 geometry로)
        let vertices: [SCNVector3] = [
            // 위쪽 (타일과 맞닿는 부분)
            SCNVector3(-slopeWidth, slopeHeight / 2, 0),
            SCNVector3(slopeWidth, slopeHeight / 2, 0),
            // 아래쪽 (물쪽으로 내려가는 부분)
            SCNVector3(-slopeWidth, -slopeHeight / 2, slopeDepth),
            SCNVector3(slopeWidth, -slopeHeight / 2, slopeDepth),
        ]
        
        let indices: [Int32] = [
            0, 2, 1,  // 상단 삼각형 1
            1, 2, 3,  // 상단 삼각형 2
        ]
        
        let vertexSource = SCNGeometrySource(vertices: vertices)
        let indexData = Data(bytes: indices, count: indices.count * MemoryLayout<Int32>.size)
        let element = SCNGeometryElement(data: indexData, primitiveType: .triangles, primitiveCount: 2, bytesPerIndex: MemoryLayout<Int32>.size)
        
        let slopeGeometry = SCNGeometry(sources: [vertexSource], elements: [element])
        
        // 경사면 재질 (흙 + 잔디)
        let slopeMaterial = SCNMaterial()
        slopeMaterial.diffuse.contents = NSColor(red: 0.42, green: 0.38, blue: 0.28, alpha: 1.0)
        slopeMaterial.roughness.contents = 0.9
        slopeMaterial.isDoubleSided = true
        slopeGeometry.materials = [slopeMaterial]
        
        let slopeNode = SCNNode(geometry: slopeGeometry)
        
        // 위치 계산 (타일 가장자리)
        let offsetX = Float(direction.0) * tileSize * 0.48
        let offsetZ = Float(direction.1) * tileSize * 0.48
        slopeNode.position = worldPosition(x: x, z: z, y: 0)
        slopeNode.position.x += CGFloat(offsetX)
        slopeNode.position.z += CGFloat(offsetZ)
        slopeNode.position.y = CGFloat(waterLevel) + 0.1
        slopeNode.eulerAngles.y = rotation
        
        scene.rootNode.addChildNode(slopeNode)
        
        // 흙 기둥 (타일 아래에서 물까지)
        let pillarHeight = Float(tileHeight) + 0.3 - waterLevel
        let pillar = SCNBox(width: slopeWidth * 1.8, height: CGFloat(pillarHeight), length: 0.2, chamferRadius: 0.02)
        let pillarMaterial = SCNMaterial()
        pillarMaterial.diffuse.contents = NSColor(red: 0.38, green: 0.3, blue: 0.22, alpha: 1.0)
        pillarMaterial.roughness.contents = 0.95
        pillar.materials = [pillarMaterial]
        
        let pillarNode = SCNNode(geometry: pillar)
        pillarNode.position = worldPosition(x: x, z: z, y: waterLevel + pillarHeight / 2 - 0.1)
        pillarNode.position.x += CGFloat(offsetX) * 1.1
        pillarNode.position.z += CGFloat(offsetZ) * 1.1
        pillarNode.eulerAngles.y = rotation
        
        scene.rootNode.addChildNode(pillarNode)
    }
    
    private func createTile(x: Int, z: Int, height: Int, tile: Tile) {
        let container = SCNNode()
        let baseHeightF = tileHeight + Float(height) * tileHeight
        let baseHeight = CGFloat(baseHeightF)
        
        // 측면 (흙) 높이
        let sideHeight: CGFloat = baseHeight + 0.15
        
        // 메인 타일 - 둥근 모서리
        let mainBox = SCNBox(width: CGFloat(tileSize * 0.98),
                            height: sideHeight,
                            length: CGFloat(tileSize * 0.98),
                            chamferRadius: 0.06)
        
        // 🎨 상단 재질 - groundType에 따라 다르게!
        let topMaterial = createGroundMaterial(for: tile.ground)
        
        // 측면 재질 - 오렌지-갈색 줄무늬
        let sideMaterial = SCNMaterial()
        sideMaterial.diffuse.contents = NSColor(red: 0.72, green: 0.52, blue: 0.35, alpha: 1.0)
        sideMaterial.roughness.contents = 0.85
        sideMaterial.lightingModel = .physicallyBased
        sideMaterial.shaderModifiers = [
            .surface: """
                float3 pos = _surface.position;
                float2 uv = _surface.diffuseTexcoord;
                
                // 수평 줄무늬 (지층)
                float stripe = fract(pos.y * 12.0);
                float band = smoothstep(0.0, 0.15, stripe) * smoothstep(0.5, 0.35, stripe);
                
                float3 lightBand = float3(0.82, 0.62, 0.42);
                float3 darkBand = float3(0.65, 0.45, 0.3);
                float3 bandColor = mix(darkBand, lightBand, band);
                
                float noise = fract(sin(dot(uv * 20.0, float2(12.9898, 78.233))) * 43758.5453);
                bandColor = mix(bandColor, bandColor * 0.95, noise * 0.2);
                
                _surface.diffuse.rgb = bandColor;
            """
        ]
        
        // 하단 재질
        let bottomMaterial = SCNMaterial()
        bottomMaterial.diffuse.contents = NSColor(red: 0.55, green: 0.4, blue: 0.28, alpha: 1.0)
        
        // SCNBox: front, right, back, left, top, bottom
        mainBox.materials = [sideMaterial, sideMaterial, sideMaterial, sideMaterial, topMaterial, bottomMaterial]
        
        let mainNode = SCNNode(geometry: mainBox)
        mainNode.position = SCNVector3(0, sideHeight / 2 - 0.08, 0)
        mainNode.castsShadow = true
        container.addChildNode(mainNode)
        
        container.position = worldPosition(x: x, z: z, y: 0)
        scene.rootNode.addChildNode(container)
    }
    
    // MARK: - PBR 텍스처 로딩 (번들 방식)
    private func loadPBRTextureSet(named name: String) -> PBRTextureSet {
        // 캐시 확인
        if let cached = pbrTextureCache[name] {
            return cached
        }
        
        var textureSet = PBRTextureSet()
        let prefix = name.lowercased()
        
        // 번들에서 텍스처 로딩
        // 파일명 형식: {material}-{type}.png (예: stone-color.png)
        textureSet.color = loadTextureFromBundle(named: "\(prefix)-color")
        textureSet.normal = loadTextureFromBundle(named: "\(prefix)-normal")
        textureSet.roughness = loadTextureFromBundle(named: "\(prefix)-roughness")
        textureSet.metalness = loadTextureFromBundle(named: "\(prefix)-metalness")
        textureSet.ao = loadTextureFromBundle(named: "\(prefix)-ao")
        
        // 캐시에 저장
        pbrTextureCache[name] = textureSet
        
        print("📦 Loaded PBR textures for '\(name)': color=\(textureSet.color != nil), normal=\(textureSet.normal != nil), roughness=\(textureSet.roughness != nil)")
        
        return textureSet
    }
    
    /// 번들에서 텍스처 이미지 로딩
    private func loadTextureFromBundle(named name: String) -> NSImage? {
        // 1. 먼저 번들에서 찾기
        if let url = Bundle.main.url(forResource: name, withExtension: "png") {
            return NSImage(contentsOf: url)
        }
        
        // 2. Textures 서브디렉토리에서 찾기
        if let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Textures") {
            return NSImage(contentsOf: url)
        }
        
        // 3. jpg 확장자 시도
        if let url = Bundle.main.url(forResource: name, withExtension: "jpg") {
            return NSImage(contentsOf: url)
        }
        
        return nil
    }
    
    /// PBR 텍스처 기반 재질 생성
    private func createPBRMaterial(for groundType: GroundType) -> SCNMaterial {
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        
        guard let textureName = groundType.pbrTextureName else {
            material.diffuse.contents = groundType.color
            return material
        }
        
        let textureSet = loadPBRTextureSet(named: textureName)
        
        // Color (Diffuse/Albedo)
        if let colorTex = textureSet.color {
            material.diffuse.contents = colorTex
            material.diffuse.wrapS = .repeat
            material.diffuse.wrapT = .repeat
            // 타일링을 위한 스케일 (작은 타일에 텍스처가 잘 보이도록)
            material.diffuse.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        } else {
            material.diffuse.contents = groundType.color
        }
        
        // Normal Map (입체감)
        if let normalTex = textureSet.normal {
            material.normal.contents = normalTex
            material.normal.wrapS = .repeat
            material.normal.wrapT = .repeat
            material.normal.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
            material.normal.intensity = 1.0
        }
        
        // Roughness (표면 거칠기)
        if let roughnessTex = textureSet.roughness {
            material.roughness.contents = roughnessTex
            material.roughness.wrapS = .repeat
            material.roughness.wrapT = .repeat
            material.roughness.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        } else {
            // 기본값 설정
            switch groundType {
            case .metalTile:
                material.roughness.contents = 0.25  // 금속은 매끈
            case .leatherTile:
                material.roughness.contents = 0.65  // 가죽은 약간 거침
            case .stonePBR:
                material.roughness.contents = 0.7   // 돌은 거침
            case .woodPBR:
                material.roughness.contents = 0.55  // 나무는 중간
            default:
                material.roughness.contents = 0.5
            }
        }
        
        // Metalness (금속성)
        if let metalnessTex = textureSet.metalness {
            material.metalness.contents = metalnessTex
            material.metalness.wrapS = .repeat
            material.metalness.wrapT = .repeat
            material.metalness.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        } else {
            // 기본값 설정
            switch groundType {
            case .metalTile:
                material.metalness.contents = 0.9   // 금속은 높음
            case .leatherTile:
                material.metalness.contents = 0.0   // 가죽은 비금속
            case .stonePBR:
                material.metalness.contents = 0.05  // 돌은 약간
            case .woodPBR:
                material.metalness.contents = 0.0   // 나무는 비금속
            default:
                material.metalness.contents = 0.0
            }
        }
        
        // AO (Ambient Occlusion - 주변광 차폐)
        if let aoTex = textureSet.ao {
            material.ambientOcclusion.contents = aoTex
            material.ambientOcclusion.wrapS = .repeat
            material.ambientOcclusion.wrapT = .repeat
            material.ambientOcclusion.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        }
        
        return material
    }
    
    // MARK: - Ground Materials by Type (Enhanced)
    private func createGroundMaterial(for groundType: GroundType) -> SCNMaterial {
        // 🆕 PBR 텍스처 타일인 경우
        if groundType.usesPBRTexture {
            return createPBRMaterial(for: groundType)
        }
        
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        
        // 🛠️ 디버그: 쇼케이스 모드에서는 확연히 다른 기본 색상 적용
        let isShowcase = world.showcaseMode == .tiles
        
        switch groundType {
        case .grass:
            // 잔디: Swift Playgrounds 스타일 - 선명한 녹색 + 노란 패치
            material.diffuse.contents = NSColor(red: 0.45, green: 0.65, blue: 0.25, alpha: 1.0)
            material.roughness.contents = 0.75
            material.metalness.contents = 0.0
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    
                    // 노이즈 생성
                    float noise1 = fract(sin(dot(uv * 25.0, float2(12.9898, 78.233))) * 43758.5453);
                    float noise2 = fract(sin(dot(uv * 50.0, float2(39.346, 11.135))) * 43758.5453);
                    float noise3 = fract(sin(dot(uv * 10.0, float2(73.156, 52.235))) * 43758.5453);
                    
                    // 색상 팔레트
                    float3 grassBright = float3(0.5, 0.72, 0.28);    // 밝은 연두
                    float3 grassMid = float3(0.4, 0.62, 0.22);       // 중간 녹색
                    float3 grassDark = float3(0.32, 0.52, 0.18);     // 어두운 녹색
                    float3 yellowPatch = float3(0.65, 0.62, 0.3);    // 노란 패치 (마른 잔디)
                    float3 brownPatch = float3(0.5, 0.45, 0.25);     // 갈색 패치
                    
                    // 기본 잔디색 (변화있게)
                    float3 baseGrass = mix(grassMid, grassBright, noise1 * 0.5);
                    baseGrass = mix(baseGrass, grassDark, noise2 * 0.3);
                    
                    // 노란 패치 (큰 얼룩)
                    float yellowBlob = smoothstep(0.55, 0.7, noise3);
                    baseGrass = mix(baseGrass, yellowPatch, yellowBlob * 0.5);
                    
                    // 작은 갈색 점들
                    float brownDots = smoothstep(0.8, 0.85, noise1) * smoothstep(0.75, 0.8, noise2);
                    baseGrass = mix(baseGrass, brownPatch, brownDots * 0.4);
                    
                    // 가장자리 어둡게 (AO 느낌)
                    float edgeX = smoothstep(0.0, 0.15, uv.x) * smoothstep(1.0, 0.85, uv.x);
                    float edgeY = smoothstep(0.0, 0.15, uv.y) * smoothstep(1.0, 0.85, uv.y);
                    float edge = edgeX * edgeY;
                    baseGrass *= 0.75 + edge * 0.25;
                    
                    // 미세한 풀잎 패턴
                    float blade = fract(uv.x * 60.0 + noise1 * 3.0);
                    blade = smoothstep(0.4, 0.5, blade) * smoothstep(0.6, 0.5, blade);
                    baseGrass = mix(baseGrass, baseGrass * 1.1, blade * 0.15);
                    
                    _surface.diffuse.rgb = baseGrass;
                    _surface.roughness = 0.7 + noise1 * 0.15;
                """
            ]
            
        case .dirt:
            // 흙: 선명한 갈색
            material.diffuse.contents = isShowcase
                ? NSColor(red: 0.55, green: 0.35, blue: 0.2, alpha: 1.0)  // 더 선명한 갈색
                : NSColor(red: 0.42, green: 0.32, blue: 0.22, alpha: 1.0)
            material.roughness.contents = 0.92
            material.metalness.contents = 0.0
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    
                    // Voronoi-like pattern for dirt chunks
                    float noise1 = fract(sin(dot(uv * 30.0, float2(12.9898, 78.233))) * 43758.5453);
                    float noise2 = fract(sin(dot(uv * 60.0, float2(39.346, 11.135))) * 43758.5453);
                    float noise3 = fract(sin(dot(uv * 15.0, float2(73.156, 52.235))) * 43758.5453);
                    
                    // Dirt color palette
                    float3 dirtDark = float3(0.28, 0.2, 0.14);
                    float3 dirtMid = float3(0.42, 0.32, 0.22);
                    float3 dirtLight = float3(0.52, 0.42, 0.3);
                    float3 dirtRed = float3(0.48, 0.3, 0.2);
                    
                    float combined = noise1 * 0.6 + noise2 * 0.3 + noise3 * 0.1;
                    float3 dirtColor = mix(dirtDark, dirtMid, combined);
                    dirtColor = mix(dirtColor, dirtLight, noise2 * 0.3);
                    dirtColor = mix(dirtColor, dirtRed, noise3 * 0.2);
                    
                    // Pebble highlights
                    float pebble = smoothstep(0.7, 0.75, noise1) * smoothstep(0.6, 0.65, noise2);
                    dirtColor = mix(dirtColor, dirtLight * 1.2, pebble * 0.4);
                    
                    // Normal variation
                    float3 normal = _surface.normal;
                    normal.x += (noise1 - 0.5) * 0.2;
                    normal.z += (noise2 - 0.5) * 0.2;
                    _surface.normal = normalize(normal);
                    
                    _surface.diffuse.rgb = dirtColor;
                    _surface.roughness = 0.88 + noise1 * 0.1;
                """
            ]
            
        case .stone:
            // 돌: 선명한 회색
            material.diffuse.contents = isShowcase
                ? NSColor(red: 0.55, green: 0.55, blue: 0.6, alpha: 1.0)  // 더 밝은 회색
                : NSColor(red: 0.48, green: 0.48, blue: 0.5, alpha: 1.0)
            material.roughness.contents = 0.7
            material.metalness.contents = 0.1
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    
                    // Multi-scale noise for stone texture
                    float noise1 = fract(sin(dot(uv * 25.0, float2(12.9898, 78.233))) * 43758.5453);
                    float noise2 = fract(sin(dot(uv * 50.0, float2(39.346, 11.135))) * 43758.5453);
                    float noise3 = fract(sin(dot(uv * 100.0, float2(73.156, 52.235))) * 43758.5453);
                    
                    // Stone color with moss hints
                    float3 stoneDark = float3(0.35, 0.35, 0.38);
                    float3 stoneMid = float3(0.5, 0.5, 0.52);
                    float3 stoneLight = float3(0.62, 0.6, 0.58);
                    float3 moss = float3(0.35, 0.45, 0.3);
                    
                    float combined = noise1 * 0.5 + noise2 * 0.35 + noise3 * 0.15;
                    float3 stoneColor = mix(stoneDark, stoneMid, combined);
                    stoneColor = mix(stoneColor, stoneLight, noise3 * 0.3);
                    
                    // Ancient moss in crevices
                    float mossPattern = smoothstep(0.3, 0.5, noise1) * smoothstep(0.7, 0.5, noise2);
                    stoneColor = mix(stoneColor, moss, mossPattern * 0.25);
                    
                    // Crack lines
                    float crack1 = smoothstep(0.48, 0.5, fract(uv.x * 8.0 + noise1 * 2.0));
                    float crack2 = smoothstep(0.48, 0.5, fract(uv.y * 6.0 + noise2 * 2.0));
                    float cracks = max(crack1, crack2) * noise3;
                    stoneColor = mix(stoneColor, stoneDark * 0.7, cracks * 0.4);
                    
                    // Normal for depth
                    float3 normal = _surface.normal;
                    normal.x += (noise1 - 0.5) * 0.25 + cracks * 0.1;
                    normal.z += (noise2 - 0.5) * 0.25;
                    _surface.normal = normalize(normal);
                    
                    _surface.diffuse.rgb = stoneColor;
                    _surface.roughness = 0.65 + noise1 * 0.2;
                    _surface.metalness = 0.05 + noise3 * 0.08;
                """
            ]
            
        case .path:
            // 길: 밝은 베이지 (룬 발광) - 강화 버전
            material.diffuse.contents = isShowcase
                ? NSColor(red: 0.7, green: 0.65, blue: 0.55, alpha: 1.0)
                : NSColor(red: 0.65, green: 0.6, blue: 0.52, alpha: 1.0)
            material.roughness.contents = 0.5
            material.metalness.contents = 0.2
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    float time = scn_frame.time;
                    
                    // 기본 돌 색상
                    float noise1 = fract(sin(dot(uv * 15.0, float2(12.9898, 78.233))) * 43758.5453);
                    float3 pathBase = float3(0.6, 0.55, 0.48);
                    float3 pathLight = float3(0.72, 0.68, 0.6);
                    float3 pathColor = mix(pathBase, pathLight, noise1 * 0.3);
                    
                    // ═══ 굵은 룬 회로 패턴 ═══
                    // 메인 회로 (굵게)
                    float lineWidth = 0.12;
                    float circuit1 = smoothstep(0.5 - lineWidth, 0.5, fract(uv.x * 2.0)) * smoothstep(0.5 + lineWidth, 0.5, fract(uv.x * 2.0));
                    float circuit2 = smoothstep(0.5 - lineWidth, 0.5, fract(uv.y * 2.0)) * smoothstep(0.5 + lineWidth, 0.5, fract(uv.y * 2.0));
                    float circuit = max(circuit1, circuit2);
                    
                    // 노드 포인트 (교차점 - 더 크게)
                    float nodeSize = 0.2;
                    float nodeX = smoothstep(0.5 - nodeSize, 0.5, fract(uv.x * 2.0)) * smoothstep(0.5 + nodeSize, 0.5, fract(uv.x * 2.0));
                    float nodeY = smoothstep(0.5 - nodeSize, 0.5, fract(uv.y * 2.0)) * smoothstep(0.5 + nodeSize, 0.5, fract(uv.y * 2.0));
                    float node = nodeX * nodeY;
                    
                    // 서브 회로 (가는 선)
                    float subCircuit1 = smoothstep(0.48, 0.5, fract(uv.x * 4.0 + 0.25)) * smoothstep(0.52, 0.5, fract(uv.x * 4.0 + 0.25));
                    float subCircuit2 = smoothstep(0.48, 0.5, fract(uv.y * 4.0 + 0.25)) * smoothstep(0.52, 0.5, fract(uv.y * 4.0 + 0.25));
                    float subCircuit = max(subCircuit1, subCircuit2) * 0.5;
                    
                    // ═══ 강한 맥동 발광 ═══
                    float pulse = sin(time * 2.5) * 0.4 + 0.6;
                    float wave = sin(time * 1.5 + uv.x * 6.28 + uv.y * 6.28) * 0.2 + 0.8;
                    
                    // 청록빛 글로우 (더 밝게!)
                    float3 glowColor = float3(0.2, 0.95, 0.9);  // 청록
                    float3 glowColor2 = float3(0.4, 1.0, 0.95); // 밝은 청록
                    
                    float glowIntensity = (circuit * 1.0 + node * 2.0 + subCircuit) * pulse * wave;
                    float3 finalGlow = mix(glowColor, glowColor2, glowIntensity) * glowIntensity;
                    
                    // 회로 부분 어둡게 (각인 느낌)
                    pathColor = mix(pathColor, pathColor * 0.7, (circuit + node) * 0.3);
                    
                    _surface.diffuse.rgb = pathColor;
                    _surface.emission.rgb = finalGlow * 1.2;  // 강한 발광!
                    _surface.metalness = 0.15 + glowIntensity * 0.25;
                    _surface.roughness = 0.45 - glowIntensity * 0.15;
                """
            ]
            
        case .water:
            material.diffuse.contents = NSColor.clear
            material.transparency = 0.0
            
        case .cobblestone:
            // 🆕 자갈길 - 둥근 조약돌 패턴
            material.diffuse.contents = NSColor(red: 0.52, green: 0.48, blue: 0.44, alpha: 1.0)
            material.roughness.contents = 0.8
            material.metalness.contents = 0.05
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    
                    // 조약돌 패턴 (보로노이 느낌)
                    float2 cell = floor(uv * 6.0);
                    float2 f = fract(uv * 6.0);
                    float noise = fract(sin(dot(cell, float2(12.9898, 78.233))) * 43758.5453);
                    
                    // 둥근 돌 형태
                    float2 center = float2(0.5) + (float2(noise, fract(noise * 13.7)) - 0.5) * 0.3;
                    float dist = length(f - center);
                    float stone = smoothstep(0.45, 0.35, dist);
                    
                    // 색상 변화
                    float3 stoneLight = float3(0.6, 0.56, 0.5);
                    float3 stoneMid = float3(0.48, 0.44, 0.4);
                    float3 stoneDark = float3(0.35, 0.32, 0.3);
                    float3 grout = float3(0.3, 0.28, 0.25);
                    
                    float colorVar = fract(noise * 7.3);
                    float3 stoneColor = mix(stoneMid, stoneLight, colorVar * 0.5);
                    stoneColor = mix(stoneColor, stoneDark, (1.0 - stone) * 0.3);
                    
                    float3 finalColor = mix(grout, stoneColor, stone);
                    
                    // 노멀 변조 (입체감)
                    float3 normal = _surface.normal;
                    normal.x += (f.x - center.x) * stone * 0.8;
                    normal.z += (f.y - center.y) * stone * 0.8;
                    _surface.normal = normalize(normal);
                    
                    _surface.diffuse.rgb = finalColor;
                    _surface.roughness = 0.75 + (1.0 - stone) * 0.2;
                """
            ]
            
        case .brickPath:
            // 🆕 벽돌길 - 붉은 벽돌 패턴
            material.diffuse.contents = NSColor(red: 0.6, green: 0.32, blue: 0.22, alpha: 1.0)
            material.roughness.contents = 0.85
            material.metalness.contents = 0.0
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    
                    // 벽돌 패턴 (어긋난 배치)
                    float row = floor(uv.y * 4.0);
                    float offset = fract(row * 0.5) * 0.5;
                    float2 brickUV = float2(uv.x * 2.0 + offset, uv.y * 4.0);
                    float2 brickCell = floor(brickUV);
                    float2 f = fract(brickUV);
                    
                    // 벽돌 가장자리 (줄눈)
                    float groutWidth = 0.08;
                    float brick = step(groutWidth, f.x) * step(f.x, 1.0 - groutWidth) *
                                  step(groutWidth, f.y) * step(f.y, 1.0 - groutWidth);
                    
                    // 색상 노이즈
                    float noise = fract(sin(dot(brickCell, float2(12.9898, 78.233))) * 43758.5453);
                    
                    float3 brickRed = float3(0.65, 0.3, 0.2);
                    float3 brickOrange = float3(0.7, 0.38, 0.22);
                    float3 brickDark = float3(0.5, 0.25, 0.18);
                    float3 grout = float3(0.6, 0.58, 0.55);
                    
                    float3 brickColor = mix(brickRed, brickOrange, noise * 0.6);
                    brickColor = mix(brickColor, brickDark, fract(noise * 3.7) * 0.3);
                    
                    float3 finalColor = mix(grout, brickColor, brick);
                    
                    // 노멀 (벽돌 볼록)
                    float3 normal = _surface.normal;
                    normal.y += brick * 0.15;
                    _surface.normal = normalize(normal);
                    
                    _surface.diffuse.rgb = finalColor;
                    _surface.roughness = 0.8 + (1.0 - brick) * 0.15;
                """
            ]
            
        case .woodPath:
            // 🆕 나무길 - 판자 패턴
            material.diffuse.contents = NSColor(red: 0.5, green: 0.38, blue: 0.25, alpha: 1.0)
            material.roughness.contents = 0.75
            material.metalness.contents = 0.0
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    
                    // 판자 패턴
                    float plankWidth = 3.0;
                    float plankY = floor(uv.y * plankWidth);
                    float f = fract(uv.y * plankWidth);
                    
                    // 판자 사이 틈
                    float gap = smoothstep(0.0, 0.03, f) * smoothstep(0.03, 0.0, 1.0 - f);
                    float plank = 1.0 - gap;
                    
                    // 나뭇결 패턴
                    float grain = sin(uv.x * 50.0 + plankY * 10.0 + sin(uv.x * 20.0) * 3.0) * 0.5 + 0.5;
                    grain *= sin(uv.x * 80.0 + plankY * 5.0) * 0.3 + 0.7;
                    
                    // 색상
                    float noise = fract(sin(plankY * 12.9898) * 43758.5453);
                    float3 woodLight = float3(0.6, 0.45, 0.3);
                    float3 woodMid = float3(0.5, 0.38, 0.25);
                    float3 woodDark = float3(0.4, 0.3, 0.2);
                    float3 gapColor = float3(0.15, 0.12, 0.1);
                    
                    float3 woodColor = mix(woodMid, woodLight, noise * 0.4);
                    woodColor = mix(woodColor, woodDark, grain * 0.25);
                    
                    float3 finalColor = mix(gapColor, woodColor, plank);
                    
                    // 나뭇결 노멀
                    float3 normal = _surface.normal;
                    normal.x += grain * 0.1;
                    _surface.normal = normalize(normal);
                    
                    _surface.diffuse.rgb = finalColor;
                    _surface.roughness = 0.7 + grain * 0.15;
                """
            ]
            
        // 🆕 PBR 텍스처 타일들 (실제로는 createPBRMaterial에서 처리됨)
        case .metalTile, .leatherTile, .stonePBR, .woodPBR:
            // PBR 텍스처 타일은 상단에서 이미 처리되었으므로 여기 도달하지 않음
            // 폴백: 기본 색상 사용
            material.diffuse.contents = groundType.color
            material.roughness.contents = 0.5
            material.metalness.contents = groundType == .metalTile ? 0.9 : 0.0
        }
        
        return material
    }
    
    // MARK: - Gems
    private func setupGems() {
        for (index, gem) in world.gems.enumerated() {
            let gemNode = createGemNode()
            let pos = worldPosition(x: gem.x, z: gem.z, y: tileHeight + 0.2)
            gemNode.position = pos
            gemNode.name = "gem_\(index)"
            scene.rootNode.addChildNode(gemNode)
            gemNodes["gem_\(index)"] = gemNode
            
            // Floating animation
            let hover = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.1, z: 0, duration: 1.0),
                SCNAction.moveBy(x: 0, y: -0.1, z: 0, duration: 1.0),
            ])
            gemNode.runAction(SCNAction.repeatForever(hover))
            
            // Rotation
            let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 4.0)
            gemNode.runAction(SCNAction.repeatForever(spin))
        }
    }
    
    private func createGemNode() -> SCNNode {
        let container = SCNNode()
        
        // 코어 조각 - 청록빛 크리스탈 (세계관에 맞게)
        let topPyramid = SCNPyramid(width: 0.18, height: 0.14, length: 0.18)
        let gemMaterial = SCNMaterial()
        gemMaterial.diffuse.contents = NSColor(red: 0.2, green: 0.85, blue: 0.8, alpha: 1.0)
        gemMaterial.specular.contents = NSColor.white
        gemMaterial.shininess = 1.0
        gemMaterial.transparency = 0.75
        gemMaterial.emission.contents = NSColor(red: 0.15, green: 0.5, blue: 0.48, alpha: 1.0)
        gemMaterial.lightingModel = .physicallyBased
        gemMaterial.metalness.contents = 0.25
        gemMaterial.roughness.contents = 0.02
        gemMaterial.fresnelExponent = 4.0
        gemMaterial.isDoubleSided = true
        
        // 코어 조각 셰이더 - 내부 에너지 흐름
        gemMaterial.shaderModifiers = [
            .surface: """
                float time = scn_frame.time;
                float3 viewDir = normalize(_surface.view);
                float3 pos = _surface.position;
                
                // 강화된 프레넬
                float fresnel = pow(1.0 - saturate(dot(_surface.normal, viewDir)), 5.0);
                
                // 내부 에너지 흐름 패턴
                float energy1 = sin(time * 4.0 + pos.y * 15.0 + pos.x * 10.0) * 0.5 + 0.5;
                float energy2 = sin(time * 3.0 - pos.y * 12.0 + pos.z * 8.0) * 0.5 + 0.5;
                float energy3 = sin(time * 5.0 + pos.x * 20.0) * 0.5 + 0.5;
                float energyFlow = energy1 * 0.4 + energy2 * 0.4 + energy3 * 0.2;
                
                // 심장 박동 효과
                float heartbeat = sin(time * 2.5) * 0.15 + 0.85;
                
                // 코어 색상 (청록 + 골드 하이라이트)
                float3 coreBase = float3(0.15, 0.75, 0.72);
                float3 coreGlow = float3(0.3, 0.95, 0.9);
                float3 goldHighlight = float3(1.0, 0.85, 0.4);
                
                // 색상 혼합
                float3 coreColor = mix(coreBase, coreGlow, energyFlow * heartbeat);
                coreColor = mix(coreColor, goldHighlight, fresnel * 0.35);
                
                // 프리즘 효과
                float3 prism = float3(
                    sin(fresnel * 6.28 + time * 2.0) * 0.2 + 0.8,
                    sin(fresnel * 6.28 + time * 2.0 + 2.09) * 0.2 + 0.8,
                    sin(fresnel * 6.28 + time * 2.0 + 4.18) * 0.2 + 0.8
                );
                
                _surface.diffuse.rgb = coreColor * 0.6;
                _surface.emission.rgb = coreColor * (0.5 + energyFlow * 0.5) * heartbeat + prism * fresnel * 0.25;
                _surface.metalness = 0.2 + fresnel * 0.4;
                _surface.roughness = 0.02;
            """
        ]
        
        topPyramid.materials = [gemMaterial]
        
        let topNode = SCNNode(geometry: topPyramid)
        topNode.position = SCNVector3(0, 0.05, 0)
        container.addChildNode(topNode)
        
        let bottomPyramid = SCNPyramid(width: 0.2, height: 0.1, length: 0.2)
        bottomPyramid.materials = [gemMaterial]
        let bottomNode = SCNNode(geometry: bottomPyramid)
        bottomNode.eulerAngles.z = .pi
        bottomNode.position = SCNVector3(0, 0.05, 0)
        container.addChildNode(bottomNode)
        
        // Glow light
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.light?.color = NSColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
        lightNode.light?.intensity = 100
        lightNode.light?.attenuationStartDistance = 0
        lightNode.light?.attenuationEndDistance = 1.5
        lightNode.position = SCNVector3(0, 0.1, 0)
        container.addChildNode(lightNode)
        
        container.castsShadow = true
        return container
    }
    
    // MARK: - Switches
    private func setupSwitches() {
        for (index, sw) in world.switches.enumerated() {
            let switchNode = createSwitchNode(isOpen: sw.isOpen)
            let pos = worldPosition(x: sw.x, z: sw.z, y: tileHeight + 0.01)
            switchNode.position = pos
            switchNode.name = "switch_\(index)"
            scene.rootNode.addChildNode(switchNode)
            switchNodes["switch_\(index)"] = switchNode
        }
    }
    
    private func createSwitchNode(isOpen: Bool) -> SCNNode {
        let container = SCNNode()
        
        // Switch base (circular plate)
        let base = SCNCylinder(radius: 0.25, height: 0.05)
        let baseMaterial = SCNMaterial()
        baseMaterial.diffuse.contents = NSColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
        baseMaterial.metalness.contents = 0.7
        base.materials = [baseMaterial]
        
        let baseNode = SCNNode(geometry: base)
        baseNode.position = SCNVector3(0, 0.025, 0)
        container.addChildNode(baseNode)
        
        // Switch lever
        let lever = SCNCylinder(radius: 0.03, height: 0.15)
        let leverMaterial = SCNMaterial()
        leverMaterial.diffuse.contents = isOpen ?
            NSColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0) :
            NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
        leverMaterial.metalness.contents = 0.5
        lever.materials = [leverMaterial]
        
        let leverNode = SCNNode(geometry: lever)
        leverNode.name = "lever"
        leverNode.position = SCNVector3(0, 0.1, 0)
        container.addChildNode(leverNode)
        
        // Switch knob
        let knob = SCNSphere(radius: 0.05)
        let knobMaterial = SCNMaterial()
        knobMaterial.diffuse.contents = isOpen ?
            NSColor(red: 0.2, green: 0.9, blue: 0.3, alpha: 1.0) :
            NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
        knobMaterial.emission.contents = isOpen ?
            NSColor(red: 0.1, green: 0.4, blue: 0.1, alpha: 1.0) : NSColor.clear
        knob.materials = [knobMaterial]
        
        let knobNode = SCNNode(geometry: knob)
        knobNode.name = "knob"
        knobNode.position = SCNVector3(0, 0.18, 0)
        container.addChildNode(knobNode)
        
        return container
    }
    
    // MARK: - Character (Byte)
    private func setupCharacter() {
        characterNode = createCharacterNode()
        let pos = worldPosition(x: world.characterX, z: world.characterZ, y: tileHeight + 0.22)
        characterNode.position = pos
        characterNode.eulerAngles.y = world.characterDirection.angle
        scene.rootNode.addChildNode(characterNode)
        
        // 말풍선 초기화
        setupSpeechBubble()
        
        // Idle bounce animation
        let bounce = SCNAction.sequence([
            SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
            SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
        ])
        bounce.timingMode = .easeInEaseOut
        characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
    }
    
    // MARK: - 바이트 (Byte) - 기억의 수호자
    private func createCharacterNode() -> SCNNode {
        let container = SCNNode()
        
        // 바디 - 고대 유물 느낌의 부드러운 큐브
        let body = SCNBox(width: 0.28, height: 0.32, length: 0.24, chamferRadius: 0.1)
        let bodyMaterial = SCNMaterial()
        bodyMaterial.diffuse.contents = NSColor(red: 0.88, green: 0.85, blue: 0.78, alpha: 1.0)
        bodyMaterial.roughness.contents = 0.55
        bodyMaterial.lightingModel = .physicallyBased
        bodyMaterial.metalness.contents = 0.12
        
        // 바디에 고대 룬 패턴 셰이더 (강화 v2)
        bodyMaterial.shaderModifiers = [
            .surface: """
                float time = scn_frame.time;
                float2 uv = _surface.diffuseTexcoord;
                float3 pos = _surface.position;
                
                // 기본 표면 질감 - 세라믹/도자기 느낌
                float noise = fract(sin(dot(uv * 50.0, float2(12.9898, 78.233))) * 43758.5453);
                float3 baseColor = float3(0.88, 0.85, 0.78);
                float3 warmTint = float3(0.92, 0.88, 0.82);
                baseColor = mix(baseColor, warmTint, noise * 0.15);
                
                // === 강화된 룬 패턴 ===
                // 메인 그리드 (두껍고 선명)
                float runeH1 = smoothstep(0.42, 0.5, fract(uv.y * 3.0)) * smoothstep(0.58, 0.5, fract(uv.y * 3.0));
                float runeV1 = smoothstep(0.42, 0.5, fract(uv.x * 3.0)) * smoothstep(0.58, 0.5, fract(uv.x * 3.0));
                
                // 세컨더리 그리드 (가는 선)
                float runeH2 = smoothstep(0.46, 0.5, fract(uv.y * 6.0 + 0.25)) * smoothstep(0.54, 0.5, fract(uv.y * 6.0 + 0.25));
                float runeV2 = smoothstep(0.46, 0.5, fract(uv.x * 6.0 + 0.25)) * smoothstep(0.54, 0.5, fract(uv.x * 6.0 + 0.25));
                
                // 노드 포인트 (회로 교차점 - 더 크고 밝게)
                float nodeX = smoothstep(0.3, 0.5, fract(uv.x * 3.0)) * smoothstep(0.7, 0.5, fract(uv.x * 3.0));
                float nodeY = smoothstep(0.3, 0.5, fract(uv.y * 3.0)) * smoothstep(0.7, 0.5, fract(uv.y * 3.0));
                float nodes = nodeX * nodeY;
                
                // 대각선 룬 문양 (고대 문자 느낌)
                float diag1 = smoothstep(0.47, 0.5, fract((uv.x + uv.y) * 4.0)) * smoothstep(0.53, 0.5, fract((uv.x + uv.y) * 4.0));
                float diag2 = smoothstep(0.47, 0.5, fract((uv.x - uv.y) * 4.0 + 0.5)) * smoothstep(0.53, 0.5, fract((uv.x - uv.y) * 4.0 + 0.5));
                
                float runePattern = max(runeH1, runeV1) * 1.0 + max(runeH2, runeV2) * 0.4 + nodes * 0.8 + max(diag1, diag2) * 0.3;
                runePattern = saturate(runePattern);
                
                // 에너지 흐름 애니메이션 (더 역동적)
                float flow1 = sin(time * 4.0 + uv.x * 6.28 * 2.0) * 0.5 + 0.5;
                float flow2 = sin(time * 3.0 - uv.y * 6.28 * 2.0 + 1.57) * 0.5 + 0.5;
                float flow3 = sin(time * 2.0 + (uv.x + uv.y) * 6.28) * 0.5 + 0.5;
                float energyFlow = flow1 * 0.35 + flow2 * 0.35 + flow3 * 0.3;
                
                // 심장 박동 효과 (강화)
                float heartbeat = pow(sin(time * 2.5) * 0.5 + 0.5, 1.5) * 0.5 + 0.5;
                
                // 룬 색상 - 청록빛에서 골드로 그라데이션
                float3 runeColor1 = float3(0.25, 0.9, 0.85);   // 청록 (더 밝게)
                float3 runeColor2 = float3(1.0, 0.85, 0.45);   // 골드 (더 밝게)
                float3 runeColor = mix(runeColor1, runeColor2, energyFlow * 0.35);
                
                // 최종 발광 (강도 증가)
                float glowIntensity = runePattern * (0.6 + energyFlow * 0.5) * heartbeat;
                
                // 룬 발광 영역 하이라이트
                float3 runeGlow = runeColor * glowIntensity * 1.5;
                
                // 룬이 새겨진 부분은 약간 어둡게 (각인 느낌)
                float3 finalBase = mix(baseColor, baseColor * 0.85, runePattern * 0.3);
                
                _surface.diffuse.rgb = finalBase;
                _surface.emission.rgb = runeGlow;
                _surface.roughness = 0.45 - glowIntensity * 0.2;
                _surface.metalness = 0.12 + glowIntensity * 0.15;
            """
        ]
        body.materials = [bodyMaterial]
        
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0, 0)
        bodyNode.castsShadow = true
        container.addChildNode(bodyNode)
        
        // 눈 - 빛나는 청록색 눈 (강화)
        let eyeGeometry = SCNSphere(radius: 0.048)
        let eyeMaterial = SCNMaterial()
        eyeMaterial.diffuse.contents = NSColor(red: 0.08, green: 0.12, blue: 0.15, alpha: 1.0)
        eyeMaterial.emission.contents = NSColor(red: 0.2, green: 0.75, blue: 0.7, alpha: 1.0)
        eyeMaterial.shininess = 1.0
        eyeMaterial.lightingModel = .physicallyBased
        eyeMaterial.metalness.contents = 0.3
        eyeMaterial.roughness.contents = 0.1
        eyeMaterial.shaderModifiers = [
            .surface: """
                float time = scn_frame.time;
                float3 viewDir = normalize(_surface.view);
                
                // 프레넬로 가장자리 글로우
                float fresnel = pow(1.0 - saturate(dot(_surface.normal, viewDir)), 3.0);
                
                // 부드러운 맥동
                float pulse = sin(time * 2.5) * 0.2 + 0.8;
                float quickPulse = sin(time * 8.0) * 0.1 + 0.9;
                
                // 눈 색상
                float3 eyeCore = float3(0.1, 0.6, 0.55);
                float3 eyeGlow = float3(0.25, 0.95, 0.9);
                float3 eyeRim = float3(0.4, 1.0, 0.95);
                
                float3 eyeColor = mix(eyeCore, eyeGlow, pulse);
                eyeColor = mix(eyeColor, eyeRim, fresnel * 0.6);
                
                _surface.diffuse.rgb = eyeCore * 0.3;
                _surface.emission.rgb = eyeColor * pulse * quickPulse;
                _surface.metalness = 0.2 + fresnel * 0.3;
            """
        ]
        eyeGeometry.materials = [eyeMaterial]
        
        // 왼쪽 눈 (앞면은 -Z 방향)
        let leftEye = SCNNode(geometry: eyeGeometry)
        leftEye.position = SCNVector3(-0.065, 0.05, -0.115)
        container.addChildNode(leftEye)
        
        // 오른쪽 눈
        let rightEye = SCNNode(geometry: eyeGeometry)
        rightEye.position = SCNVector3(0.065, 0.05, -0.115)
        container.addChildNode(rightEye)
        
        // 눈 빛 (광원)
        let eyeLightNode = SCNNode()
        eyeLightNode.light = SCNLight()
        eyeLightNode.light?.type = .omni
        eyeLightNode.light?.color = NSColor(red: 0.2, green: 0.8, blue: 0.75, alpha: 1.0)
        eyeLightNode.light?.intensity = 30
        eyeLightNode.light?.attenuationEndDistance = 0.5
        eyeLightNode.position = SCNVector3(0, 0.05, -0.15)
        container.addChildNode(eyeLightNode)
        
        // 코어 크리스탈 (안테나 대신) - 머리 위의 빛나는 크리스탈 (강화)
        let crystal = SCNPyramid(width: 0.09, height: 0.14, length: 0.09)
        let crystalMaterial = SCNMaterial()
        crystalMaterial.diffuse.contents = NSColor(red: 0.25, green: 0.9, blue: 0.85, alpha: 1.0)
        crystalMaterial.emission.contents = NSColor(red: 0.2, green: 0.7, blue: 0.65, alpha: 1.0)
        crystalMaterial.transparency = 0.85
        crystalMaterial.shininess = 1.0
        crystalMaterial.fresnelExponent = 4.0
        crystalMaterial.lightingModel = .physicallyBased
        crystalMaterial.metalness.contents = 0.2
        crystalMaterial.roughness.contents = 0.05
        crystalMaterial.isDoubleSided = true
        crystalMaterial.shaderModifiers = [
            .surface: """
                float time = scn_frame.time;
                float3 viewDir = normalize(_surface.view);
                float3 pos = _surface.position;
                
                // 프레넬 - 가장자리 글로우
                float fresnel = pow(1.0 - saturate(dot(_surface.normal, viewDir)), 4.0);
                
                // 내부 에너지 흐름
                float energy = sin(time * 5.0 + pos.y * 20.0) * 0.5 + 0.5;
                float spiral = sin(time * 3.0 + atan2(pos.x, pos.z) * 3.0) * 0.5 + 0.5;
                
                // 심장 박동 (바이트의 "생명")
                float heartbeat = pow(sin(time * 2.0) * 0.5 + 0.5, 1.5) * 0.5 + 0.5;
                
                // 크리스탈 색상
                float3 crystalCore = float3(0.2, 0.85, 0.8);
                float3 crystalBright = float3(0.4, 1.0, 0.95);
                float3 crystalGold = float3(1.0, 0.9, 0.5);
                
                float3 crystalColor = mix(crystalCore, crystalBright, energy * heartbeat);
                crystalColor = mix(crystalColor, crystalGold, fresnel * 0.3);
                
                // 프리즘 효과
                float3 prism = float3(
                    sin(fresnel * 6.28 + time) * 0.15 + 0.85,
                    sin(fresnel * 6.28 + time + 2.09) * 0.15 + 0.85,
                    sin(fresnel * 6.28 + time + 4.18) * 0.15 + 0.85
                );
                
                float glowIntensity = (0.6 + energy * 0.3 + spiral * 0.1) * heartbeat;
                
                _surface.diffuse.rgb = crystalCore * 0.4;
                _surface.emission.rgb = crystalColor * glowIntensity + prism * fresnel * 0.2;
                _surface.metalness = 0.15 + fresnel * 0.25;
                _surface.roughness = 0.03;
            """
        ]
        crystal.materials = [crystalMaterial]
        
        let crystalNode = SCNNode(geometry: crystal)
        crystalNode.position = SCNVector3(0, 0.25, 0)
        container.addChildNode(crystalNode)
        
        // 크리스탈 빛
        let crystalLightNode = SCNNode()
        crystalLightNode.light = SCNLight()
        crystalLightNode.light?.type = .omni
        crystalLightNode.light?.color = NSColor(red: 0.2, green: 0.85, blue: 0.8, alpha: 1.0)
        crystalLightNode.light?.intensity = 80
        crystalLightNode.light?.attenuationEndDistance = 1.2
        crystalLightNode.position = SCNVector3(0, 0.28, 0)
        container.addChildNode(crystalLightNode)
        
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
    
    // MARK: - Floating Islands (decoration)
    private func setupFloatingIslands() {
        let positions: [(Float, Float, Float)] = [
            (-2.0, 1.5, -2.0),
            (Float(world.width) + 2.0, 2.0, -1.0),
            (Float(world.width) + 1.5, 0.8, Float(world.depth) + 1.0),
        ]
        
        for pos in positions {
            let island = createFloatingIsland()
            island.position = SCNVector3(pos.0, pos.1, pos.2)
            island.scale = SCNVector3(0.4, 0.4, 0.4)
            scene.rootNode.addChildNode(island)
            
            // Float animation
            let floatAnim = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.15, z: 0, duration: Double.random(in: 2.0...3.5)),
                SCNAction.moveBy(x: 0, y: -0.15, z: 0, duration: Double.random(in: 2.0...3.5)),
            ])
            floatAnim.timingMode = .easeInEaseOut
            island.runAction(SCNAction.repeatForever(floatAnim))
        }
    }
    
    private func createFloatingIsland() -> SCNNode {
        let container = SCNNode()
        
        // Top grass
        let top = SCNCylinder(radius: 0.6, height: 0.15)
        let grassMaterial = SCNMaterial()
        grassMaterial.diffuse.contents = NSColor(red: 0.4, green: 0.7, blue: 0.3, alpha: 1.0)
        top.materials = [grassMaterial]
        
        let topNode = SCNNode(geometry: top)
        topNode.position = SCNVector3(0, 0.3, 0)
        container.addChildNode(topNode)
        
        // Rock body
        let rockBody = SCNCylinder(radius: 0.5, height: 0.5)
        let rockMaterial = SCNMaterial()
        rockMaterial.diffuse.contents = NSColor(red: 0.55, green: 0.45, blue: 0.35, alpha: 1.0)
        rockBody.materials = [rockMaterial]
        
        let rockNode = SCNNode(geometry: rockBody)
        rockNode.position = SCNVector3(0, 0, 0)
        container.addChildNode(rockNode)
        
        // Bottom point
        let cone = SCNCone(topRadius: 0.45, bottomRadius: 0.1, height: 0.4)
        let coneMaterial = SCNMaterial()
        coneMaterial.diffuse.contents = NSColor(red: 0.5, green: 0.4, blue: 0.3, alpha: 1.0)
        cone.materials = [coneMaterial]
        
        let coneNode = SCNNode(geometry: cone)
        coneNode.position = SCNVector3(0, -0.45, 0)
        container.addChildNode(coneNode)
        
        // Small tree
        let trunkGeom = SCNCylinder(radius: 0.05, height: 0.3)
        let trunkMat = SCNMaterial()
        trunkMat.diffuse.contents = NSColor(red: 0.45, green: 0.3, blue: 0.2, alpha: 1.0)
        trunkGeom.materials = [trunkMat]
        
        let trunkNode = SCNNode(geometry: trunkGeom)
        trunkNode.position = SCNVector3(0.15, 0.55, 0)
        container.addChildNode(trunkNode)
        
        let foliage = SCNSphere(radius: 0.2)
        let foliageMat = SCNMaterial()
        foliageMat.diffuse.contents = NSColor(red: 0.25, green: 0.6, blue: 0.2, alpha: 1.0)
        foliage.materials = [foliageMat]
        
        let foliageNode = SCNNode(geometry: foliage)
        foliageNode.position = SCNVector3(0.15, 0.8, 0)
        container.addChildNode(foliageNode)
        
        container.castsShadow = true
        return container
    }
    
    // MARK: - Helper
    func worldPosition(x: Int, z: Int, y: Float) -> SCNVector3 {
        SCNVector3(
            Float(x) * tileSize + tileSize / 2,
            y,
            Float(z) * tileSize + tileSize / 2
        )
    }
    
    // MARK: - Animations
    func resetCharacterPosition() {
        let pos = worldPosition(x: world.startX, z: world.startZ, y: tileHeight + 0.22)
        characterNode.removeAllActions()
        
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.3
        characterNode.position = pos
        characterNode.eulerAngles.y = world.startDirection.angle
        SCNTransaction.commit()
        
        // Restart idle
        let bounce = SCNAction.sequence([
            SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
            SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
        ])
        bounce.timingMode = .easeInEaseOut
        characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
        
        // Reset gems visibility
        for (key, node) in gemNodes {
            node.isHidden = false
            node.opacity = 1.0
        }
        
        // Reset switches
        for (key, node) in switchNodes {
            if let knob = node.childNode(withName: "knob", recursively: true) {
                if let mat = knob.geometry?.firstMaterial {
                    mat.diffuse.contents = NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
                    mat.emission.contents = NSColor.clear
                }
            }
            if let lever = node.childNode(withName: "lever", recursively: true) {
                if let mat = lever.geometry?.firstMaterial {
                    mat.diffuse.contents = NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
                }
            }
        }
    }
    
    @MainActor
    func animateMove(toX x: Int, toZ z: Int) async {
        let targetPos = worldPosition(x: x, z: z, y: tileHeight + 0.22)
        
        characterNode.removeAction(forKey: "idle")
        
        await withCheckedContinuation { continuation in
            let moveAction = SCNAction.move(to: targetPos, duration: 0.4)
            moveAction.timingMode = .easeInEaseOut
            
            // Add hop
            let hopUp = SCNAction.moveBy(x: 0, y: 0.08, z: 0, duration: 0.15)
            let hopDown = SCNAction.moveBy(x: 0, y: -0.08, z: 0, duration: 0.15)
            hopUp.timingMode = .easeOut
            hopDown.timingMode = .easeIn
            
            let hop = SCNAction.sequence([hopUp, hopDown])
            
            let group = SCNAction.group([moveAction, hop])
            
            characterNode.runAction(group) {
                // Restart idle
                let bounce = SCNAction.sequence([
                    SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
                    SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
                ])
                bounce.timingMode = .easeInEaseOut
                self.characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
                continuation.resume()
            }
        }
    }
    
    @MainActor
    func animateTurn(to direction: Direction) async {
        await withCheckedContinuation { continuation in
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.3
            SCNTransaction.completionBlock = {
                continuation.resume()
            }
            characterNode.eulerAngles.y = direction.angle
            SCNTransaction.commit()
        }
    }
    
    @MainActor
    func animateCollectGem(at x: Int, z: Int) async {
        // Find gem node at this position
        for (index, gem) in world.gems.enumerated() {
            if gem.x == x && gem.z == z {
                print("🎨 Animating gem collection at index \(index)")
                if let node = gemNodes["gem_\(index)"] {
                    await withCheckedContinuation { continuation in
                        node.removeAllActions()

                        let scaleUp = SCNAction.scale(to: 1.5, duration: 0.2)
                        let fadeOut = SCNAction.fadeOut(duration: 0.3)
                        let moveUp = SCNAction.moveBy(x: 0, y: 0.5, z: 0, duration: 0.4)

                        let group = SCNAction.group([
                            SCNAction.sequence([scaleUp, fadeOut]),
                            moveUp
                        ])

                        node.runAction(group) {
                            node.isHidden = true
                            continuation.resume()
                        }
                    }
                    print("✅ Gem animation completed")
                } else {
                    print("⚠️ Warning: Gem node not found for index \(index)")
                }
                break
            }
        }
    }
    
    @MainActor
    func animateToggleSwitch(at x: Int, z: Int, isOpen: Bool) async {
        for (index, sw) in world.switches.enumerated() {
            if sw.x == x && sw.z == z {
                if let node = switchNodes["switch_\(index)"] {
                    await withCheckedContinuation { continuation in
                        SCNTransaction.begin()
                        SCNTransaction.animationDuration = 0.3
                        SCNTransaction.completionBlock = {
                            continuation.resume()
                        }
                        
                        if let knob = node.childNode(withName: "knob", recursively: true) {
                            if let mat = knob.geometry?.firstMaterial {
                                mat.diffuse.contents = isOpen ?
                                    NSColor(red: 0.2, green: 0.9, blue: 0.3, alpha: 1.0) :
                                    NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
                                mat.emission.contents = isOpen ?
                                    NSColor(red: 0.1, green: 0.4, blue: 0.1, alpha: 1.0) :
                                    NSColor.clear
                            }
                        }
                        
                        if let lever = node.childNode(withName: "lever", recursively: true) {
                            if let mat = lever.geometry?.firstMaterial {
                                mat.diffuse.contents = isOpen ?
                                    NSColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0) :
                                    NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
                            }
                        }
                        
                        SCNTransaction.commit()
                    }
                }
                break
            }
        }
    }
    
    @MainActor
    func animateBump(direction: Direction) async {
        let (dx, dz) = direction.vector
        let bumpDist: Float = 0.1
        
        await withCheckedContinuation { continuation in
            let bumpForward = SCNAction.moveBy(
                x: CGFloat(Float(dx) * bumpDist),
                y: 0,
                z: CGFloat(Float(dz) * bumpDist),
                duration: 0.1
            )
            let bumpBack = SCNAction.moveBy(
                x: CGFloat(Float(-dx) * bumpDist),
                y: 0,
                z: CGFloat(Float(-dz) * bumpDist),
                duration: 0.1
            )
            
            // Shake
            let shake1 = SCNAction.rotateBy(x: 0.1, y: 0, z: 0, duration: 0.05)
            let shake2 = SCNAction.rotateBy(x: -0.2, y: 0, z: 0, duration: 0.05)
            let shake3 = SCNAction.rotateBy(x: 0.1, y: 0, z: 0, duration: 0.05)
            
            let sequence = SCNAction.sequence([bumpForward, shake1, shake2, shake3, bumpBack])
            characterNode.runAction(sequence) {
                continuation.resume()
            }
        }
    }
    
    // MARK: - Speech Bubble (말풍선)
    private func setupSpeechBubble() {
        speechBubbleNode = createSpeechBubbleNode(text: "")
        speechBubbleNode?.isHidden = true
        speechBubbleNode?.position = SCNVector3(0, 0.55, 0)
        characterNode.addChildNode(speechBubbleNode!)
    }
    
    private func createSpeechBubbleNode(text: String) -> SCNNode {
        let container = SCNNode()
        container.name = "speechBubble"
        
        // 말풍선 배경 (둥근 사각형)
        let bubbleWidth: CGFloat = max(0.5, CGFloat(text.count) * 0.06 + 0.2)
        let bubbleHeight: CGFloat = 0.22
        
        let bubbleGeometry = SCNBox(width: bubbleWidth, height: bubbleHeight, length: 0.02, chamferRadius: 0.05)
        let bubbleMaterial = SCNMaterial()
        bubbleMaterial.diffuse.contents = NSColor.white
        bubbleMaterial.emission.contents = NSColor(white: 0.95, alpha: 1.0)
        bubbleMaterial.lightingModel = .constant
        bubbleGeometry.materials = [bubbleMaterial]
        
        let bubbleNode = SCNNode(geometry: bubbleGeometry)
        bubbleNode.name = "bubbleBackground"
        container.addChildNode(bubbleNode)
        
        // 말풍선 꼬리 (삼각형)
        let tailGeometry = SCNPyramid(width: 0.08, height: 0.06, length: 0.02)
        let tailMaterial = SCNMaterial()
        tailMaterial.diffuse.contents = NSColor.white
        tailMaterial.emission.contents = NSColor(white: 0.95, alpha: 1.0)
        tailMaterial.lightingModel = .constant
        tailGeometry.materials = [tailMaterial]
        
        let tailNode = SCNNode(geometry: tailGeometry)
        tailNode.eulerAngles.x = .pi  // 뒤집기
        tailNode.position = SCNVector3(0, -bubbleHeight / 2 - 0.03, 0)
        container.addChildNode(tailNode)
        
        // 텍스트
        let textGeometry = SCNText(string: text, extrusionDepth: 0.015)
        textGeometry.font = NSFont.systemFont(ofSize: 0.1, weight: .bold)
        textGeometry.flatness = 0.02  // 더 부드럽고 선명하게
        textGeometry.alignmentMode = CATextLayerAlignmentMode.center.rawValue

        let textMaterial = SCNMaterial()
        textMaterial.diffuse.contents = NSColor.black  // 검은색으로 더 진하게
        textMaterial.lightingModel = .constant
        textMaterial.isDoubleSided = true  // 양면 렌더링
        textGeometry.materials = [textMaterial]

        let textNode = SCNNode(geometry: textGeometry)
        textNode.name = "bubbleText"

        // 텍스트 중앙 정렬
        let (min, max) = textGeometry.boundingBox
        let dx = Float(min.x + max.x) * 0.5
        let dy = Float(min.y + max.y) * 0.5
        textNode.position = SCNVector3(-dx, -dy, 0.02)

        container.addChildNode(textNode)
        
        // 말풍선이 항상 카메라를 향하도록 (Billboard)
        let constraint = SCNBillboardConstraint()
        constraint.freeAxes = []  // 모든 축 회전 허용
        container.constraints = [constraint]
        
        return container
    }
    
    @MainActor
    func showSpeechBubble(text: String) {
        // 기존 말풍선 제거
        speechBubbleNode?.removeFromParentNode()
        
        // 새 말풍선 생성
        speechBubbleNode = createSpeechBubbleNode(text: text)
        speechBubbleNode?.position = SCNVector3(0, 0.55, 0)
        speechBubbleNode?.isHidden = false
        speechBubbleNode?.opacity = 0
        characterNode.addChildNode(speechBubbleNode!)
        
        // 팝업 애니메이션
        speechBubbleNode?.scale = SCNVector3(0.5, 0.5, 0.5)
        let fadeIn = SCNAction.fadeIn(duration: 0.2)
        let scaleUp = SCNAction.scale(to: 1.0, duration: 0.3)
        scaleUp.timingMode = .easeInEaseOut
        speechBubbleNode?.runAction(SCNAction.group([fadeIn, scaleUp]))
        
        print("💬 말풍선 표시: \(text)")
    }
    
    @MainActor
    func hideSpeechBubble() {
        guard let bubble = speechBubbleNode else { return }
        
        // 사라지는 애니메이션
        let fadeOut = SCNAction.fadeOut(duration: 0.2)
        let scaleDown = SCNAction.scale(to: 0.8, duration: 0.2)
        
        bubble.runAction(SCNAction.group([fadeOut, scaleDown])) { [weak self] in
            self?.speechBubbleNode?.isHidden = true
        }
    }
    
    // MARK: - Trees
    private func setupTrees() {
        let treePositions: [(Float, Float, Bool)] = [
            (-1.5, -1.5, true),
            (Float(world.width) + 1.5, -0.5, false),
            (-1.0, Float(world.depth) + 1.0, true),
            (Float(world.width) + 1.0, Float(world.depth) + 0.5, false),
            (-2.0, Float(world.depth) / 2, true),
        ]
        
        for (x, z, isOak) in treePositions {
            let tree = createTree(isOak: isOak)
            tree.position = SCNVector3(x, 0, z)
            let treeScale = CGFloat(0.8 + Float.random(in: 0...0.4))
            tree.scale = SCNVector3(treeScale, treeScale, treeScale)
            tree.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))
            scene.rootNode.addChildNode(tree)
            
            // 나무 흔들림 애니메이션
            addTreeSwayAnimation(to: tree)
        }
    }
    
    private func createTree(isOak: Bool) -> SCNNode {
        let container = SCNNode()
        
        // 줄기
        let trunkRadius: CGFloat = isOak ? 0.12 : 0.08
        let trunkHeight: CGFloat = isOak ? 0.8 : 1.0
        let trunk = SCNCylinder(radius: trunkRadius, height: trunkHeight)
        let trunkMaterial = SCNMaterial()
        trunkMaterial.diffuse.contents = NSColor(red: 0.4, green: 0.28, blue: 0.18, alpha: 1.0)
        trunkMaterial.roughness.contents = 0.9
        trunk.materials = [trunkMaterial]
        
        let trunkNode = SCNNode(geometry: trunk)
        trunkNode.position = SCNVector3(0, Float(trunkHeight) / 2, 0)
        container.addChildNode(trunkNode)
        
        if isOak {
            // 참나무 스타일 - 둥근 잎사귀
            let foliagePositions: [(Float, Float, Float, Float)] = [
                (0, 1.0, 0, 0.45),
                (0.2, 0.85, 0.15, 0.35),
                (-0.15, 0.9, -0.2, 0.32),
                (0.1, 1.15, -0.1, 0.28),
            ]
            
            for (x, y, z, radius) in foliagePositions {
                let foliage = SCNSphere(radius: CGFloat(radius))
                let foliageMat = SCNMaterial()
                foliageMat.diffuse.contents = NSColor(
                    red: 0.2 + CGFloat.random(in: 0...0.1),
                    green: 0.5 + CGFloat.random(in: 0...0.15),
                    blue: 0.15,
                    alpha: 1.0
                )
                foliageMat.roughness.contents = 0.8
                foliage.materials = [foliageMat]
                
                let foliageNode = SCNNode(geometry: foliage)
                foliageNode.position = SCNVector3(x, y, z)
                foliageNode.castsShadow = true
                container.addChildNode(foliageNode)
            }
        } else {
            // 소나무 스타일 - 원뿔형
            let coneHeights: [(Float, Float, Float)] = [
                (0.7, 0.4, 0.35),
                (1.0, 0.35, 0.28),
                (1.25, 0.3, 0.22),
                (1.45, 0.25, 0.15),
            ]
            
            for (y, h, r) in coneHeights {
                let cone = SCNCone(topRadius: 0, bottomRadius: CGFloat(r), height: CGFloat(h))
                let coneMat = SCNMaterial()
                coneMat.diffuse.contents = NSColor(
                    red: 0.12,
                    green: 0.35 + CGFloat.random(in: 0...0.1),
                    blue: 0.12,
                    alpha: 1.0
                )
                coneMat.roughness.contents = 0.85
                cone.materials = [coneMat]
                
                let coneNode = SCNNode(geometry: cone)
                coneNode.position = SCNVector3(0, y, 0)
                coneNode.castsShadow = true
                container.addChildNode(coneNode)
            }
        }
        
        container.castsShadow = true
        return container
    }
    
    private func addTreeSwayAnimation(to node: SCNNode) {
        let swayDuration = Double.random(in: 3.0...5.0)
        let swayAngle: CGFloat = CGFloat(Float.random(in: 0.02...0.05))
        
        let swayRight = SCNAction.rotateBy(x: 0, y: 0, z: swayAngle, duration: swayDuration / 2)
        swayRight.timingMode = .easeInEaseOut
        let swayLeft = SCNAction.rotateBy(x: 0, y: 0, z: -swayAngle * 2, duration: swayDuration)
        swayLeft.timingMode = .easeInEaseOut
        let swayBack = SCNAction.rotateBy(x: 0, y: 0, z: swayAngle, duration: swayDuration / 2)
        swayBack.timingMode = .easeInEaseOut
        
        let sequence = SCNAction.sequence([swayRight, swayLeft, swayBack])
        node.runAction(SCNAction.repeatForever(sequence))
    }
    
    // MARK: - Grass Blades
    private func setupGrassBlades() {
        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }
                
                // 각 타일 위에 풀
                let grassCount = Int.random(in: 2...4)
                for _ in 0..<grassCount {
                    let grassBlade = createGrassBlade()
                    
                    let offsetX = Float.random(in: -0.4...0.4)
                    let offsetZ = Float.random(in: -0.4...0.4)
                    
                    var pos = worldPosition(x: x, z: z, y: tileHeight + 0.01)
                    pos.x += CGFloat(offsetX)
                    pos.z += CGFloat(offsetZ)
                    grassBlade.position = pos
                    grassBlade.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))
                    
                    scene.rootNode.addChildNode(grassBlade)
                    
                    // 풀 흔들림 애니메이션
                    addGrassSwayAnimation(to: grassBlade)
                }
            }
        }
    }
    
    private func createGrassBlade() -> SCNNode {
        let container = SCNNode()
        
        let bladeCount = Int.random(in: 2...4)
        
        for i in 0..<bladeCount {
            let bladeHeight = CGFloat(Float.random(in: 0.1...0.2))
            let blade = SCNBox(width: 0.02, height: bladeHeight, length: 0.005, chamferRadius: 0)
            
            let bladeMat = SCNMaterial()
            bladeMat.diffuse.contents = NSColor(
                red: 0.25 + CGFloat.random(in: 0...0.1),
                green: 0.55 + CGFloat.random(in: 0...0.15),
                blue: 0.2,
                alpha: 1.0
            )
            bladeMat.isDoubleSided = true
            blade.materials = [bladeMat]
            
            let bladeNode = SCNNode(geometry: blade)
            let spread: CGFloat = 0.03
            bladeNode.position = SCNVector3(
                CGFloat(i - bladeCount/2) * spread,
                bladeHeight / 2,
                0
            )
            bladeNode.eulerAngles.z = CGFloat(Float.random(in: -0.3...0.3))
            bladeNode.eulerAngles.x = CGFloat(Float.random(in: -0.15...0.15))
            
            container.addChildNode(bladeNode)
        }
        
        return container
    }
    
    private func addGrassSwayAnimation(to node: SCNNode) {
        let swayDuration = Double.random(in: 1.5...2.5)
        let swayAngle: CGFloat = CGFloat(Float.random(in: 0.05...0.15))
        let delay = Double.random(in: 0...1.0)
        
        let wait = SCNAction.wait(duration: delay)
        let swayRight = SCNAction.rotateBy(x: 0, y: 0, z: swayAngle, duration: swayDuration / 2)
        swayRight.timingMode = .easeInEaseOut
        let swayLeft = SCNAction.rotateBy(x: 0, y: 0, z: -swayAngle * 2, duration: swayDuration)
        swayLeft.timingMode = .easeInEaseOut
        let swayBack = SCNAction.rotateBy(x: 0, y: 0, z: swayAngle, duration: swayDuration / 2)
        swayBack.timingMode = .easeInEaseOut
        
        let sequence = SCNAction.sequence([wait, swayRight, swayLeft, swayBack])
        node.runAction(SCNAction.repeatForever(sequence))
    }
    
    // MARK: - Rocks
    private func setupRocks() {
        let rockPositions: [(Float, Float)] = [
            (-1.0, 0.5),
            (Float(world.width) + 0.5, 2.0),
            (0.5, Float(world.depth) + 0.5),
        ]
        
        for (x, z) in rockPositions {
            let rock = createRock()
            rock.position = SCNVector3(x, -0.1, z)
            let rockScale = CGFloat(Float.random(in: 0.3...0.5))
            rock.scale = SCNVector3(rockScale, rockScale * 0.7, rockScale)
            rock.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))
            scene.rootNode.addChildNode(rock)
        }
        
        // 타일 주변에 작은 돌멩이들
        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }
                
                if Float.random(in: 0...1) < 0.25 {
                    let pebble = createPebble()
                    let offsetX = Float.random(in: -0.4...0.4)
                    let offsetZ = Float.random(in: -0.4...0.4)
                    
                    var pos = worldPosition(x: x, z: z, y: tileHeight + 0.02)
                    pos.x += CGFloat(offsetX)
                    pos.z += CGFloat(offsetZ)
                    pebble.position = pos
                    
                    scene.rootNode.addChildNode(pebble)
                }
            }
        }
    }
    
    private func createRock() -> SCNNode {
        let container = SCNNode()
        
        let rock = SCNSphere(radius: 0.5)
        rock.segmentCount = 12
        
        let rockMat = SCNMaterial()
        rockMat.diffuse.contents = NSColor(
            white: CGFloat(Float.random(in: 0.4...0.55)),
            alpha: 1.0
        )
        rockMat.roughness.contents = 0.95
        rock.materials = [rockMat]
        
        let rockNode = SCNNode(geometry: rock)
        rockNode.castsShadow = true
        container.addChildNode(rockNode)
        
        // 작은 바위 추가
        for _ in 0..<Int.random(in: 1...2) {
            let smallRock = SCNSphere(radius: CGFloat(Float.random(in: 0.1...0.2)))
            smallRock.materials = [rockMat]
            
            let smallNode = SCNNode(geometry: smallRock)
            smallNode.position = SCNVector3(
                Float.random(in: -0.3...0.3),
                Float.random(in: -0.1...0.1),
                Float.random(in: -0.3...0.3)
            )
            smallNode.castsShadow = true
            container.addChildNode(smallNode)
        }
        
        return container
    }
    
    private func createPebble() -> SCNNode {
        let pebble = SCNSphere(radius: CGFloat(Float.random(in: 0.02...0.04)))
        pebble.segmentCount = 8
        
        let mat = SCNMaterial()
        mat.diffuse.contents = NSColor(
            white: CGFloat(Float.random(in: 0.4...0.6)),
            alpha: 1.0
        )
        mat.roughness.contents = 0.9
        pebble.materials = [mat]
        
        let node = SCNNode(geometry: pebble)
        node.scale.y = CGFloat(Float.random(in: 0.5...0.8))
        return node
    }
    
    // MARK: - Flowers (🌸 꽃)
    private func setupFlowers() {
        // 꽃 색상들
        let flowerColors: [NSColor] = [
            NSColor(red: 1.0, green: 0.4, blue: 0.5, alpha: 1.0),   // 핑크
            NSColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1.0),  // 노랑
            NSColor(red: 0.7, green: 0.4, blue: 0.9, alpha: 1.0),   // 보라
            NSColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0),   // 주황
            NSColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0),   // 하늘
        ]
        
        // 섬 가장자리에 꽃밭
        let edgePositions: [(Float, Float)] = [
            (-0.8, -0.8), (-0.5, -1.2), (-1.2, -0.5),
            (Float(world.width) + 0.8, -0.6), (Float(world.width) + 0.5, -1.0),
            (-0.7, Float(world.depth) + 0.7), (-1.0, Float(world.depth) + 0.4),
            (Float(world.width) + 0.6, Float(world.depth) + 0.6),
        ]
        
        for (x, z) in edgePositions {
            // 꽃 클러스터
            for _ in 0..<Int.random(in: 3...6) {
                let flower = createFlower(color: flowerColors.randomElement()!)
                let offsetX = Float.random(in: -0.3...0.3)
                let offsetZ = Float.random(in: -0.3...0.3)
                flower.position = SCNVector3(x + offsetX, 0, z + offsetZ)
                flower.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))
                scene.rootNode.addChildNode(flower)
            }
        }
        
        // 타일 위에 간헐적으로 꽃
        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }
                
                if Float.random(in: 0...1) < 0.15 {
                    let flower = createFlower(color: flowerColors.randomElement()!)
                    let offsetX = Float.random(in: -0.35...0.35)
                    let offsetZ = Float.random(in: -0.35...0.35)
                    var pos = worldPosition(x: x, z: z, y: tileHeight + 0.01)
                    pos.x += CGFloat(offsetX)
                    pos.z += CGFloat(offsetZ)
                    flower.position = pos
                    scene.rootNode.addChildNode(flower)
                }
            }
        }
    }
    
    private func createFlower(color: NSColor) -> SCNNode {
        let container = SCNNode()
        
        // 줄기
        let stem = SCNCylinder(radius: 0.008, height: CGFloat(Float.random(in: 0.08...0.15)))
        let stemMat = SCNMaterial()
        stemMat.diffuse.contents = NSColor(red: 0.3, green: 0.55, blue: 0.2, alpha: 1.0)
        stem.materials = [stemMat]
        let stemNode = SCNNode(geometry: stem)
        stemNode.position.y = stem.height / 2
        container.addChildNode(stemNode)
        
        // 꽃잎들
        let petalCount = Int.random(in: 5...8)
        let petalSize: CGFloat = CGFloat(Float.random(in: 0.03...0.05))
        
        for i in 0..<petalCount {
            let petal = SCNSphere(radius: petalSize)
            petal.segmentCount = 8
            
            let petalMat = SCNMaterial()
            petalMat.diffuse.contents = color
            petalMat.emission.contents = color.withAlphaComponent(0.2)
            petal.materials = [petalMat]
            
            let petalNode = SCNNode(geometry: petal)
            let angle = CGFloat(i) * (CGFloat.pi * 2 / CGFloat(petalCount))
            let petalRadius: CGFloat = 0.025
            petalNode.position = SCNVector3(
                cos(angle) * petalRadius,
                stem.height + 0.02,
                sin(angle) * petalRadius
            )
            petalNode.scale = SCNVector3(1.0, 0.4, 0.6)
            container.addChildNode(petalNode)
        }
        
        // 꽃 중심
        let center = SCNSphere(radius: 0.015)
        let centerMat = SCNMaterial()
        centerMat.diffuse.contents = NSColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0)
        centerMat.emission.contents = NSColor(red: 0.5, green: 0.45, blue: 0.1, alpha: 1.0)
        center.materials = [centerMat]
        let centerNode = SCNNode(geometry: center)
        centerNode.position.y = stem.height + 0.02
        container.addChildNode(centerNode)
        
        // 살랑살랑 애니메이션
        let sway = SCNAction.sequence([
            SCNAction.rotateBy(x: 0, y: 0, z: 0.1, duration: Double.random(in: 1.0...2.0)),
            SCNAction.rotateBy(x: 0, y: 0, z: -0.2, duration: Double.random(in: 2.0...3.0)),
            SCNAction.rotateBy(x: 0, y: 0, z: 0.1, duration: Double.random(in: 1.0...2.0)),
        ])
        container.runAction(SCNAction.repeatForever(sway))
        
        return container
    }
    
    // MARK: - Mushrooms (🍄 버섯)
    private func setupMushrooms() {
        let mushroomPositions: [(Float, Float)] = [
            (-1.3, 0.3), (-0.8, Float(world.depth) + 0.3),
            (Float(world.width) + 0.8, 1.5), (Float(world.width) + 1.2, Float(world.depth) - 0.5),
            (-1.5, Float(world.depth) / 2 + 0.5),
        ]
        
        for (x, z) in mushroomPositions {
            // 버섯 클러스터
            let clusterSize = Int.random(in: 2...4)
            for _ in 0..<clusterSize {
                let mushroom = createMushroom()
                let offsetX = Float.random(in: -0.2...0.2)
                let offsetZ = Float.random(in: -0.2...0.2)
                mushroom.position = SCNVector3(x + offsetX, 0, z + offsetZ)
                mushroom.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))
                scene.rootNode.addChildNode(mushroom)
            }
        }
    }
    
    private func createMushroom() -> SCNNode {
        let container = SCNNode()
        
        let scale = CGFloat(Float.random(in: 0.06...0.12))
        
        // 줄기
        let stem = SCNCylinder(radius: scale * 0.4, height: scale * 1.5)
        let stemMat = SCNMaterial()
        stemMat.diffuse.contents = NSColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        stem.materials = [stemMat]
        let stemNode = SCNNode(geometry: stem)
        stemNode.position.y = stem.height / 2
        container.addChildNode(stemNode)
        
        // 갓 (둥근 반구)
        let cap = SCNSphere(radius: scale)
        cap.segmentCount = 16
        let capMat = SCNMaterial()
        
        // 랜덤 버섯 색상
        let capColors: [NSColor] = [
            NSColor(red: 0.9, green: 0.2, blue: 0.15, alpha: 1.0),  // 빨강
            NSColor(red: 0.85, green: 0.6, blue: 0.2, alpha: 1.0),  // 주황
            NSColor(red: 0.6, green: 0.3, blue: 0.5, alpha: 1.0),   // 보라
            NSColor(red: 0.3, green: 0.65, blue: 0.5, alpha: 1.0),  // 청록
        ]
        let selectedColor = capColors.randomElement()!
        capMat.diffuse.contents = selectedColor
        capMat.emission.contents = selectedColor.withAlphaComponent(0.15)
        cap.materials = [capMat]
        
        let capNode = SCNNode(geometry: cap)
        capNode.position.y = stem.height + scale * 0.3
        capNode.scale.y = 0.6
        container.addChildNode(capNode)
        
        // 점 무늬
        let dotCount = Int.random(in: 3...6)
        for _ in 0..<dotCount {
            let dot = SCNSphere(radius: scale * 0.12)
            let dotMat = SCNMaterial()
            dotMat.diffuse.contents = NSColor.white
            dot.materials = [dotMat]
            
            let dotNode = SCNNode(geometry: dot)
            let theta = CGFloat(Float.random(in: 0...Float.pi * 2))
            let phi = CGFloat(Float.random(in: 0.2...0.8))
            dotNode.position = SCNVector3(
                sin(phi) * cos(theta) * scale * 0.95,
                stem.height + scale * 0.3 + cos(phi) * scale * 0.5,
                sin(phi) * sin(theta) * scale * 0.95
            )
            container.addChildNode(dotNode)
        }
        
        container.castsShadow = true
        return container
    }
    
    // MARK: - Crystals (💎 수정)
    private func setupCrystals() {
        let crystalPositions: [(Float, Float, NSColor)] = [
            (-1.8, -1.0, NSColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 0.8)),       // 하늘색
            (Float(world.width) + 1.5, -1.5, NSColor(red: 0.9, green: 0.4, blue: 0.9, alpha: 0.8)), // 보라
            (-1.5, Float(world.depth) + 1.2, NSColor(red: 0.4, green: 1.0, blue: 0.5, alpha: 0.8)), // 초록
            (Float(world.width) + 1.8, Float(world.depth) / 2, NSColor(red: 1.0, green: 0.7, blue: 0.3, alpha: 0.8)), // 금색
        ]
        
        for (x, z, color) in crystalPositions {
            let cluster = createCrystalCluster(color: color)
            cluster.position = SCNVector3(x, 0, z)
            scene.rootNode.addChildNode(cluster)
        }
    }
    
    private func createCrystalCluster(color: NSColor) -> SCNNode {
        let container = SCNNode()
        
        let crystalCount = Int.random(in: 3...6)
        
        for _ in 0..<crystalCount {
            let height = CGFloat(Float.random(in: 0.15...0.4))
            let radius = CGFloat(Float.random(in: 0.04...0.08))
            
            // 육각 기둥 (수정)
            let crystal = SCNCone(topRadius: 0, bottomRadius: radius, height: height)
            crystal.radialSegmentCount = 6
            
            let mat = SCNMaterial()
            mat.diffuse.contents = color
            mat.emission.contents = color.withAlphaComponent(0.4)
            mat.transparency = 0.7
            mat.lightingModel = .physicallyBased
            mat.metalness.contents = 0.2
            mat.roughness.contents = 0.1
            mat.fresnelExponent = 2.0
            
            // 반짝이는 셰이더
            mat.shaderModifiers = [
                .surface: """
                    float time = scn_frame.time;
                    float sparkle = sin(time * 3.0 + _surface.position.y * 20.0) * 0.5 + 0.5;
                    _surface.emission.rgb += float3(0.3, 0.3, 0.3) * sparkle * 0.3;
                """
            ]
            
            crystal.materials = [mat]
            
            let crystalNode = SCNNode(geometry: crystal)
            crystalNode.position = SCNVector3(
                CGFloat(Float.random(in: -0.15...0.15)),
                height / 2,
                CGFloat(Float.random(in: -0.15...0.15))
            )
            crystalNode.eulerAngles = SCNVector3(
                CGFloat(Float.random(in: -0.3...0.3)),
                CGFloat(Float.random(in: 0...Float.pi * 2)),
                CGFloat(Float.random(in: -0.3...0.3))
            )
            crystalNode.castsShadow = true
            container.addChildNode(crystalNode)
        }
        
        // 바닥 바위
        let base = SCNSphere(radius: 0.12)
        base.segmentCount = 8
        let baseMat = SCNMaterial()
        baseMat.diffuse.contents = NSColor(white: 0.35, alpha: 1.0)
        baseMat.roughness.contents = 0.9
        base.materials = [baseMat]
        let baseNode = SCNNode(geometry: base)
        baseNode.scale.y = 0.4
        baseNode.position.y = 0.02
        container.addChildNode(baseNode)
        
        return container
    }
    
    // MARK: - Water Plants (🌿 수생식물)
    private func setupWaterPlants() {
        // 물가에 갈대
        let reedPositions: [(Float, Float)] = [
            (-0.3, -0.7), (-0.6, -0.4), (-0.8, 0.2),
            (Float(world.width) + 0.4, -0.5), (Float(world.width) + 0.7, 0.3),
            (-0.5, Float(world.depth) + 0.4), (0.2, Float(world.depth) + 0.6),
            (Float(world.width) + 0.5, Float(world.depth) + 0.3),
        ]
        
        for (x, z) in reedPositions {
            let reeds = createReeds()
            reeds.position = SCNVector3(x, -0.1, z)
            scene.rootNode.addChildNode(reeds)
        }
        
        // 연잎
        let lilyPositions: [(Float, Float)] = [
            (-1.5, 1.5), (-2.0, Float(world.depth) / 2),
            (Float(world.width) + 1.5, 0.5), (Float(world.width) + 2.0, Float(world.depth) - 1.0),
        ]
        
        for (x, z) in lilyPositions {
            let lily = createWaterLily()
            lily.position = SCNVector3(x, -0.02, z)
            scene.rootNode.addChildNode(lily)
        }
    }
    
    private func createReeds() -> SCNNode {
        let container = SCNNode()
        
        let reedCount = Int.random(in: 4...8)
        
        for _ in 0..<reedCount {
            let height = CGFloat(Float.random(in: 0.4...0.7))
            let reed = SCNCylinder(radius: 0.012, height: height)
            
            let mat = SCNMaterial()
            mat.diffuse.contents = NSColor(red: 0.45, green: 0.55, blue: 0.3, alpha: 1.0)
            reed.materials = [mat]
            
            let reedNode = SCNNode(geometry: reed)
            reedNode.position = SCNVector3(
                CGFloat(Float.random(in: -0.1...0.1)),
                height / 2,
                CGFloat(Float.random(in: -0.1...0.1))
            )
            reedNode.eulerAngles.z = CGFloat(Float.random(in: -0.15...0.15))
            container.addChildNode(reedNode)
            
            // 갈대 끝 (솜털)
            let fluff = SCNSphere(radius: 0.025)
            fluff.segmentCount = 8
            let fluffMat = SCNMaterial()
            fluffMat.diffuse.contents = NSColor(red: 0.75, green: 0.7, blue: 0.55, alpha: 0.9)
            fluff.materials = [fluffMat]
            
            let fluffNode = SCNNode(geometry: fluff)
            fluffNode.position = SCNVector3(reedNode.position.x, height, reedNode.position.z)
            fluffNode.scale = SCNVector3(0.6, 1.2, 0.6)
            container.addChildNode(fluffNode)
        }
        
        // 흔들림 애니메이션
        let sway = SCNAction.sequence([
            SCNAction.rotateBy(x: 0, y: 0, z: 0.08, duration: Double.random(in: 2.0...3.0)),
            SCNAction.rotateBy(x: 0, y: 0, z: -0.16, duration: Double.random(in: 3.0...4.0)),
            SCNAction.rotateBy(x: 0, y: 0, z: 0.08, duration: Double.random(in: 2.0...3.0)),
        ])
        container.runAction(SCNAction.repeatForever(sway))
        
        return container
    }
    
    private func createWaterLily() -> SCNNode {
        let container = SCNNode()
        
        // 연잎
        let leafCount = Int.random(in: 2...4)
        for i in 0..<leafCount {
            let leaf = SCNCylinder(radius: CGFloat(Float.random(in: 0.12...0.18)), height: 0.01)
            let leafMat = SCNMaterial()
            leafMat.diffuse.contents = NSColor(red: 0.2, green: 0.55, blue: 0.25, alpha: 1.0)
            leaf.materials = [leafMat]
            
            let leafNode = SCNNode(geometry: leaf)
            leafNode.position = SCNVector3(
                CGFloat(i) * 0.15 - 0.1,
                0,
                CGFloat(Float.random(in: -0.1...0.1))
            )
            leafNode.eulerAngles.z = CGFloat(Float.random(in: -0.1...0.1))
            container.addChildNode(leafNode)
        }
        
        // 연꽃 (50% 확률)
        if Float.random(in: 0...1) < 0.5 {
            let flower = SCNNode()
            
            // 꽃잎
            for i in 0..<8 {
                let petal = SCNSphere(radius: 0.04)
                let petalMat = SCNMaterial()
                petalMat.diffuse.contents = NSColor(red: 1.0, green: 0.85, blue: 0.9, alpha: 1.0)
                petalMat.emission.contents = NSColor(red: 0.3, green: 0.2, blue: 0.25, alpha: 1.0)
                petal.materials = [petalMat]
                
                let petalNode = SCNNode(geometry: petal)
                let angle = CGFloat(i) * (CGFloat.pi * 2 / 8)
                petalNode.position = SCNVector3(cos(angle) * 0.035, 0.03, sin(angle) * 0.035)
                petalNode.scale = SCNVector3(0.8, 0.3, 1.2)
                flower.addChildNode(petalNode)
            }
            
            // 중심
            let center = SCNSphere(radius: 0.025)
            let centerMat = SCNMaterial()
            centerMat.diffuse.contents = NSColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0)
            centerMat.emission.contents = NSColor(red: 0.4, green: 0.35, blue: 0.1, alpha: 1.0)
            center.materials = [centerMat]
            let centerNode = SCNNode(geometry: center)
            centerNode.position.y = 0.03
            flower.addChildNode(centerNode)
            
            flower.position = SCNVector3(0, 0.01, 0)
            container.addChildNode(flower)
        }
        
        return container
    }
    
    // MARK: - Ancient Runes (✨ 고대 룬)
    private func setupAncientRunes() {
        // 바닥에 빛나는 마법 문양
        let runePositions: [(Float, Float)] = [
            (-1.0, -1.0), (Float(world.width) + 1.0, -1.0),
            (-1.0, Float(world.depth) + 1.0), (Float(world.width) + 1.0, Float(world.depth) + 1.0),
        ]
        
        for (x, z) in runePositions {
            let rune = createRuneCircle()
            rune.position = SCNVector3(x, 0.01, z)
            scene.rootNode.addChildNode(rune)
        }
    }
    
    private func createRuneCircle() -> SCNNode {
        let container = SCNNode()
        
        // 메인 원
        let circle = SCNCylinder(radius: 0.3, height: 0.005)
        let circleMat = SCNMaterial()
        circleMat.diffuse.contents = NSColor.clear
        circleMat.emission.contents = NSColor(red: 0.3, green: 0.8, blue: 0.9, alpha: 0.4)
        circleMat.transparency = 0.6
        circleMat.isDoubleSided = true
        
        // 룬 문양 셰이더
        circleMat.shaderModifiers = [
            .surface: """
                float2 uv = _surface.diffuseTexcoord * 2.0 - 1.0;
                float time = scn_frame.time;
                
                float dist = length(uv);
                float angle = atan2(uv.y, uv.x);
                
                // 동심원
                float rings = smoothstep(0.02, 0.0, abs(fract(dist * 4.0) - 0.5) - 0.45);
                rings += smoothstep(0.02, 0.0, abs(dist - 0.9) - 0.02);
                rings += smoothstep(0.02, 0.0, abs(dist - 0.6) - 0.02);
                
                // 룬 심볼 (회전하는 선들)
                float symbols = 0.0;
                for (int i = 0; i < 6; i++) {
                    float a = float(i) * 3.14159 / 3.0 + time * 0.3;
                    float2 dir = float2(cos(a), sin(a));
                    float line = smoothstep(0.03, 0.0, abs(dot(uv, float2(-dir.y, dir.x))));
                    line *= step(0.2, dist) * step(dist, 0.85);
                    symbols += line * 0.3;
                }
                
                // 깜빡임
                float pulse = sin(time * 2.0) * 0.3 + 0.7;
                float glow = (rings + symbols) * pulse;
                
                _surface.emission.rgb = float3(0.3, 0.8, 0.9) * glow;
                _surface.diffuse.a = glow * 0.5;
            """
        ]
        
        circle.materials = [circleMat]
        let circleNode = SCNNode(geometry: circle)
        container.addChildNode(circleNode)
        
        return container
    }
    
    // MARK: - Particles (반짝이는 효과)
    private func setupParticles() {
        // 떠다니는 반딧불 파티클 (움직이지 않음 - 부유하는 느낌)
        let particle = SCNParticleSystem()
        particle.particleSize = 0.025
        particle.birthRate = 2
        particle.particleLifeSpan = 8
        particle.particleColor = NSColor(red: 1.0, green: 0.95, blue: 0.7, alpha: 0.4)
        particle.particleColorVariation = SCNVector4(0.1, 0.1, 0.05, 0.2)
        particle.emitterShape = SCNBox(
            width: CGFloat(world.width),
            height: 1.5,
            length: CGFloat(world.depth),
            chamferRadius: 0
        )
        particle.spreadingAngle = 0
        particle.particleVelocity = 0  // 움직이지 않음
        particle.particleVelocityVariation = 0
        particle.blendMode = .additive
        particle.isAffectedByGravity = false
        particle.particleImage = createSparkleImage()
        
        // 서서히 나타났다 사라지는 효과
        particle.particleIntensity = 0.6
        particle.particleIntensityVariation = 0.3
        
        let particleNode = SCNNode()
        particleNode.addParticleSystem(particle)
        particleNode.position = SCNVector3(Float(world.width) / 2, 0.8, Float(world.depth) / 2)
        scene.rootNode.addChildNode(particleNode)
    }
    
    private func createSparkleImage() -> NSImage {
        let size: CGFloat = 32
        let image = NSImage(size: NSSize(width: size, height: size))
        
        image.lockFocus()
        
        let gradient = NSGradient(colors: [
            NSColor(white: 1.0, alpha: 1.0),
            NSColor(white: 1.0, alpha: 0.5),
            NSColor(white: 1.0, alpha: 0.0)
        ])
        
        let rect = NSRect(origin: .zero, size: NSSize(width: size, height: size))
        let path = NSBezierPath(ovalIn: rect)
        gradient?.draw(in: path, relativeCenterPosition: .zero)
        
        image.unlockFocus()
        return image
    }
    
    // MARK: - Resource Objects (벌목/채굴 가능한 오브젝트)
    
    private var harvestableTreeNodes: [String: SCNNode] = [:]
    private var harvestableRockNodes: [String: SCNNode] = [:]
    private var buildSiteNodes: [String: SCNNode] = [:]
    
    func setupHarvestableTree(at x: Int, z: Int, id: String) {
        let tree = createHarvestableTree()
        let pos = worldPosition(x: x, z: z, y: tileHeight)
        tree.position = pos
        tree.name = "harvestTree_\(id)"
        scene.rootNode.addChildNode(tree)
        harvestableTreeNodes[id] = tree
    }
    
    func setupHarvestableRock(at x: Int, z: Int, id: String) {
        let rock = createHarvestableRock()
        let pos = worldPosition(x: x, z: z, y: tileHeight)
        rock.position = pos
        rock.name = "harvestRock_\(id)"
        scene.rootNode.addChildNode(rock)
        harvestableRockNodes[id] = rock
    }
    
    func setupBuildSite(at x: Int, z: Int, id: String, type: StructureType) {
        let site = createBuildSiteMarker(type: type)
        let pos = worldPosition(x: x, z: z, y: tileHeight + 0.01)
        site.position = pos
        site.name = "buildSite_\(id)"
        scene.rootNode.addChildNode(site)
        buildSiteNodes[id] = site
    }
    
    private func createHarvestableTree() -> SCNNode {
        let container = SCNNode()
        
        // 굵은 줄기
        let trunk = SCNCylinder(radius: 0.12, height: 0.8)
        let trunkMat = SCNMaterial()
        trunkMat.diffuse.contents = NSColor(red: 0.4, green: 0.28, blue: 0.18, alpha: 1.0)
        trunk.materials = [trunkMat]
        let trunkNode = SCNNode(geometry: trunk)
        trunkNode.position.y = 0.4
        container.addChildNode(trunkNode)
        
        // 잎사귀 (크고 뭉툭하게)
        let foliage = SCNSphere(radius: 0.5)
        let foliageMat = SCNMaterial()
        foliageMat.diffuse.contents = NSColor(red: 0.25, green: 0.55, blue: 0.2, alpha: 1.0)
        foliage.materials = [foliageMat]
        let foliageNode = SCNNode(geometry: foliage)
        foliageNode.position.y = 1.0
        foliageNode.name = "foliage"
        container.addChildNode(foliageNode)
        
        // 하이라이트 (상호작용 가능 표시)
        let highlight = SCNCylinder(radius: 0.45, height: 0.02)
        let highlightMat = SCNMaterial()
        highlightMat.diffuse.contents = NSColor.clear
        highlightMat.emission.contents = NSColor(red: 0.3, green: 0.8, blue: 0.3, alpha: 0.5)
        highlight.materials = [highlightMat]
        let highlightNode = SCNNode(geometry: highlight)
        highlightNode.position.y = 0.01
        highlightNode.name = "highlight"
        
        // 펄스 애니메이션
        let pulse = SCNAction.sequence([
            SCNAction.fadeOpacity(to: 0.3, duration: 1.0),
            SCNAction.fadeOpacity(to: 0.7, duration: 1.0),
        ])
        highlightNode.runAction(SCNAction.repeatForever(pulse))
        container.addChildNode(highlightNode)
        
        container.castsShadow = true
        return container
    }
    
    private func createHarvestableRock() -> SCNNode {
        let container = SCNNode()
        
        // 메인 바위
        let rock = SCNSphere(radius: 0.35)
        rock.segmentCount = 12
        let rockMat = SCNMaterial()
        rockMat.diffuse.contents = NSColor(white: 0.5, alpha: 1.0)
        rockMat.roughness.contents = 0.9
        rock.materials = [rockMat]
        let rockNode = SCNNode(geometry: rock)
        rockNode.position.y = 0.2
        rockNode.scale = SCNVector3(1.0, 0.7, 1.0)
        container.addChildNode(rockNode)
        
        // 작은 바위들
        for _ in 0..<2 {
            let small = SCNSphere(radius: CGFloat(Float.random(in: 0.1...0.18)))
            small.materials = [rockMat]
            let smallNode = SCNNode(geometry: small)
            smallNode.position = SCNVector3(
                CGFloat(Float.random(in: -0.2...0.2)),
                CGFloat(Float.random(in: 0.05...0.15)),
                CGFloat(Float.random(in: -0.2...0.2))
            )
            container.addChildNode(smallNode)
        }
        
        // 하이라이트
        let highlight = SCNCylinder(radius: 0.4, height: 0.02)
        let highlightMat = SCNMaterial()
        highlightMat.diffuse.contents = NSColor.clear
        highlightMat.emission.contents = NSColor(red: 0.5, green: 0.5, blue: 0.8, alpha: 0.5)
        highlight.materials = [highlightMat]
        let highlightNode = SCNNode(geometry: highlight)
        highlightNode.position.y = 0.01
        
        let pulse = SCNAction.sequence([
            SCNAction.fadeOpacity(to: 0.3, duration: 1.0),
            SCNAction.fadeOpacity(to: 0.7, duration: 1.0),
        ])
        highlightNode.runAction(SCNAction.repeatForever(pulse))
        container.addChildNode(highlightNode)
        
        container.castsShadow = true
        return container
    }
    
    private func createBuildSiteMarker(type: StructureType) -> SCNNode {
        let container = SCNNode()
        
        // 건설 지점 바닥 마커
        let base = SCNCylinder(radius: 0.6, height: 0.02)
        let baseMat = SCNMaterial()
        baseMat.diffuse.contents = NSColor.clear
        baseMat.emission.contents = NSColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 0.5)
        baseMat.transparency = 0.7
        base.materials = [baseMat]
        let baseNode = SCNNode(geometry: base)
        container.addChildNode(baseNode)
        
        // 건설 프레임 (점선 윤곽)
        let frameHeight: CGFloat = type == .bridge ? 0.3 : 0.8
        
        // 모서리 기둥들
        let corners: [(CGFloat, CGFloat)] = [(-0.4, -0.4), (0.4, -0.4), (0.4, 0.4), (-0.4, 0.4)]
        for (x, z) in corners {
            let pole = SCNCylinder(radius: 0.02, height: frameHeight)
            let poleMat = SCNMaterial()
            poleMat.diffuse.contents = NSColor.orange.withAlphaComponent(0.6)
            pole.materials = [poleMat]
            let poleNode = SCNNode(geometry: pole)
            poleNode.position = SCNVector3(x, frameHeight / 2, z)
            container.addChildNode(poleNode)
        }
        
        // 아이콘 (떠있는 3D 심볼)
        let iconText = SCNText(string: type.icon, extrusionDepth: 0.05)
        iconText.font = NSFont.systemFont(ofSize: 0.3)
        let iconMat = SCNMaterial()
        iconMat.diffuse.contents = NSColor.orange
        iconText.materials = [iconMat]
        let iconNode = SCNNode(geometry: iconText)
        iconNode.position = SCNVector3(-0.15, frameHeight + 0.2, 0)
        
        // 회전 애니메이션
        let rotate = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 4.0)
        iconNode.runAction(SCNAction.repeatForever(rotate))
        container.addChildNode(iconNode)
        
        container.name = "buildSite"
        return container
    }
    
    // MARK: - Resource Animations
    
    @MainActor
    func animateChop(at x: Int, z: Int) async {
        await withCheckedContinuation { continuation in
            // 캐릭터가 도끼질하는 동작
            let swing1 = SCNAction.rotateBy(x: 0.3, y: 0, z: 0, duration: 0.15)
            let swing2 = SCNAction.rotateBy(x: -0.3, y: 0, z: 0, duration: 0.1)
            let wait = SCNAction.wait(duration: 0.1)
            self.characterNode.runAction(SCNAction.sequence([swing1, swing2, wait])) {
                continuation.resume()
            }
        }
    }
    
    @MainActor
    func animateTreeFall(at x: Int, z: Int) async {
        // 나무 찾기
        let key = harvestableTreeNodes.first { $0.value.position.x == worldPosition(x: x, z: z, y: 0).x }?.key
        guard let treeKey = key, let tree = harvestableTreeNodes[treeKey] else { return }
        
        await withCheckedContinuation { continuation in
            // 나무 쓰러지는 애니메이션
            let fall = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat.pi / 2, duration: 0.5)
            fall.timingMode = .easeIn
            let shrink = SCNAction.scale(to: 0.1, duration: 0.3)
            let fade = SCNAction.fadeOut(duration: 0.3)
            
            tree.runAction(SCNAction.sequence([fall, SCNAction.group([shrink, fade])])) {
                tree.removeFromParentNode()
                continuation.resume()
            }
        }
        
        harvestableTreeNodes.removeValue(forKey: treeKey)
    }
    
    @MainActor
    func animateMine(at x: Int, z: Int) async {
        await withCheckedContinuation { continuation in
            // 캐릭터가 곡괭이질
            let swing = SCNAction.sequence([
                SCNAction.rotateBy(x: 0.2, y: 0, z: 0.2, duration: 0.1),
                SCNAction.rotateBy(x: -0.2, y: 0, z: -0.2, duration: 0.1),
            ])
            self.characterNode.runAction(swing) {
                continuation.resume()
            }
        }
    }
    
    @MainActor
    func animateRockBreak(at x: Int, z: Int) async {
        let key = harvestableRockNodes.first { $0.value.position.x == worldPosition(x: x, z: z, y: 0).x }?.key
        guard let rockKey = key, let rock = harvestableRockNodes[rockKey] else { return }
        
        await withCheckedContinuation { continuation in
            // 바위 부서지는 애니메이션
            let shake = SCNAction.sequence([
                SCNAction.moveBy(x: 0.03, y: 0, z: 0, duration: 0.05),
                SCNAction.moveBy(x: -0.06, y: 0, z: 0, duration: 0.05),
                SCNAction.moveBy(x: 0.03, y: 0, z: 0, duration: 0.05),
            ])
            let shrink = SCNAction.scale(to: 0.0, duration: 0.3)
            
            rock.runAction(SCNAction.sequence([shake, shrink])) {
                rock.removeFromParentNode()
                continuation.resume()
            }
        }
        
        harvestableRockNodes.removeValue(forKey: rockKey)
    }
    
    @MainActor
    func animateCraft() async {
        // 제작 이펙트 (반짝임)
        let sparkle = SCNNode()
        let particleSystem = SCNParticleSystem()
        particleSystem.particleSize = 0.05
        particleSystem.birthRate = 30
        particleSystem.particleLifeSpan = 0.5
        particleSystem.emissionDuration = 0.3
        particleSystem.particleColor = NSColor.yellow
        particleSystem.blendMode = .additive
        sparkle.addParticleSystem(particleSystem)
        sparkle.position = characterNode.position
        sparkle.position.y += 0.3
        scene.rootNode.addChildNode(sparkle)
        
        await withCheckedContinuation { continuation in
            let wait = SCNAction.wait(duration: 0.5)
            sparkle.runAction(wait) {
                sparkle.removeFromParentNode()
                continuation.resume()
            }
        }
    }
    
    @MainActor
    func animateBuild(at x: Int, z: Int, progress: Int) async {
        // 건설 진행 애니메이션
        let key = buildSiteNodes.first { $0.value.position.x == worldPosition(x: x, z: z, y: 0).x }?.key
        guard let siteKey = key, let site = buildSiteNodes[siteKey] else { return }
        
        // 건설 이펙트
        let buildEffect = SCNNode()
        let particle = SCNParticleSystem()
        particle.particleSize = 0.03
        particle.birthRate = 20
        particle.particleLifeSpan = 0.4
        particle.emissionDuration = 0.2
        particle.particleColor = NSColor.orange
        particle.blendMode = .additive
        buildEffect.addParticleSystem(particle)
        buildEffect.position = site.position
        buildEffect.position.y += 0.4
        scene.rootNode.addChildNode(buildEffect)
        
        // 캐릭터 동작
        await withCheckedContinuation { continuation in
            let hammer = SCNAction.sequence([
                SCNAction.rotateBy(x: 0, y: 0, z: 0.2, duration: 0.1),
                SCNAction.rotateBy(x: 0, y: 0, z: -0.2, duration: 0.1),
            ])
            let wait = SCNAction.wait(duration: 0.2)
            self.characterNode.runAction(SCNAction.sequence([SCNAction.repeat(hammer, count: 2), wait])) {
                buildEffect.removeFromParentNode()
                continuation.resume()
            }
        }
    }
    
    @MainActor
    func animateBuildComplete(at x: Int, z: Int, type: StructureType) async {
        let key = buildSiteNodes.first { $0.value.position.x == worldPosition(x: x, z: z, y: 0).x }?.key
        guard let siteKey = key, let site = buildSiteNodes[siteKey] else { return }
        
        // 건설 지점 제거
        site.removeFromParentNode()
        buildSiteNodes.removeValue(forKey: siteKey)
        
        // 완성된 건물 생성
        let structure = createCompletedStructure(type: type)
        structure.position = worldPosition(x: x, z: z, y: tileHeight)
        structure.scale = SCNVector3(0.1, 0.1, 0.1)
        scene.rootNode.addChildNode(structure)
        
        // 팡! 하고 나타나는 애니메이션
        await withCheckedContinuation { continuation in
            let scaleUp = SCNAction.scale(to: 1.2, duration: 0.2)
            let scaleNormal = SCNAction.scale(to: 1.0, duration: 0.1)
            structure.runAction(SCNAction.sequence([scaleUp, scaleNormal])) {
                continuation.resume()
            }
        }
    }
    
    private func createCompletedStructure(type: StructureType) -> SCNNode {
        let container = SCNNode()
        
        switch type {
        case .bridge:
            // 다리 (판자 깔린 모양)
            let plank = SCNBox(width: 1.2, height: 0.1, length: 0.8, chamferRadius: 0.02)
            let plankMat = SCNMaterial()
            plankMat.diffuse.contents = NSColor(red: 0.55, green: 0.4, blue: 0.25, alpha: 1.0)
            plank.materials = [plankMat]
            let plankNode = SCNNode(geometry: plank)
            plankNode.position.y = 0.05
            container.addChildNode(plankNode)
            
            // 난간
            for x: CGFloat in [-0.5, 0.5] {
                let rail = SCNBox(width: 0.05, height: 0.3, length: 0.7, chamferRadius: 0.01)
                rail.materials = [plankMat]
                let railNode = SCNNode(geometry: rail)
                railNode.position = SCNVector3(x, 0.2, 0)
                container.addChildNode(railNode)
            }
            
        case .house:
            // 집 (간단한 형태)
            let body = SCNBox(width: 0.7, height: 0.5, length: 0.6, chamferRadius: 0.02)
            let bodyMat = SCNMaterial()
            bodyMat.diffuse.contents = NSColor(red: 0.8, green: 0.7, blue: 0.5, alpha: 1.0)
            body.materials = [bodyMat]
            let bodyNode = SCNNode(geometry: body)
            bodyNode.position.y = 0.25
            container.addChildNode(bodyNode)
            
            // 지붕
            let roof = SCNPyramid(width: 0.8, height: 0.35, length: 0.7)
            let roofMat = SCNMaterial()
            roofMat.diffuse.contents = NSColor(red: 0.6, green: 0.25, blue: 0.2, alpha: 1.0)
            roof.materials = [roofMat]
            let roofNode = SCNNode(geometry: roof)
            roofNode.position.y = 0.55
            container.addChildNode(roofNode)
            
        case .windmill:
            // 풍차
            let tower = SCNCylinder(radius: 0.15, height: 0.8)
            let towerMat = SCNMaterial()
            towerMat.diffuse.contents = NSColor(red: 0.85, green: 0.8, blue: 0.7, alpha: 1.0)
            tower.materials = [towerMat]
            let towerNode = SCNNode(geometry: tower)
            towerNode.position.y = 0.4
            container.addChildNode(towerNode)
            
            // 날개
            let bladeContainer = SCNNode()
            for i in 0..<4 {
                let blade = SCNBox(width: 0.08, height: 0.5, length: 0.02, chamferRadius: 0.01)
                let bladeMat = SCNMaterial()
                bladeMat.diffuse.contents = NSColor(red: 0.55, green: 0.4, blue: 0.25, alpha: 1.0)
                blade.materials = [bladeMat]
                let bladeNode = SCNNode(geometry: blade)
                bladeNode.position.y = 0.25
                bladeNode.eulerAngles.z = CGFloat(i) * CGFloat.pi / 2
                bladeContainer.addChildNode(bladeNode)
            }
            bladeContainer.position = SCNVector3(0.16, 0.7, 0)
            bladeContainer.eulerAngles.y = CGFloat.pi / 2
            
            // 회전 애니메이션
            let rotate = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat.pi * 2, duration: 4.0)
            bladeContainer.runAction(SCNAction.repeatForever(rotate))
            container.addChildNode(bladeContainer)
            
        default:
            // 기본 건물
            let box = SCNBox(width: 0.6, height: 0.4, length: 0.6, chamferRadius: 0.05)
            let boxMat = SCNMaterial()
            boxMat.diffuse.contents = NSColor.gray
            box.materials = [boxMat]
            let boxNode = SCNNode(geometry: box)
            boxNode.position.y = 0.2
            container.addChildNode(boxNode)
        }
        
        container.castsShadow = true
        return container
    }
}
