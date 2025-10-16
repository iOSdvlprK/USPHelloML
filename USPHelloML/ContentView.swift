//
//  ContentView.swift
//  USPHelloML
//
//  Created by joe on 10/13/25.
//

import SwiftUI
import CoreML

struct ProbabilityListView: View {
    let probs: [Dictionary<String, Double>.Element]
    
    var body: some View {
        List(probs, id: \.key) { (key, value) in
            HStack {
                Text(key)
                Spacer()
                Text(NSNumber(value: value), formatter: NumberFormatter.percentage)
            }
        }
    }
}

struct ContentView: View {
    let images = ["cat_113", "cat_114", "cat_116", "dog_123", "dog_124", "dog_130"]
    @State private var currentIndex = 0
    @State private var probs: [String: Double] = [:]
    let model = try! CatsVsDogsImageClassifier(configuration: MLModelConfiguration())
    
    private var sortedProbs: [Dictionary<String, Double>.Element] {
        let probsArray = Array(probs)
        return probsArray.sorted { lhs, rhs in
            lhs.value > rhs.value
        }
    }
    
    var body: some View {
        VStack {
            Image(images[currentIndex])
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 300, height: 300)
            
            HStack {
                Button("Previous") {
                    currentIndex -= 1
                }
                .buttonStyle(.bordered)
                .disabled(currentIndex == 0)
                
                Button("Next") {
                    currentIndex += 1
                }
                .buttonStyle(.bordered)
                .disabled(currentIndex == images.count - 1)
            }
            
            Button("Predict") {
                guard let uiImage = UIImage(named: images[currentIndex]) else { return }
                
                // resize the image
                let resizedImage = uiImage.resize(to: CGSize(width: 299, height: 299))
                guard let buffer = resizedImage.toCVPixelBuffer() else { return }
                
                do {
                    let prediction = try model.prediction(image: buffer)
                    probs = prediction.targetProbability
                    print(prediction.target)
                } catch {
                    print(error.localizedDescription)
                }
            }
            .buttonStyle(.borderedProminent)
            
            ProbabilityListView(probs: sortedProbs)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
