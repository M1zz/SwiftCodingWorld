import SceneKit
import AppKit

/// 게임 오브젝트(Gem, Switch, 리소스 등) 관리
@MainActor
class GameObjectManager {

    // MARK: - Dependencies

    private weak var scene: SCNScene?
    private let world: WorldModel
    private let tileHeight: Float
    private let worldPosition: (Int, Int, Float) -> SCNVector3

    // MARK: - Object Storage

    private var gemNodes: [String: SCNNode] = [:]
    private var switchNodes: [String: SCNNode] = [:]
    private var switchLightNodes: [String: SCNNode] = [:]
    private var harvestableTreeNodes: [String: SCNNode] = [:]
    private var harvestableRockNodes: [String: SCNNode] = [:]
    private var buildSiteNodes: [String: SCNNode] = [:]

    // MARK: - Initialization

    init(
        scene: SCNScene,
        world: WorldModel,
        tileHeight: Float,
        worldPosition: @escaping (Int, Int, Float) -> SCNVector3
    ) {
        self.scene = scene
        self.world = world
        self.tileHeight = tileHeight
        self.worldPosition = worldPosition
    }

    // MARK: - Public Setup Methods

    func setupGameObjects() {
        setupGems()
        setupSwitches()
    }

    // MARK: - Gems

    func setupGems() {
        guard let scene = scene else { return }

        for (index, gem) in world.gems.enumerated() {
            let gemNode = createGemNode()
            let pos = worldPosition(gem.x, gem.z, tileHeight + 0.3)
            gemNode.position = pos
            gemNode.name = "gem_\(index)"
            scene.rootNode.addChildNode(gemNode)
            gemNodes["gem_\(index)"] = gemNode

            // Hover animation
            let hover = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.08, z: 0, duration: 1.0),
                SCNAction.moveBy(x: 0, y: -0.08, z: 0, duration: 1.0),
            ])
            hover.timingMode = .easeInEaseOut
            gemNode.runAction(SCNAction.repeatForever(hover))

            // Rotation
            let rotate = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 3.0)
            gemNode.runAction(SCNAction.repeatForever(rotate), forKey: "spin")
        }
    }

    private func createGemNode() -> SCNNode {
        let container = SCNNode()

        // Main crystal (diamond shape)
        let crystal = SCNNode()

        // Top pyramid
        let topPyramid = SCNPyramid(width: 0.15, height: 0.12, length: 0.15)
        let crystalMat = SCNMaterial()
        crystalMat.diffuse.contents = NSColor(red: 0.3, green: 0.8, blue: 1.0, alpha: 0.9)
        crystalMat.emission.contents = NSColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1.0)
        crystalMat.transparency = 0.7
        crystalMat.lightingModel = .physicallyBased
        crystalMat.metalness.contents = 0.3
        crystalMat.roughness.contents = 0.1
        topPyramid.materials = [crystalMat]

        let topNode = SCNNode(geometry: topPyramid)
        topNode.position = SCNVector3(0, 0.06, 0)
        crystal.addChildNode(topNode)

        // Bottom pyramid (inverted)
        let bottomPyramid = SCNPyramid(width: 0.15, height: 0.08, length: 0.15)
        bottomPyramid.materials = [crystalMat]
        let bottomNode = SCNNode(geometry: bottomPyramid)
        bottomNode.position = SCNVector3(0, -0.04, 0)
        bottomNode.eulerAngles.x = .pi
        crystal.addChildNode(bottomNode)

        container.addChildNode(crystal)

        // Glow ring at base
        let glowRing = SCNCylinder(radius: 0.18, height: 0.01)
        let ringMat = SCNMaterial()
        ringMat.diffuse.contents = NSColor.clear
        ringMat.emission.contents = NSColor(red: 0.3, green: 0.8, blue: 1.0, alpha: 0.4)
        ringMat.transparency = 0.6
        glowRing.materials = [ringMat]

        let ringNode = SCNNode(geometry: glowRing)
        ringNode.position.y = -0.08
        container.addChildNode(ringNode)

        // Sparkle particle
        let sparkle = SCNNode()
        let particleSystem = SCNParticleSystem()
        particleSystem.particleSize = 0.02
        particleSystem.birthRate = 3
        particleSystem.particleLifeSpan = 1.0
        particleSystem.particleColor = NSColor(red: 0.4, green: 0.9, blue: 1.0, alpha: 0.7)
        particleSystem.particleColorVariation = SCNVector4(0.1, 0.1, 0.0, 0.2)
        particleSystem.emitterShape = SCNSphere(radius: 0.1)
        particleSystem.particleVelocity = 0.05
        particleSystem.particleVelocityVariation = 0.02
        particleSystem.blendMode = .additive
        particleSystem.isAffectedByGravity = false
        sparkle.addParticleSystem(particleSystem)
        container.addChildNode(sparkle)

        container.castsShadow = true
        return container
    }

    // MARK: - Switches

    func setupSwitches() {
        guard let scene = scene else { return }

        for (index, sw) in world.switches.enumerated() {
            let switchNode = createSwitchNode(isOpen: sw.isOpen)
            let pos = worldPosition(sw.x, sw.z, tileHeight + 0.05)
            switchNode.position = pos
            switchNode.name = "switch_\(index)"
            scene.rootNode.addChildNode(switchNode)
            switchNodes["switch_\(index)"] = switchNode
        }
    }

    private func createSwitchNode(isOpen: Bool) -> SCNNode {
        let container = SCNNode()

        // Base
        let base = SCNCylinder(radius: 0.25, height: 0.08)
        let baseMat = SCNMaterial()
        baseMat.diffuse.contents = NSColor(red: 0.35, green: 0.35, blue: 0.4, alpha: 1.0)
        baseMat.metalness.contents = 0.6
        baseMat.roughness.contents = 0.4
        base.materials = [baseMat]

        let baseNode = SCNNode(geometry: base)
        baseNode.position.y = 0.04
        container.addChildNode(baseNode)

        // Lever
        let lever = SCNBox(width: 0.08, height: 0.15, length: 0.04, chamferRadius: 0.01)
        let leverMat = SCNMaterial()
        leverMat.diffuse.contents = isOpen ?
            NSColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0) :
            NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
        lever.materials = [leverMat]

        let leverNode = SCNNode(geometry: lever)
        leverNode.name = "lever"
        leverNode.position = SCNVector3(0.1, 0.15, 0)
        container.addChildNode(leverNode)

        // Switch knob
        let knob = SCNSphere(radius: 0.1)
        let knobMat = SCNMaterial()
        knobMat.diffuse.contents = isOpen ?
            NSColor(red: 0.2, green: 0.9, blue: 0.3, alpha: 1.0) :
            NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
        knobMat.emission.contents = isOpen ?
            NSColor(red: 0.1, green: 0.4, blue: 0.1, alpha: 1.0) :
            NSColor.clear
        knobMat.lightingModel = .physicallyBased
        knobMat.metalness.contents = 0.5
        knobMat.roughness.contents = 0.3
        knob.materials = [knobMat]

        let knobNode = SCNNode(geometry: knob)
        knobNode.name = "knob"
        knobNode.position.y = 0.08
        container.addChildNode(knobNode)

        container.castsShadow = true
        return container
    }

    // MARK: - Resource Objects (Trees, Rocks, Build Sites)

    func setupHarvestableTree(at x: Int, z: Int, id: String) {
        guard let scene = scene else { return }

        let tree = createHarvestableTree()
        let pos = worldPosition(x, z, tileHeight)
        tree.position = pos
        tree.name = "harvestTree_\(id)"
        scene.rootNode.addChildNode(tree)
        harvestableTreeNodes[id] = tree
    }

    func setupHarvestableRock(at x: Int, z: Int, id: String) {
        guard let scene = scene else { return }

        let rock = createHarvestableRock()
        let pos = worldPosition(x, z, tileHeight)
        rock.position = pos
        rock.name = "harvestRock_\(id)"
        scene.rootNode.addChildNode(rock)
        harvestableRockNodes[id] = rock
    }

    func setupBuildSite(at x: Int, z: Int, id: String, type: StructureType) {
        guard let scene = scene else { return }

        let site = createBuildSiteMarker(type: type)
        let pos = worldPosition(x, z, tileHeight + 0.01)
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

    func animateTreeFall(at x: Int, z: Int) async {
        // 나무 찾기
        let key = harvestableTreeNodes.first { $0.value.position.x == worldPosition(x, z, 0).x }?.key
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

    func animateRockBreak(at x: Int, z: Int) async {
        let key = harvestableRockNodes.first { $0.value.position.x == worldPosition(x, z, 0).x }?.key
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

    func animateBuild(at x: Int, z: Int, progress: Int, characterNode: SCNNode) async {
        guard let scene = scene else { return }

        // 건설 진행 애니메이션
        let key = buildSiteNodes.first { $0.value.position.x == worldPosition(x, z, 0).x }?.key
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
            characterNode.runAction(SCNAction.sequence([SCNAction.repeat(hammer, count: 2), wait])) {
                buildEffect.removeFromParentNode()
                continuation.resume()
            }
        }
    }

    func animateBuildComplete(at x: Int, z: Int, type: StructureType) async {
        guard let scene = scene else { return }

        let key = buildSiteNodes.first { $0.value.position.x == worldPosition(x, z, 0).x }?.key
        guard let siteKey = key, let site = buildSiteNodes[siteKey] else { return }

        // 건설 지점 제거
        site.removeFromParentNode()
        buildSiteNodes.removeValue(forKey: siteKey)

        // 완성된 건물 생성
        let structure = createCompletedStructure(type: type)
        structure.position = worldPosition(x, z, tileHeight)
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

    // MARK: - Accessors

    func getGemNodes() -> [String: SCNNode] {
        return gemNodes
    }

    func getSwitchNodes() -> [String: SCNNode] {
        return switchNodes
    }
}
