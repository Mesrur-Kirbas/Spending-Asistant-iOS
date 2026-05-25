import SwiftUI

struct ChatView: View {
    @Environment(\.themePalette) private var p
    @FocusState private var isInputFocused: Bool

    private static let welcomeContent =
        "Merhaba! Ben harcama asistanınızım. Kayıtlı fişlerinize göre sorularınızı yanıtlayabilirim — örneğin en çok hangi kategoride harcadığınızı veya nasıl tasarruf edebileceğinizi sorabilirsiniz."

    @State private var messages: [ChatMessage] = [
        ChatMessage(role: "assistant", content: welcomeContent),
    ]
    @State private var input = ""
    @State private var loading = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Fişlerinize göre Groq (Llama 3.3) ile sohbet")
                    .font(.caption)
                    .foregroundStyle(p.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 8)

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(messages.enumerated()), id: \.offset) { index, msg in
                                bubble(msg, p: p)
                                    .id(index)
                            }
                            if loading {
                                HStack {
                                    Text("Düşünüyor…")
                                        .padding(12)
                                        .background(p.primarySoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                    Spacer()
                                }
                                .id("loading")
                            }
                        }
                        .padding()
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .simultaneousGesture(
                        TapGesture().onEnded { dismissKeyboard() }
                    )
                    .onChange(of: messages.count) { _, _ in
                        dismissKeyboard()
                        scrollToBottom(proxy: proxy)
                    }
                    .onChange(of: loading) { _, isLoading in
                        if isLoading {
                            dismissKeyboard()
                            scrollToBottom(proxy: proxy, anchor: "loading")
                        }
                    }
                }

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(p.destructive)
                        .padding(.horizontal)
                }

                HStack(spacing: 8) {
                    TextField("Harcamalarım hakkında sor…", text: $input, axis: .vertical)
                        .lineLimit(1...4)
                        .focused($isInputFocused)
                        .themedTextField()
                        .disabled(loading)
                        .submitLabel(.send)
                        .onSubmit {
                            Task { await send() }
                        }

                    Button("Gönder") {
                        Task { await send() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(width: 88)
                    .disabled(loading || input.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
                .background(p.surface)
                .overlay(Rectangle().frame(height: 1).foregroundStyle(p.border), alignment: .top)
            }
            .themedBackground()
            .navigationTitle("Asistan")
            .withAccountToolbar()
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Kapat") { dismissKeyboard() }
                }
            }
            .onTapGesture { dismissKeyboard() }
        }
    }

    @ViewBuilder
    private func bubble(_ msg: ChatMessage, p: AppTheme.Palette) -> some View {
        HStack {
            if msg.role == "user" { Spacer(minLength: 48) }
            Text(msg.content)
                .font(.subheadline)
                .foregroundStyle(msg.role == "user" ? .white : p.text)
                .padding(12)
                .background(msg.role == "user" ? p.primary : p.primarySoft)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            if msg.role != "user" { Spacer(minLength: 48) }
        }
    }

    private func dismissKeyboard() {
        isInputFocused = false
    }

    private func scrollToBottom(proxy: ScrollViewProxy, anchor: AnyHashable? = nil) {
        withAnimation(.easeOut(duration: 0.2)) {
            if let anchor {
                proxy.scrollTo(anchor, anchor: .bottom)
            } else if !messages.isEmpty {
                proxy.scrollTo(messages.count - 1, anchor: .bottom)
            }
        }
    }

    private func send() async {
        let text = input.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !loading else { return }

        dismissKeyboard()

        let userMsg = ChatMessage(role: "user", content: text)
        messages.append(userMsg)
        input = ""
        errorMessage = ""
        loading = true
        defer { loading = false }

        dismissKeyboard()

        let apiMessages = messages.filter { $0.content != Self.welcomeContent } + [userMsg]
        do {
            let response = try await APIClient.shared.chat(messages: apiMessages)
            messages.append(ChatMessage(role: "assistant", content: response.message))
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Yanıt alınamadı"
        }

        dismissKeyboard()
    }
}
