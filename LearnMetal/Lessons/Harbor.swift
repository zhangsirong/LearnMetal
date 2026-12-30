import AVFoundation
import simd

// 58 是单关试玩。59–70 随课号逐步加入能力，所有逻辑都在固定步长下运行。
final class Harbor {
    struct Particle {
        var point, drift: V2
        var life: Float
    }

    enum Event: Hashable { case bounce, collect }
    let id: Int
    let layouts: [[V2]]
    let effects: [Event: AVAudioPlayer]
    let dt: Float = 1 / 120, radius: Float = 0.023
    var level = 0, lives = 3, steps = 0
    var won = false, sound = false
    var lit = Set<Int>()
    var trail = [Particle]()
    var pilot: Float = 0.5, boost: Float = 0
    var ball = V2.zero, velocity = V2.zero, chip = V2.zero
    var centers: [V2] { layouts[level] }
    var width: Float { boost > 0 ? 0.19 : 0.115 }
    var finished: Bool { lives == 0 || won }

    init(_ id: Int) throws {
        self.id = id
        let json = try Data(contentsOf: resource("Orbits.json"))
        let coords = try JSONDecoder().decode([[[Float]]].self, from: json)
        guard coords.count == 2, coords.allSatisfy({ !$0.isEmpty }) else { throw LabError("关卡缺失") }
        layouts = try coords.map { level in
            try level.map { xy in
                guard xy.count == 2, (0.05...0.95).contains(xy[0]), (0.25...0.91).contains(xy[1]) else {
                    throw LabError("信标位置越界")
                }
                return V2(xy[0], xy[1])
            }
        }
        if id >= 68 {
            effects = try [.bounce: Self.effect(false), .collect: Self.effect(true)]
        } else {
            effects = [:]
        }
        load(0)
    }

    // 短促的撞击与拾取音。首次轻触才播放，保持系统音量和静音设置。
    static func effect(_ collect: Bool) throws -> AVAudioPlayer {
        let samples = collect ? 2800 : 1500
        let bytes = UInt32(samples * 2)
        let header: [UInt32] = [
            0x4646_4952, 36 + bytes, 0x4556_4157, 0x2074_6d66, 16, 0x0001_0001, 24000, 48000,
            0x0010_0002, 0x6174_6164, bytes,
        ]
        var data = header.withUnsafeBytes { Data($0) }
        for i in 0..<samples {
            let t = Float(i) / 24000
            let f: Float = collect ? 730 + 2100 * t : 390 - 2400 * t
            var value = Int16(10000 * exp(-45 * t) * sin(2 * Float.pi * f * t)).littleEndian
            withUnsafeBytes(of: &value) { data.append(contentsOf: $0) }
        }
        return try AVAudioPlayer(data: data)
    }

    func move(_ x: Float) { pilot = min(1 - width, max(width, x)) }

    func serve() {
        pilot = 0.5
        ball = [0.43, 0.204]
        velocity = [0.21, 0.72]
        trail = []
    }

    func load(_ index: Int) {
        level = index
        lit = []
        boost = 0
        chip = id >= 67 ? [0.61, 0.52] : [0, -1]
        serve()
    }

    func tap() {
        if finished {
            lives = 3
            won = false
            load(0)
        } else if id == 61 {
            load(1 - level)
        } else if id >= 68 {
            sound.toggle()
            if !sound { for effect in effects.values { effect.stop() } }
        }
    }

    func advance(to seconds: Float) {
        let goal = Int(seconds * 120)
        if goal < steps {
            steps = 0
            lives = 3
            won = false
            load(0)
        }
        var events = Set<Event>()
        while steps < goal {
            events.formUnion(step())
            steps += 1
        }
        if sound {
            for event in events {
                guard let player = effects[event] else { continue }
                player.currentTime = 0
                player.play()
            }
        }
    }

    // 63 只记录重叠，64 起修正穿透并反射速度。
    private func collide() -> Bool {
        if id == 63 { lit.removeAll() }
        for (i, c) in centers.enumerated() where !lit.contains(i) {
            let r = V2(0.042, 0.023)
            let delta = ball - simd_clamp(ball, c - r, c + r)
            let d = length(delta)
            if d > radius { continue }
            lit.insert(i)
            if id == 63 { continue }
            let n = d < 0.00001 ? V2(0, velocity.y > 0 ? -1 : 1) : delta / d
            ball += n * (radius - d)
            let approach = dot(velocity, n)
            if approach < 0 { velocity -= 2 * approach * n }
            if id >= 67 && chip.y < 0 && lit.count % 3 == 1 { chip = c }
            if lit.count == centers.count {
                if id == 70 && level == 0 { load(1) } else { won = true }
            }
            return true
        }
        return false
    }

    @discardableResult func step() -> Set<Event> {
        if finished || (59...61).contains(id) { return [] }
        var events = Set<Event>()
        ball += velocity * dt
        if ball.x < radius || ball.x > 1 - radius {
            ball.x = min(1 - radius, max(radius, ball.x))
            velocity.x *= -1
            events.insert(.bounce)
        }
        if ball.y > 1 - radius {
            ball.y = 1 - radius
            velocity.y *= -1
            events.insert(.bounce)
        }
        if (id == 58 || id >= 63) && collide() { events.insert(.bounce) }
        if id == 62 || id == 63 {
            if ball.y < radius {
                ball.y = radius
                velocity.y *= -1
            }
            return events
        }
        if velocity.y < 0 && (0.11...0.13).contains(ball.y) && abs(ball.x - pilot) <= width + radius / 2
        {
            let angle = min(1, max(-1, (ball.x - pilot) / width)) * 1.04
            velocity = V2(sin(angle), cos(angle)) * 0.76
            ball.y = 0.131
            events.insert(.bounce)
        }
        if ball.y < -radius {
            lives -= 1
            serve()
            return events
        }
        if id >= 67 {
            boost = max(0, boost - dt)
            if chip.y > 0 {
                chip.y -= 0.32 * dt
                if (0.08...0.13).contains(chip.y) && abs(chip.x - pilot) < width + 0.016 {
                    boost = 5
                    move(pilot)
                    chip.y = -1
                    events.insert(.collect)
                }
            }
        }
        if id >= 65 {
            for i in trail.indices {
                trail[i].life -= dt
                let drift = trail[i].drift
                trail[i].point += drift * dt
            }
            trail.removeAll { $0.life <= 0 }
            let a = Float(steps) * 1.7
            trail.append(Particle(point: ball, drift: V2(cos(a), sin(a)) * 0.12, life: 0.33))
        }
        return events
    }
}
