import SceneKit
import AppKit

/// 지형 관리 (타일, 물, 섬 등)
class TerrainManager {

    // MARK: - Dependencies

    private weak var scene: SCNScene?
    private let world: WorldModel
    private let tileSize: Float
    private let tileHeight: Float
    private let waterLevel: Float
    private let worldPosition: (Int, Int, Float) -> SCNVector3

    // MARK: - Initialization

    init(
        scene: SCNScene,
        world: WorldModel,
        tileSize: Float,
        tileHeight: Float,
        waterLevel: Float,
        worldPosition: @escaping (Int, Int, Float) -> SCNVector3
    ) {
        self.scene = scene
        self.world = world
        self.tileSize = tileSize
        self.tileHeight = tileHeight
        self.waterLevel = waterLevel
        self.worldPosition = worldPosition
    }

    // MARK: - Public Setup Methods

    func setupTerrain() {
        setupWater()
        setupTiles()
        setupIslandEdges()
    }

    // MARK: - Water

    private func setupWater() {
        guard let scene = scene else { return }

        let waterSize: CGFloat = CGFloat(max(world.width, world.depth)) * 3.0
        let waterPlane = SCNPlane(width: waterSize, height: waterSize)

        let waterMaterial = SCNMaterial()
        waterMaterial.diffuse.contents = NSColor(red: 0.15, green: 0.35, blue: 0.55, alpha: 0.8)
        waterMaterial.emission.contents = NSColor(red: 0.05, green: 0.15, blue: 0.25, alpha: 1.0)
        waterMaterial.transparency = 0.75
        waterMaterial.lightingModel = .physicallyBased
        waterMaterial.metalness.contents = 0.1
        waterMaterial.roughness.contents = 0.2

        waterMaterial.shaderModifiers = [
            .surface: """
                float time = scn_frame.time;
                float2 uv = _surface.diffuseTexcoord;

                // 물결 (Gerstner waves)
                float wave1 = sin(uv.x * 8.0 + time * 1.2) * 0.03;
                float wave2 = sin(uv.y * 6.0 - time * 0.8) * 0.025;
                float wave3 = sin((uv.x + uv.y) * 10.0 + time * 1.5) * 0.02;

                float displacement = wave1 + wave2 + wave3;
                _surface.position.y += displacement;

                // 반짝임
                float sparkle = sin(uv.x * 30.0 + time * 3.0) * sin(uv.y * 25.0 - time * 2.5);
                sparkle = smoothstep(0.85, 0.95, sparkle);
                _surface.emission.rgb += float3(0.15, 0.25, 0.35) * sparkle;

                // 물 색상 변화 (깊이감)
                float depth = sin(uv.x * 4.0 + time * 0.3) * sin(uv.y * 5.0 + time * 0.4) * 0.5 + 0.5;
                _surface.diffuse.rgb = mix(
                    float3(0.15, 0.35, 0.55),
                    float3(0.1, 0.25, 0.45),
                    depth * 0.3
                );
            """
        ]

        waterPlane.materials = [waterMaterial]

        let waterNode = SCNNode(geometry: waterPlane)
        waterNode.eulerAngles.x = -.pi / 2
        waterNode.position = SCNVector3(
            Float(world.width) / 2.0,
            waterLevel,
            Float(world.depth) / 2.0
        )
        waterNode.castsShadow = false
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
        guard let scene = scene else { return }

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
        slopeNode.position = worldPosition(x, z, 0)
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
        pillarNode.position = worldPosition(x, z, waterLevel + pillarHeight / 2 - 0.1)
        pillarNode.position.x += CGFloat(offsetX) * 1.1
        pillarNode.position.z += CGFloat(offsetZ) * 1.1
        pillarNode.eulerAngles.y = rotation

        scene.rootNode.addChildNode(pillarNode)
    }

    private func createTile(x: Int, z: Int, height: Int, tile: Tile) {
        guard let scene = scene else { return }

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

        container.position = worldPosition(x, z, 0)
        scene.rootNode.addChildNode(container)
    }

    // MARK: - Ground Materials

    private func createGroundMaterial(for groundType: GroundType) -> SCNMaterial {
        let material = SCNMaterial()

        switch groundType {
        // PBR 텍스처 타일 (실제 텍스처 파일 사용)
        case .stonePBR, .woodPBR, .metalTile, .leatherTile:
            return PBRTextureLoader.shared.createPBRMaterial(for: groundType)

        // 🌱 잔디 타일 (6종)
        case .grass:
            // 일반 잔디 - 기본 초록 (개선된 버전)
            material.diffuse.contents = NSColor(red: 0.35, green: 0.65, blue: 0.3, alpha: 1.0)
            material.roughness.contents = 0.9
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // Layer 1: 큰 패치 (밝고 어두운 영역)
                    float bigPatch = sin(uv.x * 3.14159 * 4.0) * sin(uv.y * 3.14159 * 3.0);
                    bigPatch = bigPatch * 0.5 + 0.5;  // 0~1 범위로

                    // Layer 2: 중간 크기 얼룩 (풀 뭉치)
                    float midNoise = fract(sin(dot(floor(uv * 20.0), float2(12.9898, 78.233))) * 43758.5453);
                    float grassClumps = smoothstep(0.3, 0.7, midNoise);

                    // Layer 3: 풀잎 디테일 (미세 스트라이프)
                    float grassBlades = sin(uv.y * 3.14159 * 60.0 + sin(uv.x * 3.14159 * 10.0) * 2.0) * 0.5 + 0.5;
                    grassBlades = pow(grassBlades, 3.0);

                    // Layer 4: 미세 노이즈 (질감)
                    float fineNoise = fract(sin(dot(uv * 150.0, float2(39.346, 11.135))) * 22345.678);

                    // 색상 조합
                    float3 darkGreen = float3(0.25, 0.5, 0.25);   // 어두운 초록
                    float3 midGreen = float3(0.35, 0.65, 0.3);    // 중간 초록
                    float3 brightGreen = float3(0.45, 0.75, 0.35);// 밝은 초록

                    // 패치 기반 색상 믹스
                    float3 grassColor = mix(darkGreen, midGreen, bigPatch * 0.6 + 0.4);
                    grassColor = mix(grassColor, brightGreen, grassClumps * 0.3);

                    // 풀잎 디테일 추가
                    grassColor *= 0.85 + grassBlades * 0.15;

                    // 미세 질감
                    grassColor *= 0.95 + fineNoise * 0.1;

                    _surface.diffuse.rgb = grassColor;

                    // 노멀 맵 효과 (입체감)
                    float3 normalVariation = float3(
                        (grassClumps - 0.5) * 0.2,
                        1.0,
                        (grassBlades - 0.5) * 0.1
                    );
                    _surface.normal = normalize(_surface.normal + normalVariation * 0.3);
                """
            ]

        case .grassShort:
            // 짧은 잔디 - 밝은 초록, 골프장 느낌
            material.diffuse.contents = NSColor(red: 0.45, green: 0.75, blue: 0.35, alpha: 1.0)
            material.roughness.contents = 0.7
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // 골프장 스타일: 깔끔하고 균일한 패턴
                    // Layer 1: 부드러운 웨이브 (깎은 잔디 라인)
                    float mowLines = sin(uv.y * 3.14159 * 15.0) * 0.5 + 0.5;
                    mowLines = smoothstep(0.4, 0.6, mowLines);

                    // Layer 2: 미세한 밝기 변화
                    float softVariation = sin(uv.x * 3.14159 * 3.0) * sin(uv.y * 3.14159 * 2.0) * 0.5 + 0.5;

                    // Layer 3: 매우 작은 텍스처
                    float microTexture = fract(sin(dot(uv * 200.0, float2(12.9898, 78.233))) * 43758.5453);

                    // 밝은 초록 색상
                    float3 lightGreen = float3(0.5, 0.8, 0.4);
                    float3 mediumGreen = float3(0.4, 0.7, 0.3);

                    float3 grassColor = mix(mediumGreen, lightGreen, mowLines * 0.3 + softVariation * 0.2);
                    grassColor *= 0.95 + microTexture * 0.1;

                    _surface.diffuse.rgb = grassColor;
                    _surface.roughness = 0.6;

                    // 매끄러운 표면 (노멀 변화 적음)
                    float3 normalVariation = float3(0, 1.0, (mowLines - 0.5) * 0.05);
                    _surface.normal = normalize(_surface.normal + normalVariation * 0.1);
                """
            ]

        case .grassLush:
            // 무성한 잔디 - 진한 초록, 풍성한 텍스처
            material.diffuse.contents = NSColor(red: 0.25, green: 0.55, blue: 0.25, alpha: 1.0)
            material.roughness.contents = 0.95
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // Layer 1: 큰 풀 뭉치 (덤불 같은 느낌)
                    float bigClumps = fract(sin(dot(floor(uv * 8.0), float2(12.9898, 78.233))) * 43758.5453);
                    bigClumps = smoothstep(0.2, 0.8, bigClumps);

                    // Layer 2: 풀잎 방향 (랜덤 스트라이프)
                    float2 clumpUV = floor(uv * 8.0);
                    float angle = fract(sin(dot(clumpUV, float2(39.346, 11.135))) * 22345.678) * 6.28318;
                    float2 rotatedUV = float2(
                        uv.x * cos(angle) - uv.y * sin(angle),
                        uv.x * sin(angle) + uv.y * cos(angle)
                    );
                    float grassBlades = sin(rotatedUV.y * 3.14159 * 80.0) * 0.5 + 0.5;
                    grassBlades = pow(grassBlades, 2.0);

                    // Layer 3: 풀 사이 그림자
                    float shadow = smoothstep(0.3, 0.7, bigClumps);

                    // Layer 4: 미세 노이즈
                    float fineNoise = fract(sin(dot(uv * 200.0, float2(73.123, 45.678))) * 12345.678);

                    // 매우 진한 초록 (야생 느낌)
                    float3 veryDarkGreen = float3(0.15, 0.35, 0.15);
                    float3 darkGreen = float3(0.25, 0.5, 0.25);
                    float3 mediumGreen = float3(0.35, 0.6, 0.3);

                    float3 grassColor = mix(veryDarkGreen, darkGreen, shadow);
                    grassColor = mix(grassColor, mediumGreen, bigClumps * 0.4);
                    grassColor *= 0.8 + grassBlades * 0.2;
                    grassColor *= 0.9 + fineNoise * 0.2;

                    _surface.diffuse.rgb = grassColor;

                    // 강한 노멀 변화 (울퉁불퉁)
                    float3 normalVariation = float3(
                        (bigClumps - 0.5) * 0.4,
                        1.0,
                        (grassBlades - 0.5) * 0.3
                    );
                    _surface.normal = normalize(_surface.normal + normalVariation * 0.5);
                """
            ]

        case .grassDry:
            // 마른 잔디 - 황갈색, 건조한 느낌
            material.diffuse.contents = NSColor(red: 0.55, green: 0.5, blue: 0.3, alpha: 1.0)
            material.roughness.contents = 0.95
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // Layer 1: 마른 패치 (죽은 잔디 영역)
                    float deadPatches = fract(sin(dot(floor(uv * 12.0), float2(12.9898, 78.233))) * 43758.5453);
                    deadPatches = smoothstep(0.3, 0.7, deadPatches);

                    // Layer 2: 거친 풀잎 (드문드문)
                    float sparseGrass = fract(sin(dot(uv * 80.0, float2(39.346, 11.135))) * 22345.678);
                    sparseGrass = step(0.6, sparseGrass);

                    // Layer 3: 흙 노출 (군데군데 보이는 갈색 흙)
                    float exposedSoil = fract(sin(dot(floor(uv * 25.0), float2(73.123, 45.678))) * 12345.678);
                    exposedSoil = step(0.7, exposedSoil);

                    // Layer 4: 미세 질감
                    float roughTexture = fract(sin(dot(uv * 150.0, float2(91.234, 67.891))) * 54321.123);

                    // 색상 정의
                    float3 deadYellow = float3(0.65, 0.6, 0.35);    // 마른 노란색
                    float3 dryBrown = float3(0.5, 0.45, 0.25);      // 마른 갈색
                    float3 soilBrown = float3(0.4, 0.35, 0.2);      // 흙 갈색

                    float3 grassColor = mix(dryBrown, deadYellow, deadPatches);
                    grassColor = mix(grassColor, soilBrown, exposedSoil * 0.5);
                    grassColor *= 0.85 + sparseGrass * 0.15;
                    grassColor *= 0.9 + roughTexture * 0.2;

                    _surface.diffuse.rgb = grassColor;

                    // 거친 노멀 (울퉁불퉁한 건조 표면)
                    float3 normalVariation = float3(
                        (deadPatches - 0.5) * 0.3,
                        1.0,
                        (exposedSoil - 0.5) * 0.2
                    );
                    _surface.normal = normalize(_surface.normal + normalVariation * 0.4);
                """
            ]

        case .grassMoss:
            // 이끼 잔디 - 청록색, 촉촉한 느낌
            material.diffuse.contents = NSColor(red: 0.25, green: 0.55, blue: 0.45, alpha: 1.0)
            material.roughness.contents = 0.85
            material.metalness.contents = 0.1
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // Layer 1: 이끼 덩어리 (큰 패치)
                    float mossClumps = fract(sin(dot(floor(uv * 15.0), float2(12.9898, 78.233))) * 43758.5453);
                    mossClumps = smoothstep(0.2, 0.8, mossClumps);

                    // Layer 2: 이끼 스팟 (작은 원형 패턴)
                    float2 spotUV = fract(uv * 20.0);
                    float spotDist = distance(spotUV, float2(0.5, 0.5));
                    float mossSpot = smoothstep(0.4, 0.2, spotDist);
                    mossSpot *= step(0.6, fract(sin(dot(floor(uv * 20.0), float2(39.346, 11.135))) * 22345.678));

                    // Layer 3: 젖은 표면 효과
                    float wetness = sin(uv.x * 3.14159 * 5.0) * sin(uv.y * 3.14159 * 3.0) * 0.5 + 0.5;

                    // Layer 4: 미세 질감
                    float microTexture = fract(sin(dot(uv * 100.0, float2(73.123, 45.678))) * 12345.678);

                    // 색상 정의
                    float3 darkMoss = float3(0.2, 0.45, 0.38);      // 어두운 이끼
                    float3 brightMoss = float3(0.3, 0.58, 0.48);    // 밝은 이끼
                    float3 cyanMoss = float3(0.25, 0.6, 0.52);      // 청록 이끼

                    float3 mossColor = mix(darkMoss, brightMoss, mossClumps);
                    mossColor = mix(mossColor, cyanMoss, mossSpot * 0.6);
                    mossColor *= 0.85 + microTexture * 0.15;

                    _surface.diffuse.rgb = mossColor;

                    // 촉촉한 반사 (젖은 영역)
                    _surface.roughness = mix(0.85, 0.5, wetness * 0.3);
                    _surface.metalness = 0.05 + wetness * 0.1;

                    // 부드러운 노멀 (이끼 질감)
                    float3 normalVariation = float3(
                        (mossClumps - 0.5) * 0.15,
                        1.0,
                        (mossSpot - 0.3) * 0.1
                    );
                    _surface.normal = normalize(_surface.normal + normalVariation * 0.25);
                """
            ]

        case .grassFlowery:
            // 꽃핀 잔디 - 초록 + 작은 꽃들
            material.diffuse.contents = NSColor(red: 0.35, green: 0.65, blue: 0.3, alpha: 1.0)
            material.roughness.contents = 0.9
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;

                    // Layer 1: 잔디 베이스 (일반 잔디와 유사)
                    float grassPatch = sin(uv.x * 3.14159 * 3.0) * sin(uv.y * 3.14159 * 2.0) * 0.5 + 0.5;
                    float grassNoise = fract(sin(dot(uv * 80.0, float2(12.9898, 78.233))) * 43758.5453);
                    float3 darkGreen = float3(0.3, 0.6, 0.28);
                    float3 brightGreen = float3(0.4, 0.7, 0.32);
                    float3 grassColor = mix(darkGreen, brightGreen, grassPatch * 0.5 + grassNoise * 0.3);

                    // Layer 2: 꽃 생성 (더 크고 선명하게)
                    float2 flowerUV = fract(uv * 18.0);  // 25 -> 18로 (꽃 크기 증가)
                    float2 flowerCenter = float2(0.5, 0.5);
                    float flowerDist = distance(flowerUV, flowerCenter);

                    // 꽃잎 모양 (5개 꽃잎)
                    float petalAngle = atan2(flowerUV.y - 0.5, flowerUV.x - 0.5);
                    float petalPattern = sin(petalAngle * 5.0) * 0.08 + 0.12;
                    float isFlower = smoothstep(petalPattern + 0.05, petalPattern, flowerDist);

                    // 꽃 랜덤 배치 (모든 셀에 꽃이 있지 않게)
                    float flowerExists = step(0.4, fract(sin(dot(floor(uv * 18.0), float2(12.9898, 78.233))) * 43758.5453));
                    isFlower *= flowerExists;

                    // 꽃 색상 (셀마다 다른 색)
                    float flowerSeed = fract(sin(dot(floor(uv * 18.0), float2(39.346, 11.135))) * 22345.678);
                    float3 flowerColor;
                    if (flowerSeed < 0.25) {
                        flowerColor = float3(1.0, 0.85, 0.2);   // 진한 노란 꽃
                    } else if (flowerSeed < 0.5) {
                        flowerColor = float3(1.0, 0.6, 0.75);   // 분홍 꽃
                    } else if (flowerSeed < 0.75) {
                        flowerColor = float3(0.95, 0.95, 1.0);  // 흰 꽃
                    } else {
                        flowerColor = float3(0.8, 0.5, 0.9);    // 보라 꽃
                    }

                    // 꽃 중심 (더 어둡게)
                    float flowerCore = smoothstep(0.06, 0.03, flowerDist) * flowerExists;
                    float3 coreColor = float3(0.8, 0.6, 0.2);  // 노란 꽃술

                    // 최종 색상 합성
                    float3 finalColor = grassColor;
                    finalColor = mix(finalColor, flowerColor, isFlower * 0.9);
                    finalColor = mix(finalColor, coreColor, flowerCore * 0.8);

                    _surface.diffuse.rgb = finalColor;

                    // 꽃 부분 노멀 (약간 튀어나옴)
                    float3 normalVariation = float3(
                        (isFlower - 0.5) * 0.15,
                        1.0 + isFlower * 0.1,
                        (flowerCore - 0.5) * 0.1
                    );
                    _surface.normal = normalize(_surface.normal + normalVariation * 0.2);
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
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    float2 cellUV = fract(uv * 5.0);
                    float cell = step(0.1, cellUV.x) * step(0.1, cellUV.y) *
                                 step(cellUV.x, 0.9) * step(cellUV.y, 0.9);
                    _surface.diffuse.rgb *= 0.8 + cell * 0.25;
                """
            ]

        case .brickPath:
            material.diffuse.contents = NSColor(red: 0.65, green: 0.35, blue: 0.25, alpha: 1.0)
            material.roughness.contents = 0.75
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    float2 brickUV = fract(uv * float2(8.0, 4.0));
                    float brick = step(0.05, brickUV.x) * step(0.05, brickUV.y) *
                                  step(brickUV.x, 0.95) * step(brickUV.y, 0.95);
                    _surface.diffuse.rgb *= 0.75 + brick * 0.3;
                """
            ]

        case .woodPath:
            material.diffuse.contents = NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)
            material.roughness.contents = 0.65
            material.shaderModifiers = [
                .surface: """
                    float2 uv = _surface.diffuseTexcoord;
                    float grain = sin(uv.y * 30.0 + sin(uv.x * 2.0) * 5.0) * 0.15 + 0.85;
                    _surface.diffuse.rgb *= grain;
                """
            ]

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
