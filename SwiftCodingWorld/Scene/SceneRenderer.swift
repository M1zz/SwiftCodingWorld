import SceneKit
import AppKit

/// 씬 렌더링 설정 (하늘, 카메라, 조명 등)
class SceneRenderer {

    // MARK: - Dependencies

    private weak var scene: SCNScene?
    private let world: WorldModel

    // MARK: - Initialization

    init(scene: SCNScene, world: WorldModel) {
        self.scene = scene
        self.world = world
    }

    // MARK: - Public Setup Methods

    func setupSceneEnvironment() {
        setupSkyGradient()
        setupFog()
        setupCamera()
        setupLighting()
    }

    // MARK: - Sky (CodeRuins)

    private func setupSkyGradient() {
        guard let scene = scene else { return }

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

    // MARK: - Fog

    private func setupFog() {
        guard let scene = scene else { return }

        // 안개 - 신비로운 분위기
        scene.fogStartDistance = 10
        scene.fogEndDistance = 25
        scene.fogColor = NSColor(red: 0.4, green: 0.5, blue: 0.55, alpha: 1.0)
        scene.fogDensityExponent = 1.5
    }

    // MARK: - Camera

    private func setupCamera() {
        guard let scene = scene else { return }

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
        guard let scene = scene else { return }

        // 1. 주 광원 (태양광 - 새벽 느낌)
        let mainLight = SCNLight()
        mainLight.type = .directional
        mainLight.color = NSColor(red: 1.0, green: 0.95, blue: 0.85, alpha: 1.0)
        mainLight.intensity = 1200
        mainLight.castsShadow = true
        mainLight.shadowColor = NSColor(white: 0.0, alpha: 0.6)
        mainLight.shadowRadius = 3.0
        mainLight.shadowSampleCount = 16
        mainLight.shadowMapSize = CGSize(width: 2048, height: 2048)
        mainLight.shadowMode = .deferred

        let mainLightNode = SCNNode()
        mainLightNode.light = mainLight
        mainLightNode.position = SCNVector3(5, 12, 3)
        mainLightNode.look(at: SCNVector3(Float(world.width) / 2, 0, Float(world.depth) / 2))
        scene.rootNode.addChildNode(mainLightNode)

        // 2. 환경광 (은은한 파란빛 - 하늘 반사)
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = NSColor(red: 0.4, green: 0.5, blue: 0.6, alpha: 1.0)
        ambientLight.intensity = 250

        let ambientNode = SCNNode()
        ambientNode.light = ambientLight
        scene.rootNode.addChildNode(ambientNode)

        // 3. 보조광 (림 라이트 - 윤곽 강조)
        let rimLight = SCNLight()
        rimLight.type = .omni
        rimLight.color = NSColor(red: 0.9, green: 0.85, blue: 1.0, alpha: 1.0)
        rimLight.intensity = 400

        let rimLightNode = SCNNode()
        rimLightNode.light = rimLight
        rimLightNode.position = SCNVector3(-4, 8, -4)
        scene.rootNode.addChildNode(rimLightNode)

        // 4. 신비로운 분위기를 위한 추가 조명들
        let mysticalPositions: [(x: Float, y: Float, z: Float, color: NSColor)] = [
            // 청록색 빛 (고대 마법 느낌)
            (Float(world.width) + 2, 4, Float(world.depth) / 2,
             NSColor(red: 0.2, green: 0.8, blue: 0.9, alpha: 1.0)),
            // 금빛 (유적의 보물)
            (Float(world.width) / 2, 6, -2,
             NSColor(red: 1.0, green: 0.85, blue: 0.5, alpha: 1.0)),
            // 보라빛 (신비로운 기운)
            (-2, 5, Float(world.depth) + 1,
             NSColor(red: 0.7, green: 0.4, blue: 0.9, alpha: 1.0)),
        ]

        for (x, y, z, color) in mysticalPositions {
            let mysticalLight = SCNLight()
            mysticalLight.type = .omni
            mysticalLight.color = color
            mysticalLight.intensity = 150
            mysticalLight.attenuationStartDistance = 5
            mysticalLight.attenuationEndDistance = 15

            let mysticalNode = SCNNode()
            mysticalNode.light = mysticalLight
            mysticalNode.position = SCNVector3(x, y, z)
            scene.rootNode.addChildNode(mysticalNode)
        }
    }
}
