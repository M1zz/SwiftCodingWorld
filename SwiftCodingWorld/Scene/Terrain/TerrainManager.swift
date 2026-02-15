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
            // 일반 잔디 - 개별 풀잎 시뮬레이션 (Voronoi + 방향성 스트로크)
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
            // 짧은 잔디 - CoC 스타일 골프장 (진한 색상)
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
            // 무성한 잔디 - CoC 스타일 진한 숲 색상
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
            // 마른 잔디 - CoC 스타일 황갈색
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
            // 이끼 잔디 - CoC 스타일 진한 청록색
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
            // 꽃핀 잔디 - CoC 스타일 (진한 초록 + 밝은 꽃)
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
