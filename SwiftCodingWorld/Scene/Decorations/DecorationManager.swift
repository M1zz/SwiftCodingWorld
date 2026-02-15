import SceneKit
import AppKit

/// 3D 씬의 모든 장식 요소 관리 (나무, 풀, 꽃, 바위 등)
class DecorationManager {

    // MARK: - Dependencies

    private weak var scene: SCNScene?
    private let world: WorldModel
    private let tileHeight: Float
    private let worldPosition: (Int, Int, Float) -> SCNVector3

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

    func setupAllDecorations() {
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

    // MARK: - Floating Islands

    private func setupFloatingIslands() {
        guard let scene = scene else { return }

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

    // MARK: - Trees

    private func setupTrees() {
        guard let scene = scene else { return }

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
        guard let scene = scene else { return }

        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }

                let grassCount = Int.random(in: 2...4)
                for _ in 0..<grassCount {
                    let grassBlade = createGrassBlade()

                    let offsetX = Float.random(in: -0.4...0.4)
                    let offsetZ = Float.random(in: -0.4...0.4)

                    var pos = worldPosition(x, z, tileHeight + 0.01)
                    pos.x += CGFloat(offsetX)
                    pos.z += CGFloat(offsetZ)
                    grassBlade.position = pos
                    grassBlade.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))

                    scene.rootNode.addChildNode(grassBlade)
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
        guard let scene = scene else { return }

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

                    var pos = worldPosition(x, z, tileHeight + 0.02)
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

    // MARK: - Flowers

    private func setupFlowers() {
        guard let scene = scene else { return }

        let flowerColors: [NSColor] = [
            NSColor(red: 1.0, green: 0.4, blue: 0.5, alpha: 1.0),
            NSColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1.0),
            NSColor(red: 0.7, green: 0.4, blue: 0.9, alpha: 1.0),
            NSColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0),
            NSColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0),
        ]

        let edgePositions: [(Float, Float)] = [
            (-0.8, -0.8), (-0.5, -1.2), (-1.2, -0.5),
            (Float(world.width) + 0.8, -0.6), (Float(world.width) + 0.5, -1.0),
            (-0.7, Float(world.depth) + 0.7), (-1.0, Float(world.depth) + 0.4),
            (Float(world.width) + 0.6, Float(world.depth) + 0.6),
        ]

        for (x, z) in edgePositions {
            for _ in 0..<Int.random(in: 3...6) {
                let flower = createFlower(color: flowerColors.randomElement()!)
                let offsetX = Float.random(in: -0.3...0.3)
                let offsetZ = Float.random(in: -0.3...0.3)
                flower.position = SCNVector3(x + offsetX, 0, z + offsetZ)
                flower.eulerAngles.y = CGFloat(Float.random(in: 0...Float.pi * 2))
                scene.rootNode.addChildNode(flower)
            }
        }

        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }

                if Float.random(in: 0...1) < 0.15 {
                    let flower = createFlower(color: flowerColors.randomElement()!)
                    let offsetX = Float.random(in: -0.35...0.35)
                    let offsetZ = Float.random(in: -0.35...0.35)
                    var pos = worldPosition(x, z, tileHeight + 0.01)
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

        let stem = SCNCylinder(radius: 0.008, height: CGFloat(Float.random(in: 0.08...0.15)))
        let stemMat = SCNMaterial()
        stemMat.diffuse.contents = NSColor(red: 0.3, green: 0.55, blue: 0.2, alpha: 1.0)
        stem.materials = [stemMat]
        let stemNode = SCNNode(geometry: stem)
        stemNode.position.y = stem.height / 2
        container.addChildNode(stemNode)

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

        let center = SCNSphere(radius: 0.015)
        let centerMat = SCNMaterial()
        centerMat.diffuse.contents = NSColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0)
        centerMat.emission.contents = NSColor(red: 0.5, green: 0.45, blue: 0.1, alpha: 1.0)
        center.materials = [centerMat]
        let centerNode = SCNNode(geometry: center)
        centerNode.position.y = stem.height + 0.02
        container.addChildNode(centerNode)

        let sway = SCNAction.sequence([
            SCNAction.rotateBy(x: 0, y: 0, z: 0.1, duration: Double.random(in: 1.0...2.0)),
            SCNAction.rotateBy(x: 0, y: 0, z: -0.2, duration: Double.random(in: 2.0...3.0)),
            SCNAction.rotateBy(x: 0, y: 0, z: 0.1, duration: Double.random(in: 1.0...2.0)),
        ])
        container.runAction(SCNAction.repeatForever(sway))

        return container
    }

    // MARK: - Mushrooms

    private func setupMushrooms() {
        guard let scene = scene else { return }

        let mushroomPositions: [(Float, Float)] = [
            (-1.3, 0.3), (-0.8, Float(world.depth) + 0.3),
            (Float(world.width) + 0.8, 1.5), (Float(world.width) + 1.2, Float(world.depth) - 0.5),
            (-1.5, Float(world.depth) / 2 + 0.5),
        ]

        for (x, z) in mushroomPositions {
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

        let stem = SCNCylinder(radius: scale * 0.4, height: scale * 1.5)
        let stemMat = SCNMaterial()
        stemMat.diffuse.contents = NSColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        stem.materials = [stemMat]
        let stemNode = SCNNode(geometry: stem)
        stemNode.position.y = stem.height / 2
        container.addChildNode(stemNode)

        let cap = SCNSphere(radius: scale)
        cap.segmentCount = 16
        let capMat = SCNMaterial()

        let capColors: [NSColor] = [
            NSColor(red: 0.9, green: 0.2, blue: 0.15, alpha: 1.0),
            NSColor(red: 0.85, green: 0.6, blue: 0.2, alpha: 1.0),
            NSColor(red: 0.6, green: 0.3, blue: 0.5, alpha: 1.0),
            NSColor(red: 0.3, green: 0.65, blue: 0.5, alpha: 1.0),
        ]
        let selectedColor = capColors.randomElement()!
        capMat.diffuse.contents = selectedColor
        capMat.emission.contents = selectedColor.withAlphaComponent(0.15)
        cap.materials = [capMat]

        let capNode = SCNNode(geometry: cap)
        capNode.position.y = stem.height + scale * 0.3
        capNode.scale.y = 0.6
        container.addChildNode(capNode)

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

    // MARK: - Crystals

    private func setupCrystals() {
        guard let scene = scene else { return }

        let crystalPositions: [(Float, Float, NSColor)] = [
            (-1.8, -1.0, NSColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 0.8)),
            (Float(world.width) + 1.5, -1.5, NSColor(red: 0.9, green: 0.4, blue: 0.9, alpha: 0.8)),
            (-1.5, Float(world.depth) + 1.2, NSColor(red: 0.4, green: 1.0, blue: 0.5, alpha: 0.8)),
            (Float(world.width) + 1.8, Float(world.depth) / 2, NSColor(red: 1.0, green: 0.7, blue: 0.3, alpha: 0.8)),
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

    // MARK: - Water Plants

    private func setupWaterPlants() {
        guard let scene = scene else { return }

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

        if Float.random(in: 0...1) < 0.5 {
            let flower = SCNNode()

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

    // MARK: - Ancient Runes

    private func setupAncientRunes() {
        guard let scene = scene else { return }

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

        let circle = SCNCylinder(radius: 0.3, height: 0.005)
        let circleMat = SCNMaterial()
        circleMat.diffuse.contents = NSColor.clear
        circleMat.emission.contents = NSColor(red: 0.3, green: 0.8, blue: 0.9, alpha: 0.4)
        circleMat.transparency = 0.6
        circleMat.isDoubleSided = true

        circleMat.shaderModifiers = [
            .surface: """
                float2 uv = _surface.diffuseTexcoord * 2.0 - 1.0;
                float time = scn_frame.time;

                float dist = length(uv);
                float angle = atan2(uv.y, uv.x);

                float rings = smoothstep(0.02, 0.0, abs(fract(dist * 4.0) - 0.5) - 0.45);
                rings += smoothstep(0.02, 0.0, abs(dist - 0.9) - 0.02);
                rings += smoothstep(0.02, 0.0, abs(dist - 0.6) - 0.02);

                float symbols = 0.0;
                for (int i = 0; i < 6; i++) {
                    float a = float(i) * 3.14159 / 3.0 + time * 0.3;
                    float2 dir = float2(cos(a), sin(a));
                    float line = smoothstep(0.03, 0.0, abs(dot(uv, float2(-dir.y, dir.x))));
                    line *= step(0.2, dist) * step(dist, 0.85);
                    symbols += line * 0.3;
                }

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

    // MARK: - Particles

    private func setupParticles() {
        guard let scene = scene else { return }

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
        particle.particleVelocity = 0
        particle.particleVelocityVariation = 0
        particle.blendMode = .additive
        particle.isAffectedByGravity = false
        particle.particleImage = createSparkleImage()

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
}
