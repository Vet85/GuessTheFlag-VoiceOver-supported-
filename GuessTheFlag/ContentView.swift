//
//  ContentView.swift
//  GuessTheFlag
//
//  Created by Vitaliy Novichenko on 09.01.2025.

//  Voice Over is supported

import SwiftUI

struct FlagImage: View {
    let image: String
    
    var body: some View {
        Image(image)
            .clipShape(.capsule)
            .shadow(radius: 5)
    }
}
struct FlagImage2: ViewModifier {
    func body(content: Content) -> some View {
        content
            .clipShape(.capsule)
            .shadow(radius: 5)
    }
}
extension View {
    func flagImage() -> some View {
        modifier(FlagImage2())
    }
}

struct ContentView: View {
    @State private var countries = ["Estonia", "France", "Germany", "Ireland", "Italy", "Nigeria", "Poland", "Russia", "Spain", "UK", "Ukraine", "US"].shuffled()
    
    let labels = [
        "Estonia": "Flag with three horizontal stripes. Top stripe blue, middle stripe black, bottom stripe white.",
        "France": "Flag with three vertical stripes. Left stripe blue, middle stripe white, right stripe red.",
        "Germany": "Flag with three horizontal stripes. Top stripe black, middle stripe red, bottom stripe gold.",
        "Ireland": "Flag with three vertical stripes. Left stripe green, middle stripe white, right stripe orange.",
        "Iyaly": "Flag with three vertical stripes. Left stripe green, middle stripe white, right stripe red.",
        "Nigeria": "Flag with three vertical stripes. Left stripe green, middle stripe white, right stripe green.",
        "Poland": "Flag with two horizontal stripes. Top stripe white, bottom stripe red.",
        "Russia": "Flag with three horizontal stripes. Top stripe white, middle stripe blue, bottom stripe red.",
        "Spain": "Flag with three horizontal stripes. Top thin stripe red, middle thick stripe gold with a crest on the left, bottom thin stripe red.",
        "UK": "Flag with overlapping red and white crosses, both straight and diagonally, on a blue background.",
        "Ukraine": "Flag with two horizontal stripes. Top stripe blue, bottom stripe yellow.",
        "US": "Flag with many red and white stripes, with white stars on a blue background in the top-left corner."
    ]
    
    @State private var correctAnswer = Int.random(in: 0...2)
    
    @State private var showingScore = false
    @State private var gameOver = false
    @State private var scoreTitle = ""
    @State private var score = 0
    @State private var numberOfQuestions = 0 {
        didSet {
            if numberOfQuestions == 8 {
                showingScore = false
                withAnimation(.spring(.bouncy(duration:1.0))) {
                    gameOver = true
                }
                scoreTitle = "Game Over"
            }
        }
    }
    @State private var tappedFlag = 4
    @State private var flagWasTapped = false
    @State private var correctAnswers = 0
    @State private var wrongAnswers = 0
    
    var body: some View {
        ZStack {
            RadialGradient(stops: [
                .init(color: Color(red: 0.1,green: 0.2,blue: 0.45), location: 0.3),
                .init(color: Color(red:0.76,green: 0.15,blue: 0.26), location: 0.3)
            ], center: .top, startRadius: 200, endRadius: 700)
            .ignoresSafeArea()
            VStack {
                Spacer()
                
                Text("Guess the Flag")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                VStack(spacing: 15) {
                    VStack {
                        Text("Tap the flag of")
                            .foregroundStyle(.secondary)
                            .font(.subheadline.weight(.heavy))
                        Text(countries[correctAnswer])
                            //.foregroundStyle(.white)
                            .font(.largeTitle.weight(.semibold))
                    }
                    
                    ForEach(0..<3) { number in
                        Button {
                            flagTapped(number)
                             // tappedFlag = number
                         } label: {
                            Image(countries[number])
                                .flagImage()
                                .opacity(number != tappedFlag && flagWasTapped ? 0.25 : 1.0)
                                .rotation3DEffect((number == tappedFlag && flagWasTapped) ? .degrees(360) : .zero, axis: (x: 0, y: 1, z: 0))
                                .scaleEffect(number != tappedFlag && flagWasTapped ? 0.5 : 1.0)
                                

                        }
                         .accessibilityLabel(labels[countries[number], default: "Unknown flag"])
                    }
                    
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(.regularMaterial)
                .clipShape(.rect(cornerRadius: 20))
                
                .rotation3DEffect(gameOver ? .degrees(360) : .zero, axis: (x: 0, y: 1, z: 0))
                
                Spacer()
                Spacer()
                
                Text("Score: \(score)")
                    .foregroundStyle(.white)
                    .font(.title.bold())
                
                Spacer()
            }
            .padding()
        }
            .alert(scoreTitle, isPresented: $showingScore) {
                Button("Continue", action: askQuestion)
            } message: {
                Text(scoreTitle == "Correct" ? "Your score is \(score)": "Thats the flag of \(countries[tappedFlag])")
            }
            .alert(scoreTitle, isPresented: $gameOver) {
                Button("Restart Game", action: restartGame)
            } message: {
                Text("""
     Correct answer = \(correctAnswers)
     Wrong answer = \(wrongAnswers)
""")
            }
        
    }
    func flagTapped(_ number: Int) {
        if number == correctAnswer {
            scoreTitle = "Correct"
            score += 1
            correctAnswers += 1
            
            
            tappedFlag = number
            withAnimation(.spring(.bouncy(duration: 1.0))) {
                flagWasTapped = true
            }
        } else {
            scoreTitle = "Wrong"
            score -= 1
            wrongAnswers += 1
        }
        
        showingScore = true
        numberOfQuestions += 1
    }
    func askQuestion() {
        countries.shuffle()
        correctAnswer = Int.random(in: 0...2)
        withAnimation(.spring(.bouncy(duration: 1.0))) {
            flagWasTapped = false
        }
    }
    func restartGame() {
        askQuestion()
        score = 0
        numberOfQuestions = 0
        
    }
}

#Preview {
    ContentView()
}
