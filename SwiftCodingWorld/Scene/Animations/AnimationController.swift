import SceneKit
import AppKit

/// 캐릭터 애니메이션 및 말풍선 관리
@MainActor
class AnimationController {

    // MARK: - Dependencies

    private weak var characterNode: SCNNode?
    private var speechBubbleNode: SCNNode?
    private let gemNodes: [String: SCNNode]
    private let switchNodes: [String: SCNNode]
    private let world: WorldModel
    private let tileHeight: Float
    private let worldPosition: (Int, Int, Float) -> SCNVector3

    // MARK: - Initialization

    init(
        characterNode: SCNNode,
        gemNodes: [String: SCNNode],
        switchNodes: [String: SCNNode],
        world: WorldModel,
        tileHeight: Float,
        worldPosition: @escaping (Int, Int, Float) -> SCNVector3
    ) {
        self.characterNode = characterNode
        self.gemNodes = gemNodes
        self.switchNodes = switchNodes
        self.world = world
        self.tileHeight = tileHeight
        self.worldPosition = worldPosition

        setupSpeechBubble()
    }

    // MARK: - Character Animations

    func resetCharacterPosition() {
        guard let characterNode = characterNode else { return }

        let pos = worldPosition(world.startX, world.startZ, tileHeight + 0.22)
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
        for (_, node) in gemNodes {
            node.isHidden = false
            node.opacity = 1.0
        }

        // Reset switches
        for (_, node) in switchNodes {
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

    func animateMove(toX x: Int, toZ z: Int) async {
        guard let characterNode = characterNode else { return }

        let targetPos = worldPosition(x, z, tileHeight + 0.22)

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

            characterNode.runAction(group) { [weak self] in
                guard let self = self, let characterNode = self.characterNode else {
                    continuation.resume()
                    return
                }

                // Restart idle
                let bounce = SCNAction.sequence([
                    SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
                    SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
                ])
                bounce.timingMode = .easeInEaseOut
                characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
                continuation.resume()
            }
        }
    }

    func animateTurn(to direction: Direction) async {
        guard let characterNode = characterNode else { return }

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

    func animateBump(direction: Direction) async {
        guard let characterNode = characterNode else { return }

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

    // MARK: - Speech Bubble

    private func setupSpeechBubble() {
        guard let characterNode = characterNode else { return }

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
        textGeometry.font = NSFont.systemFont(ofSize: 0.1, weight: .black)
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

    func showSpeechBubble(text: String) {
        guard let characterNode = characterNode else { return }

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

    func hideSpeechBubble() {
        guard let bubble = speechBubbleNode else { return }

        // 사라지는 애니메이션
        let fadeOut = SCNAction.fadeOut(duration: 0.2)
        let scaleDown = SCNAction.scale(to: 0.8, duration: 0.2)

        bubble.runAction(SCNAction.group([fadeOut, scaleDown])) { [weak self] in
            self?.speechBubbleNode?.isHidden = true
        }
    }
}
