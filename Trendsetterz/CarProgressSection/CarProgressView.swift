//
//  CarProgressView.swift
//  Trendsetterz
//
//  Created by Ramone Hayes on 2/8/26.
//

import SwiftUI
import PhotosUI
import SwiftData

struct UploadCarProgressView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    
    @State private var modificationTitle = ""
    @State private var note = ""
    @State private var carMake = ""
    @State private var carModel = ""
    @State private var carYear = ""
    
    // Car options
    private let years = Array(1950...2026).reversed().map { String($0) }
    private let makes = [
        "Chevrolet", "Ford", "Dodge", "BMW", "Mercedes-Benz",
        "Toyota", "Honda", "Nissan", "Lexus", "Infiniti", "Cadillac",
        "Jeep", "GMC", "Lincoln", "Buick", "Other"
    ].sorted()
    
    // Models by make
    private var models: [String] {
        switch carMake {
        case "Chevrolet":
            return ["Camaro", "Corvette", "Impala", "Silverado", "Tahoe", "Suburban", "Blazer", "Monte Carlo", "El Camino", "Other"]
        case "Ford":
            return ["Mustang", "F-150", "Bronco", "Shelby GT500", "Raptor", "Explorer", "Crown Victoria", "Galaxy", "Other"]
        case "Dodge":
            return ["Challenger", "Charger", "Hellcat", "Demon", "Durango", "Ram 1500", "Viper", "Dart", "Other"]
        case "BMW":
            return ["M3", "M5", "M8", "X5M", "X6M", "840i", "750i", "550i", "Other"]
        case "Mercedes-Benz":
            return ["AMG GT", "C63 AMG", "E63 AMG", "S63 AMG", "G63 AMG", "CLS", "SL", "GLE", "Other"]
        case "Lexus":
            return ["IS500", "GS F", "RC F", "LC500", "LX600", "ES350", "RX350", "Other"]

        case "Honda":
            return ["Civic Si", "Accord", "NSX", "S2000", "CR-V", "Pilot", "Passport", "Ridgeline", "Other"]

        case "Toyota":
            return ["Supra", "Camry", "Corolla", "Tundra", "4Runner", "Tacoma", "Avalon", "GR86", "Other"]

        case "Nissan":
            return ["GT-R", "Z", "Maxima", "Altima", "Frontier", "Armada", "Titan", "Sentra", "Other"]

        case "Infiniti":
            return ["Q50", "Q60", "QX80", "QX60", "Q70", "G37", "M56", "Other"]



        case "Cadillac":
            return ["Escalade", "CT5", "CT4", "CT6", "XT6", "XT5", "ATS", "CTS", "Other"]
        case "Jeep":
            return ["Wrangler", "Grand Cherokee", "Gladiator", "Compass", "Renegade", "Cherokee", "Other"]
        case "GMC":
            return ["Sierra", "Yukon", "Terrain", "Canyon", "Acadia", "Envoy", "Other"]
        case "Lincoln":
            return ["Navigator", "Aviator", "Corsair", "Nautilus", "Continental", "MKZ", "Other"]
        case "Buick":
            return ["Regal", "LaCrosse", "Enclave", "Encore", "Verano", "Park Avenue", "Other"]
        default:
            return ["Other"]
        }
    }
    
    // Multiple before/after photos
    @State private var beforePhotos: [PhotosPickerItem] = []  // max 1
    @State private var afterPhotos: [PhotosPickerItem] = []
    @State private var beforeImages: [UIImage] = []
    @State private var afterImages: [UIImage] = []
    
    @State private var showingSuccessAlert = false
    @State private var isSaving = false
    @State private var uploadError = ""
    @State private var showingError = false
    
    private var currentProfile: UserProfile? {
        profiles.first
    }
    
    private var canSave: Bool {
        !modificationTitle.isEmpty &&
        !afterImages.isEmpty
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    titleSection
                    carInfoSection
                    beforePhotosSection
                    afterPhotosSection
                    notesSection
                    saveButton
                }
                .padding()
            }
        }
        .navigationTitle("Car Update")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { dismiss() }
                    .foregroundColor(.yellow)
            }
        }
        .overlay {
            if isSaving {
                ZStack {
                    Color.black.opacity(0.6).ignoresSafeArea()
                    VStack(spacing: 15) {
                        ProgressView().tint(.yellow).scaleEffect(1.5)
                        Text("Uploading photos...").foregroundColor(.white)
                    }
                }
            }
        }
        .alert("Upload Failed", isPresented: $showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(uploadError)
        }
        .onChange(of: beforePhotos) { _, newValue in
            loadPhotos(from: newValue, into: $beforeImages)
        }
        .onChange(of: afterPhotos) { _, newValue in
            loadPhotos(from: newValue, into: $afterImages)
        }
        .alert("Success!", isPresented: $showingSuccessAlert) {
            Button("OK") { dismiss() }
        } message: {
            Text("Your car update has been posted!")
        }
    }
    
    // MARK: - View Components
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Modification Title")
                .font(.caption.bold())
                .foregroundColor(.yellow)
            
            TextField("e.g., New Exhaust System", text: $modificationTitle)
                .textFieldStyle(CustomTextFieldStyle())
        }
    }
    
    private var carInfoSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("BIKE INFO")
                .font(.caption.bold())
                .foregroundColor(.yellow)
            
            // Year Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Year")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                Picker("Year", selection: $carYear) {
                    Text("Select Year").tag("")
                    ForEach(years, id: \.self) { year in
                        Text(year).tag(year)
                    }
                }
                .pickerStyle(.menu)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                .tint(.yellow)
            }
            
            // Make Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Make")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                Picker("Make", selection: $carMake) {
                    Text("Select Make").tag("")
                    ForEach(makes, id: \.self) { make in
                        Text(make).tag(make)
                    }
                }
                .pickerStyle(.menu)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                .tint(.yellow)
                .onChange(of: carMake) { _, _ in
                    // Reset model when make changes
                    carModel = ""
                }
            }
            
            // Model Picker
            if !carMake.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Model")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    
                    Picker("Model", selection: $carModel) {
                        Text("Select Model").tag("")
                        ForEach(models, id: \.self) { model in
                            Text(model).tag(model)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                    .tint(.yellow)
                }
            }
        }
    }
    
    private var beforePhotosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            beforePhotosHeader
            
            if beforeImages.isEmpty {
                emptyBeforePhotosView
            } else {
                beforePhotosGrid
            }
        }
    }
    
    private var beforePhotosHeader: some View {
        HStack {
            Text("BEFORE PHOTOS")
                .font(.caption.bold())
                .foregroundColor(.yellow)
            
            Text("(1 photo)")
                .font(.caption2)
                .foregroundColor(.gray)
            
            Spacer()
            
            PhotosPicker(
                selection: $beforePhotos,
                maxSelectionCount: 1,
                matching: .images
            ) {
                Label(beforeImages.isEmpty ? "Add" : "Change", systemImage: beforeImages.isEmpty ? "plus.circle.fill" : "arrow.triangle.2.circlepath")
                    .font(.caption.bold())
                    .foregroundColor(.yellow)
            }
        }
    }
    
    private var emptyBeforePhotosView: some View {
        Text("No before photos added")
            .font(.caption)
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(8)
    }
    
    private var beforePhotosGrid: some View {
        HStack {
            if let image = beforeImages.first {
                photoThumbnail(image: image) {
                    beforeImages.removeAll()
                    beforePhotos.removeAll()
                }
            }
            Spacer()
        }
    }
    
    private var afterPhotosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            afterPhotosHeader
            
            if afterImages.isEmpty {
                emptyAfterPhotosView
            } else {
                afterPhotosGrid
            }
        }
    }
    
    private var afterPhotosHeader: some View {
        HStack {
            Text("AFTER PHOTOS")
                .font(.caption.bold())
                .foregroundColor(.yellow)
            
            Text("(1 photo required)")
                .font(.caption2)
                .foregroundColor(.orange)
            
            Spacer()
            
            PhotosPicker(
                selection: $afterPhotos,
                maxSelectionCount: 1,
                matching: .images
            ) {
                Label(afterImages.isEmpty ? "Add" : "Change", systemImage: afterImages.isEmpty ? "plus.circle.fill" : "arrow.triangle.2.circlepath")
                    .font(.caption.bold())
                    .foregroundColor(.yellow)
            }
        }
    }
    
    private var emptyAfterPhotosView: some View {
        Text("No after photos added")
            .font(.caption)
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(8)
    }
    
    private var afterPhotosGrid: some View {
        HStack {
            if let image = afterImages.first {
                photoThumbnail(image: image) {
                    afterImages.removeAll()
                    afterPhotos.removeAll()
                }
            }
            Spacer()
        }
    }
    
    private func photoThumbnail(image: UIImage, onRemove: @escaping () -> Void) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
                    .background(Color.white.clipShape(Circle()))
            }
            .offset(x: 5, y: -5)
        }
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.caption.bold())
                .foregroundColor(.yellow)
            
            TextEditor(text: $note)
                .frame(height: 100)
                .padding(8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                .foregroundColor(.white)
        }
    }
    
    private var saveButton: some View {
        Button(action: saveProgress) {
            Text("POST BIKE UPDATE")
                .font(.headline.bold())
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(canSave ? Color.yellow : Color.gray)
                .cornerRadius(10)
        }
        .disabled(!canSave)
    }
    
    private func loadPhotos(from items: [PhotosPickerItem], into binding: Binding<[UIImage]>) {
        Task {
            var images: [UIImage] = []
            
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    images.append(image)
                }
            }
            
            await MainActor.run {
                binding.wrappedValue = images
            }
        }
    }
    
    private func saveProgress() {
        Task {
            await performSave()
        }
    }

    private func performSave() async {
        guard let profile = currentProfile else {
            print("❌ CarProgress: No profile found")
            return
        }
        guard let firstAfter = afterImages.first else {
            print("❌ CarProgress: No after image")
            return
        }

        await MainActor.run { isSaving = true }

        do {
            // Upload AFTER photo to Supabase
            guard let afterData = firstAfter.jpegData(compressionQuality: 0.8) else {
                throw NSError(domain: "CarProgress", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not convert after image to data"])
            }
            let afterFileName = "car_after_\(profile.appleUserID)_\(UUID().uuidString).jpg"
            let afterURL = try await SupabaseManager.shared.uploadImage(
                data: afterData,
                bucket: "car-progress",
                fileName: afterFileName
            )
            print("✅ After photo uploaded: \(afterURL)")

            // Upload BEFORE photo if available
            var beforeURL = ""
            if let firstBefore = beforeImages.first,
               let beforeData = firstBefore.jpegData(compressionQuality: 0.8) {
                let beforeFileName = "car_before_\(profile.appleUserID)_\(UUID().uuidString).jpg"
                beforeURL = try await SupabaseManager.shared.uploadImage(
                    data: beforeData,
                    bucket: "car-progress",
                    fileName: beforeFileName
                )
                print("✅ Before photo uploaded: \(beforeURL)")
            }

            // Save to SwiftData with Supabase URLs
            let progress = CarProgress(
                modificationTitle: modificationTitle,
                note: note,
                beforeImage: beforeURL,
                afterImage: afterURL,
                carMake: carMake,
                carModel: carModel,
                carYear: carYear,
                userID: profile.appleUserID
            )

            await MainActor.run {
                modelContext.insert(progress)
                profile.totalCarProgressPosts += 1
                try? modelContext.save()
                print("✅ CarProgress saved to SwiftData with Supabase URLs")
            }

            // Save metadata to Supabase so other users can see it on Posted By profile
            await SupabaseManager.shared.saveCarBuildMetadata(
                userID: profile.appleUserID,
                modificationTitle: modificationTitle,
                note: note,
                beforeImageURL: beforeURL,
                afterImageURL: afterURL,
                carMake: carMake,
                carModel: carModel,
                carYear: carYear
            )

            await MainActor.run {
                isSaving = false
                showingSuccessAlert = true
            }

        } catch {
            print("❌ CarProgress upload failed: \(error)")
            await MainActor.run {
                isSaving = false
                uploadError = error.localizedDescription
                showingError = true
            }
        }
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
            .foregroundColor(.white)
    }
}
