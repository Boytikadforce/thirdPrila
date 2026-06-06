// This file is gitignored (**/Secrets.swift). Fill with real values to enable
// the live AI pundit proxy. Until then the app runs fully offline via StubLLMClient.
import Foundation

enum Secrets {
    static let workerBaseURL = "https://winter-resonance-bac4.harley-6.workers.dev"
    static let workerClientSecret = "sadhiaushduhasuhsiadufhiydfiwar7ry2dfkjadsfuhy37y42yruwhsfuhs"
}

/// Picks the live Groq client when secrets are configured, else the offline stub.
func makeLLMClient() -> LLMClient {
    guard
        Secrets.workerBaseURL.hasPrefix("https://"),
        !Secrets.workerBaseURL.contains("YOUR_SUBDOMAIN")
    else { return StubLLMClient() }
    return GroqLLMClient(baseURL: Secrets.workerBaseURL, clientSecret: Secrets.workerClientSecret)
}
