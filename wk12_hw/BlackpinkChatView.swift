//
//  BlackpinkChatView.swift
//  wk12_hw
//
//  Created by Biu on 2026/5/18.
//

import SwiftUI

struct RoséChatView: View {
    @StateObject private var viewModel = RoséChatViewModel()
    @State private var inputText = ""
    @FocusState private var isTextFieldFocused: Bool
    
    // 重新調配：Rosé 專屬極致美感配色（黑、粉、金、白）
    let bpBlack = Color(red: 0.06, green: 0.06, blue: 0.08)       // 夜幕黑
    let bpDarkGray = Color(red: 0.13, green: 0.13, blue: 0.16)    // 經典暗灰
    let bpPink = Color(red: 0.98, green: 0.44, blue: 0.65)        // 應援粉
    let roseGold = Color(red: 0.95, green: 0.80, blue: 0.60)      // Rosé 奢華香檳金（代表金髮與優雅）
    
    // 專屬漸層：香檳金到搖滾粉
    var roseGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [roseGold, bpPink]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                bpBlack.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 1. 聊天區域
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.messages) { message in
                                    RoséMessageBubble(message: message, bpPink: bpPink, bpDarkGray: bpDarkGray, roseGradient: roseGradient)
                                        .id(message.id)
                                }
                                
                                if viewModel.isSending {
                                    HStack(spacing: 8) {
                                        Text("✨ 正在打字...")
                                            .font(.footnote)
                                            .foregroundColor(roseGold.opacity(0.8))
                                            .italic()
                                        ProgressView()
                                            .tint(roseGold)
                                            .scaleEffect(0.8)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 20)
                                    .id("loadingIndicator")
                                }
                            }
                            .padding(.vertical, 20)
                        }
                        .onChange(of: viewModel.messages.count) { _ in
                            withAnimation {
                                if let lastId = viewModel.messages.last?.id {
                                    proxy.scrollTo(lastId, anchor: .bottom)
                                }
                            }
                        }
                    }
                    
                    // 2. 輸入框
                    inputFieldArea
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Text("♥")
                        Text("ROSÉ ZONE")
                            .font(.system(.headline, design: .serif)) // 用 Serif 字體更有法式優雅感
                            .tracking(3)
                            .foregroundColor(.white)
                        Text("♥")
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var inputFieldArea: some View {
        VStack(spacing: 0) {
            Divider()
                .background(roseGold.opacity(0.3))
            
            HStack(spacing: 12) {
                TextField("聊聊 ROSÉ ...", text: $inputText, axis: .vertical)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(bpDarkGray)
                    .foregroundColor(.white)
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(roseGold.opacity(0.2), lineWidth: 1)
                    )
                    .lineLimit(1...4)
                    .focused($isTextFieldFocused)
                
                Button(action: {
                    let textToSend = inputText
                    inputText = ""
                    isTextFieldFocused = false
                    Task {
                        await viewModel.sendMessage(text: textToSend)
                    }
                }) {
                    //  修改後：
                    Image(systemName: "anthurium.fill")
                        .font(.system(size: 18, weight: .bold))
                    
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?
                            AnyView(Color.gray.opacity(0.2)) : AnyView(roseGradient)
                        )
                        .clipShape(Circle())
                        .shadow(color: inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .clear : bpPink.opacity(0.4), radius: 6, x: 0, y: 3)
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isSending)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(bpBlack)
        }
    }
}

// 玫瑰專屬對話泡泡
struct RoséMessageBubble: View {
    let message: ChatMessage
    let bpPink: Color
    let bpDarkGray: Color
    let roseGradient: LinearGradient
    
    var body: some View {
        HStack {
            if message.role == .user {
                Spacer()
                // 使用者訊息：金粉時尚漸層
                Text(message.content)
                    .font(.system(size: 16))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(roseGradient)
                    .foregroundColor(.black) // 在亮色漸層上用黑色字體更清晰、更有高級感
                    .font(.system(size: 16, weight: .medium))
                    .cornerRadius(20, corners: [.topLeft, .topRight, .bottomLeft])
                    .padding(.trailing, 16)
                    .padding(.leading, 50)
            } else {
                // 機器人訊息
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .font(.system(size: 16))
                        .lineSpacing(4)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(bpDarkGray)
                        .foregroundColor(.white) // AI 回覆使用純白文字
                        .cornerRadius(20, corners: [.topLeft, .topRight, .bottomRight])
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(bpPink.opacity(0.25), lineWidth: 1)
                        )
                }
                .padding(.leading, 16)
                .padding(.trailing, 50)
                Spacer()
            }
        }
    }
}

// 輔助圓角工具（保持相同，維持相容性）
struct RoséRoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoséRoundedCorner(radius: radius, corners: corners))
    }
}
