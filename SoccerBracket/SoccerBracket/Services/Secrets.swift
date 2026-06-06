// This file is gitignored (**/Secrets.swift). Fill with real values to enable
// the live AI pundit proxy. Until then the app runs fully offline via StubLLMClient.
import Foundation

enum Secrets {
    static let workerBaseURL = "https://soccer-bracket-proxy.YOUR_SUBDOMAIN.workers.dev"
    static let workerClientSecret = "YOUR_SECRET_HERE"
}

/// Picks the live Groq client when secrets are configured, else the offline stub.
func makeLLMClient() -> LLMClient {
    guard
        Secrets.workerBaseURL.hasPrefix("https://"),
        !Secrets.workerBaseURL.contains("YOUR_SUBDOMAIN")
    else { return StubLLMClient() }
    return GroqLLMClient(baseURL: Secrets.workerBaseURL, clientSecret: Secrets.workerClientSecret)
}
