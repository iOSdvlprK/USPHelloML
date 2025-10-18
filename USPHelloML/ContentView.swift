//
//  ContentView.swift
//  USPHelloML
//
//  Created by joe on 10/13/25.
//

import SwiftUI
import CoreML
import PhotosUI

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
    let model = try! CatsVsDogsImageClassifier(configuration: MLModelConfiguration())
    @State private var probs: [String: Double] = [:]
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var uiImage: UIImage? = UIImage(named: "cat_113")
    @State private var isCameraSelected: Bool = false
    
    private var sortedProbs: [Dictionary<String, Double>.Element] {
        let probsArray = Array(probs)
        return probsArray.sorted { lhs, rhs in
            lhs.value > rhs.value
        }
    }
    
    var body: some View {
        VStack {
            if let uiImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 300, height: 300)
            }
            
            HStack {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Text("Select a Photo")
                }
                
                Button("Camera") {
                    isCameraSelected = true
                }
                .buttonStyle(.bordered)
            }
            
            Button("Predict") {
                guard let resizedImage = uiImage?.resize(to: CGSize(width: 299, height: 299)) else { return }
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
        .onChange(of: selectedPhotoItem) { _, selectedPhotoItem in
            selectedPhotoItem?.loadTransferable(type: Data.self, completionHandler: { result in
                switch result {
                case .success(let data):
                    if let data {
                        guard let img = UIImage(data: data) else { return }
                        uiImage = img
                    }
                case .failure(let error):
                    print(error.localizedDescription)
                }
            })
        }
        .sheet(isPresented: $isCameraSelected, content: {
            ImagePicker(image: $uiImage, sourceType: .camera)
        })
        .padding()
    }
}

#Preview {
    ContentView()
}
