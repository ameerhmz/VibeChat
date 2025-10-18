import SwiftUI

struct ContentView: View {
    @State private var navigateToChatbot = false
    @State private var isAnimating = false
    @State private var isPresentingAPIKeySheet = false
    @State private var apiKeyInput: String = ""
    @State private var isPresentingSettings = false
    
    var body: some View {
        NavigationStack {
            // Check for API key on first appearance
            EmptyView()
                .task {
                    if Keychain.loadAPIKey() == nil {
                        isPresentingAPIKeySheet = true
                    }
                }
            
            ZStack {
                // iOS-style background
                Color(uiColor: .systemBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: 80)
                        
                        // Hero section with logo
                        VStack(spacing: 24) {
                            // Logo with subtle shadow
                            Image("Logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 120, height: 120)
                                .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 10)
                                .scaleEffect(isAnimating ? 1.0 : 0.9)
                                .opacity(isAnimating ? 1.0 : 0.0)
                            
                            VStack(spacing: 12) {
                                Text("Vibe Chat")
                                    .font(.system(size: 40, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                
                                Text("Conversations powered by AI")
                                    .font(.system(size: 17, weight: .regular))
                                    .foregroundColor(.secondary)
                            }
                            .opacity(isAnimating ? 1.0 : 0.0)
                            .offset(y: isAnimating ? 0 : 10)
                        }
                        .padding(.bottom, 60)
                        
                        // Feature cards in iOS style
                        VStack(spacing: 12) {
                            IOSFeatureRow(
                                icon: "bolt.fill",
                                iconColor: .orange,
                                title: "Lightning Fast",
                                description: "Get instant responses powered by advanced AI models"
                            )
                            
                            IOSFeatureRow(
                                icon: "brain.head.profile",
                                iconColor: .purple,
                                title: "Intelligent Conversations",
                                description: "Natural dialogue with context-aware responses"
                            )
                            
                            IOSFeatureRow(
                                icon: "slider.horizontal.3",
                                iconColor: .blue,
                                title: "Multiple Models",
                                description: "Choose from various AI models for different needs"
                            )
                        }
                        .padding(.horizontal, 20)
                        .opacity(isAnimating ? 1.0 : 0.0)
                        .offset(y: isAnimating ? 0 : 20)
                        
                        Spacer()
                            .frame(height: 50)
                        
                        // CTA Button - iOS style
                        Button(action: {
                            let impact = UIImpactFeedbackGenerator(style: .medium)
                            impact.impactOccurred()
                            navigateToChatbot = true
                        }) {
                            HStack(spacing: 8) {
                                Text("Get Started")
                                    .font(.system(size: 17, weight: .semibold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: Color.blue.opacity(0.3), radius: 12, x: 0, y: 6)
                        }
                        .padding(.horizontal, 20)
                        .opacity(isAnimating ? 1.0 : 0.0)
                        .offset(y: isAnimating ? 0 : 20)
                        
                        Spacer()
                            .frame(height: 40)
                        
                        // Footer
                        VStack(spacing: 8) {
                            Text("Developed by Ameer Hamza")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.secondary)

                            Button {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                isPresentingSettings = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "gear")
                                    Text("Settings")
                                }
                                .font(.system(size: 15, weight: .semibold))
                            }
                            .buttonStyle(.bordered)
                        }
                        .opacity(isAnimating ? 1.0 : 0.0)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
            .sheet(isPresented: $isPresentingAPIKeySheet) {
                APIKeyEntryView(apiKeyInput: $apiKeyInput) { key in
                    let impact = UINotificationFeedbackGenerator()
                    do {
                        try Keychain.saveAPIKey(key)
                        impact.notificationOccurred(.success)
                        isPresentingAPIKeySheet = false
                        apiKeyInput = ""
                    } catch {
                        impact.notificationOccurred(.error)
                    }
                }
            }
            .sheet(isPresented: $isPresentingSettings) {
                SettingsView(apiKeyInput: $apiKeyInput)
            }
            .navigationDestination(isPresented: $navigateToChatbot) {
                ChatbotView()
            }
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    isAnimating = true
                }
            }
        }
    }
}

struct IOSFeatureRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon container
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(iconColor.opacity(0.1))
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(iconColor)
            }
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
    }
}

struct APIKeyEntryView: View {
    @Binding var apiKeyInput: String
    var onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isSecure: Bool = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section(footer: Text("Your GROQ API key is stored securely on this device.").font(.footnote).foregroundColor(.secondary)) {
                    HStack {
                        if isSecure {
                            SecureField("Enter GROQ API Key", text: $apiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        } else {
                            TextField("Enter GROQ API Key", text: $apiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        }
                        Button(action: { isSecure.toggle() }) {
                            Image(systemName: isSecure ? "eye.slash" : "eye")
                                .foregroundColor(.secondary)
                        }
                        .accessibilityLabel(isSecure ? "Show key" : "Hide key")
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("GROQ API Key")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let key = apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard validate(key: key) else {
                            let impact = UINotificationFeedbackGenerator()
                            impact.notificationOccurred(.error)
                            errorMessage = "Please enter a valid GROQ API key."
                            return
                        }
                        onSave(key)
                    }
                    .disabled(apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func validate(key: String) -> Bool {
        // GROQ keys typically start with "gsk_" and have sufficient length
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("gsk_") else { return false }
        return trimmed.count >= 20
    }
}

struct SettingsView: View {
    @Binding var apiKeyInput: String
    @Environment(\.dismiss) private var dismiss
    @State private var isSecure: Bool = true
    @State private var hasKey: Bool = Keychain.loadAPIKey() != nil
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("GROQ API Key")) {
                    HStack {
                        Image(systemName: hasKey ? "checkmark.seal.fill" : "xmark.seal")
                            .foregroundColor(hasKey ? .green : .red)
                        Text(hasKey ? "A key is saved." : "No key saved.")
                            .foregroundColor(.secondary)
                    }
                }

                Section(footer: Text("Update your GROQ API key. It will replace any existing key.").font(.footnote).foregroundColor(.secondary)) {
                    HStack {
                        if isSecure {
                            SecureField("Enter new GROQ API Key", text: $apiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        } else {
                            TextField("Enter new GROQ API Key", text: $apiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        }
                        Button(action: { isSecure.toggle() }) {
                            Image(systemName: isSecure ? "eye.slash" : "eye")
                                .foregroundColor(.secondary)
                        }
                        .accessibilityLabel(isSecure ? "Show key" : "Hide key")
                    }

                    Button("Save Key") {
                        let key = apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard validateGroqKey(key) else {
                            let h = UINotificationFeedbackGenerator()
                            h.notificationOccurred(.error)
                            statusMessage = "Invalid GROQ key. It should start with gsk_."
                            return
                        }
                        do {
                            try Keychain.saveAPIKey(key)
                            hasKey = true
                            apiKeyInput = ""
                            statusMessage = "Saved successfully."
                            let h = UINotificationFeedbackGenerator()
                            h.notificationOccurred(.success)
                        } catch {
                            statusMessage = "Failed to save key."
                            let h = UINotificationFeedbackGenerator()
                            h.notificationOccurred(.error)
                        }
                    }
                    .disabled(apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section {
                    Button(role: .destructive) {
                        let ok = Keychain.deleteAPIKey()
                        hasKey = Keychain.loadAPIKey() != nil
                        statusMessage = ok ? "Key deleted." : "No key to delete."
                        let h = UINotificationFeedbackGenerator()
                        h.notificationOccurred(ok ? .success : .warning)
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete Saved Key")
                        }
                    }
                }

                if let statusMessage {
                    Section {
                        Text(statusMessage)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func validateGroqKey(_ key: String) -> Bool {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.hasPrefix("gsk_") && trimmed.count >= 20
    }
}

#Preview {
    ContentView()
}
