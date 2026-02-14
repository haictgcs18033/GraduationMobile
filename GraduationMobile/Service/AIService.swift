//
//  AIService.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/12/17.
//

import Foundation

class AIService{
    private let apiKey = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""
    func sendMessage(
          message: String
//          chatHistory: [[String: String]] = []
    ) async throws -> String {
        
        //          let url = URL(string: "https://api.cohere.ai/v1/chat")!
        
        //          let body: [String: Any] = [
        //              "model": "command-a-03-2025",
        //              "message": message.trimmingCharacters(in: .whitespacesAndNewlines),
        ////              "chat_history": chatHistory
        //          ]
        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent")!
        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        [
                            "text": message.trimmingCharacters(in: .whitespacesAndNewlines)
                        ]
                    ]
                ]
            ]
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        //          request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let jsonString = String(data: data, encoding: .utf8) {
            print("RAW RESPONSE: \(jsonString)")
        } else {
            print("Cannot convert data to string")
        }
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        //          return json?["text"] as? String ?? "No response"
        if let candidates = json?["candidates"] as? [[String: Any]],
           let content = candidates.first?["content"] as? [String: Any],
           let parts = content["parts"] as? [[String: Any]],
           let text = parts.first?["text"] as? String {
            return text
        }

        return "No response"
    }
}
