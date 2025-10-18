import SwiftUI

// GROQ API Response Models
struct GroqResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: Message
}

struct Message: Codable {
    let content: String
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
}

struct ChatbotView: View {
    @Environment(\.dismiss) var dismiss
    @State private var messages: [ChatMessage] = []
    @State private var newMessage: String = ""
    @State private var isLoading: Bool = false
    @State private var username: String = ""
    @State private var selectedModel: String = "llama-3.1-8b-instant"
    @State private var showModelPicker: Bool = false
    @State private var showImagePicker: Bool = false
    @State private var selectedImage: UIImage?
    @State private var showInlineSettingsPrompt: Bool = false
    @State private var presentSettingsSheet: Bool = false

    let availableModels = [
        "llama-3.1-8b-instant",
        "llama-3.3-70b-versatile",
        "meta-llama/llama-guard-4-12b",
        "openai/gpt-oss-120b",
        "openai/gpt-oss-20b",
        "whisper-large-v3",
        "whisper-large-v3-turbo"
    ]

    // Models that support image/file input
    let multimodalModels = [
        "llama-3.3-70b-versatile",
        "openai/gpt-oss-120b",
        "openai/gpt-oss-20b"
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Custom Navigation Bar
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 17))
                    }
                    .foregroundColor(.blue)
                }

                Spacer()

                VStack(spacing: 2) {
                    Text("Vibe Chat")
                        .font(.system(size: 17, weight: .semibold))

                    Button(action: {
                        showModelPicker.toggle()
                    }) {
                        HStack(spacing: 3) {
                            Text(getShortModelName(selectedModel))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Spacer()

                // Invisible button for balance
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
                .opacity(0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(uiColor: .systemBackground))

            Divider()
            
            if showInlineSettingsPrompt {
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("GROQ API key is missing or invalid.")
                        .foregroundColor(.primary)
                    Spacer()
                    Button("Open Settings") {
                        presentSettingsSheet = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(12)
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }

            // Chat messages
            ScrollViewReader { scrollView in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                        }

                        if isLoading {
                            HStack {
                                HStack(spacing: 8) {
                                    ProgressView()
                                        .tint(.secondary)
                                    Text("Thinking...")
                                        .font(.system(size: 15))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color(uiColor: .secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                                Spacer()
                            }
                            .id("loading")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .background(Color(uiColor: .systemGroupedBackground))
                .onChange(of: messages.count) { oldValue, newValue in
                    if let lastMessage = messages.last {
                        withAnimation {
                            scrollView.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: isLoading) { oldValue, newValue in
                    if isLoading {
                        withAnimation {
                            scrollView.scrollTo("loading", anchor: .bottom)
                        }
                    }
                }
            }

            // Message input
            VStack(spacing: 0) {
                Divider()

                // Image preview if selected
                if let selectedImage = selectedImage {
                    HStack {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                Button(action: {
                                    self.selectedImage = nil
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white)
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                }
                                .offset(x: 8, y: -8),
                                alignment: .topTrailing
                            )

                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                }

                HStack(spacing: 12) {
                    // Attach button - only show for multimodal models
                    if multimodalModels.contains(selectedModel) {
                        Button(action: {
                            showImagePicker = true
                        }) {
                            Image(systemName: "paperclip")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.blue)
                        }
                    }

                    HStack(spacing: 8) {
                        TextField("Message", text: $newMessage, axis: .vertical)
                            .font(.system(size: 17))
                            .lineLimit(1...6)
                            .disabled(isLoading)

                        if !newMessage.isEmpty {
                            Button(action: {
                                newMessage = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                                    .font(.system(size: 18))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    Button(action: sendMessage) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(newMessage.isEmpty || isLoading ? .secondary : .blue)
                    }
                    .disabled(newMessage.isEmpty || isLoading)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(uiColor: .systemBackground))
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            getUsernameAndSendWelcome()
        }
        .sheet(isPresented: $showModelPicker) {
            ModelPickerView(selectedModel: $selectedModel, models: availableModels)
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
        }
        .sheet(isPresented: $presentSettingsSheet) {
            SettingsView(apiKeyInput: .constant(""))
        }
    }

    private func getShortModelName(_ model: String) -> String {
        switch model {
        case "llama-3.1-8b-instant":
            return "Llama 3.1 8B"
        case "llama-3.3-70b-versatile":
            return "Llama 3.3 70B"
        case "meta-llama/llama-guard-4-12b":
            return "Llama Guard 4 12B"
        case "openai/gpt-oss-120b":
            return "GPT OSS 120B"
        case "openai/gpt-oss-20b":
            return "GPT OSS 20B"
        case "whisper-large-v3":
            return "Whisper Large V3"
        case "whisper-large-v3-turbo":
            return "Whisper V3 Turbo"
        default:
            return model
        }
    }

    private func getUsernameAndSendWelcome() {
        if let username = ProcessInfo.processInfo.environment["USER"] {
            self.username = username
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let welcomeMessage = "Hello \(username)! How can I help you today?"
                messages.append(ChatMessage(content: welcomeMessage, isUser: false))
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                messages.append(ChatMessage(content: "Hello! How can I help you today?", isUser: false))
            }
        }
    }

    private func sendMessage() {
        guard !newMessage.isEmpty || selectedImage != nil else { return }

        let userMessage = newMessage
        let imageToSend = selectedImage
        messages.append(ChatMessage(content: userMessage.isEmpty ? "[Image attached]" : userMessage, isUser: true))
        newMessage = ""
        selectedImage = nil
        isLoading = true

        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()

        Task {
            await fetchGroqResponse(for: userMessage, image: imageToSend)
        }
    }

    private func fetchGroqResponse(for message: String, image: UIImage? = nil) async {
        let systemMessage = "You are a helpful assistant talking to \(username). Be friendly and concise in your responses."

        var userContent: Any
        if let image = image, multimodalModels.contains(selectedModel) {
            var contentArray: [[String: Any]] = []
            if !message.isEmpty {
                contentArray.append(["type": "text", "text": message])
            }
            if let imageData = image.jpegData(compressionQuality: 0.8) {
                let base64String = imageData.base64EncodedString()
                contentArray.append([
                    "type": "image_url",
                    "image_url": [
                        "url": "data:image/jpeg;base64,\(base64String)"
                    ]
                ])
            }
            userContent = contentArray
        } else {
            userContent = message
        }

        let client = GroqClient()
        do {
            let data = try await client.sendChat(model: selectedModel, systemMessage: systemMessage, userContent: userContent)

            if let jsonString = String(data: data, encoding: .utf8) {
                print("Response JSON: \(jsonString)")
            }

            let decoder = JSONDecoder()
            do {
                let apiResponse = try decoder.decode(GroqResponse.self, from: data)
                if let content = apiResponse.choices.first?.message.content {
                    await MainActor.run {
                        messages.append(ChatMessage(content: content, isUser: false))
                        isLoading = false
                        showInlineSettingsPrompt = false
                    }
                } else {
                    await handleAPIError("No content in response")
                }
            } catch {
                // Fallback JSON parsing
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let choices = json["choices"] as? [[String: Any]],
                       let firstChoice = choices.first,
                       let message = firstChoice["message"] as? [String: Any],
                       let content = message["content"] as? String {
                        await MainActor.run {
                            messages.append(ChatMessage(content: content, isUser: false))
                            isLoading = false
                            showInlineSettingsPrompt = false
                        }
                    } else if let error = (try JSONSerialization.jsonObject(with: data) as? [String: Any])?["error"] as? [String: Any],
                              let errorMessage = error["message"] as? String {
                        await handleAPIError("API Error: \(errorMessage)")
                    } else {
                        await handleAPIError("Could not parse response structure")
                    }
                } catch {
                    await handleAPIError("JSON parsing failed: \(error.localizedDescription)")
                }
            }
        } catch let error as GroqError {
            switch error {
            case .missingAPIKey:
                await MainActor.run {
                    showInlineSettingsPrompt = true
                    isLoading = false
                    messages.append(ChatMessage(content: "GROQ API key is missing or invalid.", isUser: false))
                }
            case .httpStatus(let code):
                await handleAPIError("API Error (Status \(code))")
            case .invalidResponse:
                await handleAPIError("Invalid response from server")
            }
        } catch {
            await handleAPIError("Network request failed: \(error.localizedDescription)")
        }
    }

    private func handleAPIError(_ errorMessage: String) async {
        print("Error: \(errorMessage)")
        await MainActor.run {
            messages.append(ChatMessage(content: "Sorry, I encountered an error. Please try again.", isUser: false))
            isLoading = false
        }
    }
}

struct ModelPickerView: View {
    @Binding var selectedModel: String
    let models: [String]
    @Environment(\.dismiss) var dismiss

    let multimodalModels = [
        "llama-3.3-70b-versatile",
        "openai/gpt-oss-120b",
        "openai/gpt-oss-20b"
    ]

    var body: some View {
        NavigationView {
            List {
                ForEach(models, id: \.self) { model in
                    Button(action: {
                        selectedModel = model
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        dismiss()
                    }) {
                        HStack(spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(getModelColor(model).opacity(0.15))
                                    .frame(width: 40, height: 40)

                                Image(systemName: getModelIcon(model))
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(getModelColor(model))
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(model)
                                    .font(.system(size: 17, weight: .regular))
                                    .foregroundColor(.primary)

                                HStack(spacing: 4) {
                                    Text(getModelDescription(model))
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)

                                    // Show image/file support badge
                                    if multimodalModels.contains(model) {
                                        HStack(spacing: 2) {
                                            Image(systemName: "photo.fill")
                                                .font(.system(size: 10))
                                            Image(systemName: "doc.fill")
                                                .font(.system(size: 10))
                                        }
                                        .foregroundColor(.blue)
                                    }
                                }
                            }

                            Spacer()

                            if selectedModel == model {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 22))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("AI Model")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 17, weight: .semibold))
                }
            }
        }
    }

    func getModelIcon(_ model: String) -> String {
        switch model {
        case "llama-3.1-8b-instant":
            return "bolt.fill"
        case "llama-3.3-70b-versatile":
            return "brain.head.profile"
        case "meta-llama/llama-guard-4-12b":
            return "shield.checkered"
        case "openai/gpt-oss-120b":
            return "cpu.fill"
        case "openai/gpt-oss-20b":
            return "cpu"
        case "whisper-large-v3":
            return "waveform"
        case "whisper-large-v3-turbo":
            return "waveform.badge.magnifyingglass"
        default:
            return "sparkles"
        }
    }

    func getModelColor(_ model: String) -> Color {
        switch model {
        case "llama-3.1-8b-instant":
            return .orange
        case "llama-3.3-70b-versatile":
            return .purple
        case "meta-llama/llama-guard-4-12b":
            return .green
        case "openai/gpt-oss-120b":
            return .blue
        case "openai/gpt-oss-20b":
            return .cyan
        case "whisper-large-v3":
            return .pink
        case "whisper-large-v3-turbo":
            return .red
        default:
            return .gray
        }
    }

    func getModelDescription(_ model: String) -> String {
        switch model {
        case "llama-3.1-8b-instant":
            return "8B model • Lightning fast responses"
        case "llama-3.3-70b-versatile":
            return "70B model • Most versatile & capable"
        case "meta-llama/llama-guard-4-12b":
            return "12B guard model • Safety focused"
        case "openai/gpt-oss-120b":
            return "120B model • Maximum capability"
        case "openai/gpt-oss-20b":
            return "20B model • Balanced performance"
        case "whisper-large-v3":
            return "Large V3 • Speech recognition"
        case "whisper-large-v3-turbo":
            return "Large V3 Turbo • Fast speech processing"
        default:
            return "AI model"
        }
    }
}

// Image Picker for iOS
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isUser {
                Spacer(minLength: 60)

                Text(message.content)
                    .font(.system(size: 17))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .contextMenu {
                        Button(action: {
                            UIPasteboard.general.string = message.content
                        }) {
                            Label("Copy", systemImage: "doc.on.doc")
                        }
                    }
            } else {
                Text(message.content)
                    .font(.system(size: 17))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .foregroundColor(.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .contextMenu {
                        Button(action: {
                            UIPasteboard.general.string = message.content
                        }) {
                            Label("Copy", systemImage: "doc.on.doc")
                        }
                    }

                Spacer(minLength: 60)
            }
        }
    }
}

#Preview {
    ChatbotView()
}
