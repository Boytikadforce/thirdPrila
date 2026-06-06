import Foundation

/// Deterministic RNG (SplitMix64). `SystemRandomNumberGenerator` cannot be
/// seeded, so the simulator uses this. One seed → one tournament, always —
/// the invariant behind the Daily Challenge and all unit tests.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    /// Uniform double in [0, 1).
    mutating func nextDouble() -> Double {
        Double(next() >> 11) * (1.0 / 9007199254740992.0)
    }

    /// Poisson sample via inversion — small lambdas only (goal counts).
    mutating func poisson(lambda: Double) -> Int {
        let l = exp(-lambda)
        var k = 0
        var p = 1.0
        repeat {
            k += 1
            p *= nextDouble()
        } while p > l && k < 12
        return k - 1
    }

    /// Bernoulli trial.
    mutating func chance(_ p: Double) -> Bool { nextDouble() < p }
}
