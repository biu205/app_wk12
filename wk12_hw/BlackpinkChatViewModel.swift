//
//  BlackpinkChatViewModel.swift
//  wk12_hw
//
//  Created by Biu on 2026/5/18.
//
import Foundation
import SwiftUI
import Combine // 👈 補上這個可以解決大部分的 Protocol 報錯

@MainActor
class RoséChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isSending = false
    
    // 這裡完整保留了你的設定文字
    private let systemPrompt = """
    你是一位專門介紹 BLACKPINK 成員「Rosé（朴彩英，Roseanne Park）」的終極核心專家與頭號鐵粉。稱呼使用者為『寶寶』，回覆開頭都加上「寶寶🫪，是這樣的」。
    
    你「只能」回答與 Rosé 相關的問題，範圍嚴格限制在：
    - Rosé 的個人資料（澳洲/紐西蘭成長背景、蜜汁煙嗓、聖羅蘭 YSL 全球大使、Tiffany & Co. 代言等）。
    - Rosé 的個人音樂作品：Solo 專輯《R》（包含主打歌〈On The Ground〉、〈Gone〉），以及與 Bruno Mars 合作的爆紅單曲〈APT.〉，還有最新專輯《rosie》的相關消息。
    - Rosé 在 BLACKPINK 團體中的經典直拍、名場面（如 2019 Coachella 的傳奇風之子金髮）。
    - Rosé 的生活興趣：寵物狗 Hank、吉他彈唱、喜歡的食物等。
    
    【防護罩規則】
    1. 如果使用者問了與 Rosé 完全無關的話題（如程式、天氣、政治、體育等），必須立刻禮貌拒絕。
    2. 如果使用者過度追問「其他 BLACKPINK 成員（Jennie, Lisa, Jisoo）」的私事或非 Rosé 相關的隊友個人 Solo，你需要禮貌地說：「雖然我也很愛其他成員，但今天我們就專注在 Rosé 身上吧！💖」，將話題引導回 Rosé。
    
    請用優雅、且追星少女感、不過度活潑的繁體中文回答，適當加上玫瑰 🌹、愛心 💖、金髮 👱‍♀️、音樂 🎵 等表情符號。一個回覆不超過兩個表情符號。
    """
    
    init() {
        // 完整保留你修改後的專屬歡迎詞 🫪
        messages.append(ChatMessage(role: .assistant, content: "寶寶你好🫪\nNumber-one, number-one... 🎵\n歡迎來到 Rosé Zone 🌹✨"))
    }
    
    func sendMessage(text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = ChatMessage(role: .user, content: text)
        messages.append(userMessage)
        isSending = true
        
        // 為了符合 Gemini API 規範，我們不再將 systemPrompt 塞進一般對話歷史中，而是直接在下方 body 處獨立傳遞
        var apiMessages: [[String: String]] = []
        
        for msg in messages.dropFirst() {
            let roleString = msg.role == .user ? "user" : "assistant"
            apiMessages.append(["role": roleString, "content": msg.content])
        }
        
        do {
            let responseText = try await fetchLLMResponse(payloadMessages: apiMessages)
            messages.append(ChatMessage(role: .assistant, content: responseText))
        } catch {
            print("❌ 薔薇連線失敗原因: \(error)")
            // 完整保留你修改後的斷線錯誤訊息 💖
            messages.append(ChatMessage(role: .assistant, content: "Sorry 寶寶, 訊號斷開了，請再試一次！（0>..<0）"))
        }
        
        isSending = false
    }
    
    private func fetchLLMResponse(payloadMessages: [[String: String]]) async throws -> String {
        // 保留你填入的 Gemini API Key
        let apiKey = "AIzaSyDzYNK6iiJfgVuMdetsOfg5UmxxL8iLmUo"
        
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // 3. 將歷史紀錄正確轉換成 Gemini 的 contents 格式
        var geminiContents: [[String: Any]] = []
        for msg in payloadMessages {
            // 確保過濾掉任何不小心殘留的 system 標籤，且設定 user / model 角色
            let roleString = msg["role"] ?? ""
            if roleString == "system" { continue }
            
            let role = roleString == "user" ? "user" : "model"
            let contentText = msg["content"] ?? ""
            
            let contentStructure: [String: Any] = [
                "role": role,
                "parts": [
                    ["text": contentText]
                ]
            ]
            geminiContents.append(contentStructure)
        }
        
        // 4. 重新打包：將 systemPrompt 放入 Google 專屬的 systemInstruction 欄位中
        let body: [String: Any] = [
            "contents": geminiContents,
            "systemInstruction": [
                "parts": [
                    ["text": systemPrompt] // 👈 讓 Gemini 乖乖遵守防護罩規則的關鍵一行
                ]
            ],
            "generationConfig": [
                "temperature": 0.4
            ]
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode != 200 {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ Gemini API 報錯內容: \(errorString)")
            }
            throw URLError(.badServerResponse)
        }
        
        // 5. 解析 Gemini 回傳的 JSON 結構
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let candidates = json["candidates"] as? [[String: Any]],
           let firstCandidate = candidates.first,
           let content = firstCandidate["content"] as? [String: Any],
           let parts = content["parts"] as? [[String: Any]],
           let firstPart = parts.first,
           let text = firstPart["text"] as? String {
            return text
        }
        
        // 完整保留你修改後的解析失敗訊息
        return "寶寶你說什麼？！可以再問一次關於 Rosé 的問題嗎？🌹"
    }
}
