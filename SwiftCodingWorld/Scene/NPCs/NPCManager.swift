import SceneKit
import AppKit

/// NPC 3D 렌더링 및 관리
@MainActor
class NPCManager {

    // MARK: - Dependencies

    private weak var scene: SCNScene?
    private let world: WorldModel
    private let tileHeight: Float
    private let worldPosition: (Int, Int, Float) -> SCNVector3

    // MARK: - NPC Storage

    private var npcNodes: [String: SCNNode] = [:]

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

    func setupNPCs() {
        guard let scene = scene else { return }

        for npcInstance in world.npcInstances {
            // StorySystem에서 NPC 데이터 가져오기
            guard let npc = StoryManager.shared.npcs.first(where: { $0.id == npcInstance.npcId }) else {
                continue
            }

            let npcNode = createNPCNode(npc: npc)
            let pos = worldPosition(npcInstance.x, npcInstance.z, tileHeight + 0.25)
            npcNode.position = pos
            npcNode.name = "npc_\(npcInstance.id)"
            scene.rootNode.addChildNode(npcNode)
            npcNodes[npcInstance.id.uuidString] = npcNode

            // Idle 바운싱 애니메이션
            let bounce = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.04, z: 0, duration: 0.8),
                SCNAction.moveBy(x: 0, y: -0.04, z: 0, duration: 0.8),
            ])
            bounce.timingMode = .easeInEaseOut
            npcNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
        }
    }

    // MARK: - NPC 3D Model Creation

    private func createNPCNode(npc: NPC) -> SCNNode {
        let container = SCNNode()

        // NPC별 고유 색상 (id 해시 기반)
        let color = npcColor(for: npc.id)

        // 바디 (간소화된 캐릭터)
        let body = SCNBox(width: 0.24, height: 0.28, length: 0.20, chamferRadius: 0.08)
        let bodyMat = SCNMaterial()
        bodyMat.diffuse.contents = color
        bodyMat.roughness.contents = 0.6
        bodyMat.lightingModel = .physicallyBased
        body.materials = [bodyMat]

        let bodyNode = SCNNode(geometry: body)
        bodyNode.position.y = 0
        bodyNode.castsShadow = true
        container.addChildNode(bodyNode)

        // 얼굴 (이모지 텍스처)
        let faceGeometry = createEmojiTexture(emoji: npc.emoji)
        let faceNode = SCNNode(geometry: faceGeometry)
        faceNode.position = SCNVector3(0, 0.05, -0.105)
        container.addChildNode(faceNode)

        // 베이스 (그림자 효과용)
        let base = SCNCylinder(radius: 0.18, height: 0.02)
        let baseMat = SCNMaterial()
        baseMat.diffuse.contents = NSColor(white: 0.3, alpha: 0.4)
        baseMat.transparency = 0.6
        base.materials = [baseMat]
        let baseNode = SCNNode(geometry: base)
        baseNode.position.y = -0.16
        container.addChildNode(baseNode)

        // 퀘스트 인디케이터 (있다면)
        if let indicator = createQuestIndicator(for: npc) {
            indicator.position.y = 0.35
            container.addChildNode(indicator)
        }

        return container
    }

    // MARK: - Helper: NPC별 색상

    private func npcColor(for npcId: String) -> NSColor {
        // NPC ID에 따라 고유한 색상 할당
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

    // MARK: - Helper: 이모지 텍스처

    private func createEmojiTexture(emoji: String) -> SCNPlane {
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

    // MARK: - Quest Indicator

    private func createQuestIndicator(for npc: NPC) -> SCNNode? {
        // 퀘스트 상태 확인
        let quest = StoryManager.shared.getQuestByNPC(npc.id)

        guard quest != nil else { return nil }

        // 느낌표 또는 물음표 표시
        let isActive = StoryManager.shared.activeQuests.contains(quest!.id)
        let symbol = isActive ? "?" : "!"  // !: 새 퀘스트, ?: 진행 중

        let textGeometry = SCNText(string: symbol, extrusionDepth: 0.02)
        textGeometry.font = NSFont.boldSystemFont(ofSize: 0.2)
        let textMat = SCNMaterial()
        textMat.diffuse.contents = isActive ? NSColor.cyan : NSColor.yellow
        textMat.emission.contents = isActive ?
            NSColor(red: 0.3, green: 0.8, blue: 0.8, alpha: 0.5) :
            NSColor(red: 0.8, green: 0.8, blue: 0.3, alpha: 0.5)
        textGeometry.materials = [textMat]

        let textNode = SCNNode(geometry: textGeometry)
        textNode.position = SCNVector3(-0.05, 0, 0)
        textNode.name = "questIndicator"

        // 회전 애니메이션
        let rotate = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 2.0)
        textNode.runAction(SCNAction.repeatForever(rotate))

        // 상하 바운스
        let bounce = SCNAction.sequence([
            SCNAction.moveBy(x: 0, y: 0.05, z: 0, duration: 0.5),
            SCNAction.moveBy(x: 0, y: -0.05, z: 0, duration: 0.5),
        ])
        textNode.runAction(SCNAction.repeatForever(bounce))

        return textNode
    }

    // MARK: - Update Quest Indicators

    func updateQuestIndicators() {
        guard let scene = scene else { return }

        for npcInstance in world.npcInstances {
            guard let npcNode = npcNodes[npcInstance.id.uuidString],
                  let npc = StoryManager.shared.npcs.first(where: { $0.id == npcInstance.npcId }) else {
                continue
            }

            // 기존 인디케이터 제거
            npcNode.childNode(withName: "questIndicator", recursively: true)?.removeFromParentNode()

            // 새로운 인디케이터 생성
            if let indicator = createQuestIndicator(for: npc) {
                indicator.position.y = 0.35
                npcNode.addChildNode(indicator)
            }
        }
    }

    // MARK: - Accessors

    func getNPCNodes() -> [String: SCNNode] {
        return npcNodes
    }
}
