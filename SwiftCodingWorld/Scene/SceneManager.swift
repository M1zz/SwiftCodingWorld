import SceneKit
import SwiftUI

/// 통합 씬 관리자 - 리팩토링 버전
/// 모듈화된 컴포넌트들을 조율하여 3D 씬을 관리
@MainActor
class SceneManager: ObservableObject {

    // MARK: - Properties

    let scene: SCNScene
    private var world: WorldModel

    // MARK: - Constants

    private let tileSize: Float = 1.0
    private let tileHeight: Float = 0.3
    private let waterLevel: Float = -0.5

    // MARK: - Managers

    private var sceneRenderer: SceneRenderer!
    private var terrainManager: TerrainManager!
    private var gameObjectManager: GameObjectManager!
    private var decorationManager: DecorationManager!
    private var npcManager: NPCManager!
    private var animationController: AnimationController!

    // MARK: - Character

    private var characterNode: SCNNode!

    // MARK: - Initialization

    init(world: WorldModel) {
        self.scene = SCNScene()
        self.world = world
        setupScene()
    }

    // MARK: - Scene Setup

    private func setupScene() {
        // 1. SceneRenderer: 하늘, 조명, 카메라 설정
        sceneRenderer = SceneRenderer(scene: scene, world: world)
        sceneRenderer.setupSceneEnvironment()

        // 2. TerrainManager: 타일, 물, 섬 설정
        terrainManager = TerrainManager(
            scene: scene,
            world: world,
            tileSize: tileSize,
            tileHeight: tileHeight,
            waterLevel: waterLevel,
            worldPosition: worldPosition
        )
        terrainManager.setupTerrain()

        // 3. GameObjectManager: Gem, Switch, 리소스 오브젝트
        gameObjectManager = GameObjectManager(
            scene: scene,
            world: world,
            tileHeight: tileHeight,
            worldPosition: worldPosition
        )
        gameObjectManager.setupGameObjects()

        // 4. DecorationManager: 나무, 풀, 꽃 등 장식 요소
        decorationManager = DecorationManager(
            scene: scene,
            world: world,
            tileHeight: tileHeight,
            worldPosition: worldPosition
        )
        decorationManager.setupAllDecorations()

        // 5. NPCManager: NPC 3D 렌더링
        npcManager = NPCManager(
            scene: scene,
            world: world,
            tileHeight: tileHeight,
            worldPosition: worldPosition
        )
        npcManager.setupNPCs()

        // 6. Character: 캐릭터 설정
        setupCharacter()

        // 7. AnimationController: 애니메이션 및 말풍선 관리
        animationController = AnimationController(
            characterNode: characterNode,
            gemNodes: gameObjectManager.getGemNodes(),
            switchNodes: gameObjectManager.getSwitchNodes(),
            world: world,
            tileHeight: tileHeight,
            worldPosition: worldPosition
        )
    }

    // MARK: - Character Setup

    private func setupCharacter() {
        characterNode = createCharacterNode()
        let pos = worldPosition(x: world.characterX, z: world.characterZ, y: tileHeight + 0.22)
        characterNode.position = pos
        characterNode.eulerAngles.y = world.characterDirection.angle
        scene.rootNode.addChildNode(characterNode)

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

    // MARK: - Helper

    func worldPosition(x: Int, z: Int, y: Float) -> SCNVector3 {
        return SCNVector3(
            Float(x) * tileSize + tileSize / 2,
            y,
            Float(z) * tileSize + tileSize / 2
        )
    }

    // MARK: - Animation Delegation

    func resetCharacterPosition() {
        animationController.resetCharacterPosition()
    }

    func animateMove(toX x: Int, toZ z: Int) async {
        await animationController.animateMove(toX: x, toZ: z)
    }

    func animateTurn(to direction: Direction) async {
        await animationController.animateTurn(to: direction)
    }

    func animateCollectGem(at x: Int, z: Int) async {
        await animationController.animateCollectGem(at: x, z: z)
    }

    func animateToggleSwitch(at x: Int, z: Int, isOpen: Bool) async {
        await animationController.animateToggleSwitch(at: x, z: z, isOpen: isOpen)
    }

    func animateBump(direction: Direction) async {
        await animationController.animateBump(direction: direction)
    }

    func showSpeechBubble(text: String) {
        animationController.showSpeechBubble(text: text)
    }

    func hideSpeechBubble() {
        animationController.hideSpeechBubble()
    }

    // MARK: - Resource Object Delegation

    func setupHarvestableTree(at x: Int, z: Int, id: String) {
        gameObjectManager.setupHarvestableTree(at: x, z: z, id: id)
    }

    func setupHarvestableRock(at x: Int, z: Int, id: String) {
        gameObjectManager.setupHarvestableRock(at: x, z: z, id: id)
    }

    func setupBuildSite(at x: Int, z: Int, id: String, type: StructureType) {
        gameObjectManager.setupBuildSite(at: x, z: z, id: id, type: type)
    }

    // MARK: - Resource Animation Delegation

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
        await gameObjectManager.animateTreeFall(at: x, z: z)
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
        await gameObjectManager.animateRockBreak(at: x, z: z)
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
        await gameObjectManager.animateBuild(at: x, z: z, progress: progress, characterNode: characterNode)
    }

    @MainActor
    func animateBuildComplete(at x: Int, z: Int, type: StructureType) async {
        await gameObjectManager.animateBuildComplete(at: x, z: z, type: type)
    }

    // MARK: - NPC Management

    func updateQuestIndicators() {
        npcManager.updateQuestIndicators()
    }
}
