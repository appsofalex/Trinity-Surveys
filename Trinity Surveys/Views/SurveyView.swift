import SwiftUI
import SwiftData

struct SurveyView: View {
    @StateObject private var viewModel = SurveyViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var showingAdmin = false
    
    // For transitions
    @Namespace private var namespace
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            if viewModel.isSurveyComplete {
                SuccessView(onRestart: {
                    viewModel.resetSurvey()
                })
                .transition(.opacity)
            } else {
                VStack(spacing: 20) {
                    // Header / Progress
                    HStack {
                        // Back Button
                        if viewModel.currentStep > 0 {
                            Button(action: {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                viewModel.previousStep()
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: "chevron.backward")
                                    Text("Back")
                                }
                                .foregroundColor(Theme.deepBlue)
                                .font(.headline)
                            }
                        } else {
                            // Spacer to maintain layout when back button is hidden
                            Spacer().frame(width: 60)
                        }
                        
                        Spacer()
                        
                        Text("Question \(viewModel.currentStep + 1) of \(viewModel.totalSteps)")
                            .font(.headline)
                            .foregroundColor(Theme.secondaryText)
                        
                        Spacer()
                        
                        // Hidden Admin Button (Long press on logo or icon)
                        Image(systemName: "cup.and.saucer.fill")
                            .foregroundColor(Theme.deepBlue)
                            .onLongPressGesture(minimumDuration: 2.0) {
                                showingAdmin = true
                            }
                    }
                    .padding()
                    .overlay(
                        // Ensure title is perfectly centered regardless of back button width
                        Text("Question \(viewModel.currentStep + 1) of \(viewModel.totalSteps)")
                            .font(.headline)
                            .foregroundColor(Theme.secondaryText)
                            .opacity(0) // Hidden just to reserve space/centering logic if needed, but here we use the HStack spacer logic.
                                        // Actually overlay is better for true centering.
                    )
                    
                    ProgressView(value: viewModel.progress)
                        .tint(Theme.deepBlue)
                        .padding(.horizontal)
                    
                    Spacer()
                    
                    // Question Content
                    ZStack {
                        // We use a Group to apply the transition to the specific step view
                        Group {
                            switch viewModel.currentStep {
                            case 0:
                                QuestionOneView(rating: $viewModel.cupQuality, onNext: {
                                    viewModel.nextStep()
                                })
                            case 1:
                                QuestionTwoView(selection: $viewModel.eventExperience, onNext: {
                                    viewModel.nextStep()
                                })
                            case 2:
                                QuestionThreeView(selection: $viewModel.drinkTaste)
                            case 3:
                                QuestionFourView(isOn: $viewModel.durabilityRating)
                            case 4:
                                QuestionFiveView(text: $viewModel.additionalComments)
                            default:
                                EmptyView()
                            }
                        }
                        // Identity is key for transition to trigger on change
                        .id(viewModel.currentStep)
                        .transition(.asymmetric(
                            insertion: .move(edge: viewModel.isMovingForward ? .trailing : .leading).combined(with: .opacity),
                            removal: .move(edge: viewModel.isMovingForward ? .leading : .trailing).combined(with: .opacity)
                        ))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    Spacer()
                    
                    // Navigation
                    // Only show Submit button on the last step, or manual Next for text input
                    if viewModel.currentStep == viewModel.totalSteps - 1 {
                        Button(action: {
                            let generator = UIImpactFeedbackGenerator(style: .medium)
                            generator.impactOccurred()
                            viewModel.nextStep()
                        }) {
                            Text("Submit Survey")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.canProceed ? Theme.deepBlue : Color.gray)
                                .foregroundColor(Theme.buttonText)
                                .cornerRadius(12)
                                .scaleEffect(viewModel.canProceed ? 1.0 : 0.95)
                                .animation(.spring(), value: viewModel.canProceed)
                        }
                        .disabled(!viewModel.canProceed)
                        .padding()
                    } else if viewModel.currentStep >= 2 {
                        // For steps that might not auto-advance (like Picker/Toggle/Text), keep Next button
                        Button(action: {
                            let generator = UIImpactFeedbackGenerator(style: .medium)
                            generator.impactOccurred()
                            viewModel.nextStep()
                        }) {
                            Text("Next")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.canProceed ? Theme.deepBlue : Color.gray)
                                .foregroundColor(Theme.buttonText)
                                .cornerRadius(12)
                        }
                        .padding()
                    }
                }
            }
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
        .sheet(isPresented: $showingAdmin) {
            AdminView()
        }
    }
}

// Subviews for Questions to keep main view clean

struct QuestionOneView: View {
    @Binding var rating: Int
    var onNext: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Rate the sturdy feel of the Aluminium Cup")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.primaryText)
            
            StarRatingView(rating: $rating, onSelection: onNext)
        }
        .padding()
    }
}

struct QuestionTwoView: View {
    @Binding var selection: Int?
    var onNext: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Text("How was your overall event experience?")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.primaryText)
            
            SentimentGrid(selection: $selection, onSelection: onNext)
        }
        .padding()
    }
}

struct QuestionThreeView: View {
    @Binding var selection: String
    let options = ["Better", "No difference", "Worse"]
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Did the cup affect the taste of your drink?")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.primaryText)
            
            Picker("Taste", selection: $selection) {
                ForEach(options, id: \.self) {
                    Text($0)
                        .foregroundColor(Theme.primaryText)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 150)
        }
        .padding()
    }
}

struct QuestionFourView: View {
    @Binding var isOn: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Would you take this cup home to reuse?")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.primaryText)
            
            Toggle(isOn: $isOn) {
                Text(isOn ? "Yes, I'll reuse it!" : "No, probably not")
                    .font(.headline)
                    .foregroundColor(Theme.primaryText)
            }
            .toggleStyle(.button)
            .tint(Theme.deepBlue)
            .controlSize(.large)
        }
        .padding()
    }
}

struct QuestionFiveView: View {
    @Binding var text: String
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Any other feedback?")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.primaryText)
            
            TextEditor(text: $text)
                .frame(height: 150)
                .padding()
                .background(Color(uiColor: .secondarySystemBackground))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .foregroundColor(Theme.primaryText)
        }
        .padding()
    }
}

struct SuccessView: View {
    var onRestart: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(Theme.deepBlue)
            
            Text("Thank You!")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Theme.primaryText)
            
            Text("Your feedback helps us improve.")
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.secondaryText)
            
            Button("Start New Survey") {
                onRestart()
            }
            .padding()
            .background(Theme.deepBlue)
            .foregroundColor(Theme.buttonText)
            .cornerRadius(10)
            .padding(.top, 20)
        }
        .padding()
    }
}
