import SwiftUI
import VisionKit
import AVFoundation

struct BookScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingScanner = false
    @State private var scannedCode: String?
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var showingError = false
    @State private var manualISBN = ""
    @State private var showingManualEntry = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 20) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Scan Book Barcode")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Position the barcode within the frame to scan")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 20) {
                    Button(action: {
                        if VNDocumentCameraViewController.isSupported {
                            isShowingScanner = true
                        } else {
                            errorMessage = "Camera scanning is not supported on this device"
                            showingError = true
                        }
                    }) {
                        HStack {
                            Image(systemName: "camera.fill")
                                .font(.title2)
                            
                            Text("Scan with Camera")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(30)
                    }
                    
                    Button(action: {
                        showingManualEntry = true
                    }) {
                        HStack {
                            Image(systemName: "keyboard")
                                .font(.title2)
                            
                            Text("Enter ISBN Manually")
                                .font(.headline)
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color.blue, lineWidth: 2)
                        )
                    }
                }
                
                if let scannedCode = scannedCode {
                    VStack(spacing: 15) {
                        Text("Scanned Successfully!")
                            .font(.headline)
                            .foregroundColor(.green)
                        
                        Text("ISBN: \(scannedCode)")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(10)
                        
                        Button(action: {
                            searchBook(with: scannedCode)
                        }) {
                            Text("Search Book")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.green)
                                .cornerRadius(25)
                        }
                        .disabled(isProcessing)
                        .opacity(isProcessing ? 0.6 : 1)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(15)
                }
                
                Spacer()
            }
            .padding()
            .background(Color.black)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .sheet(isPresented: $isShowingScanner) {
            DocumentScannerView { code in
                scannedCode = code
                isShowingScanner = false
            }
        }
        .sheet(isPresented: $showingManualEntry) {
            ManualISBNEntryView { isbn in
                manualISBN = isbn
                scannedCode = isbn
                showingManualEntry = false
            }
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
        .overlay {
            if isProcessing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                    .frame(width: 100, height: 100)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(15)
            }
        }
    }
    
    private func searchBook(with isbn: String) {
        isProcessing = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
            dismiss()
        }
    }
}

struct DocumentScannerView: UIViewControllerRepresentable {
    let onScanComplete: (String) -> Void
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onScanComplete: onScanComplete)
    }
    
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onScanComplete: (String) -> Void
        
        init(onScanComplete: @escaping (String) -> Void) {
            self.onScanComplete = onScanComplete
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            controller.dismiss(animated: true) {
                if let firstImage = scan.imageOfPage(at: 0) {
                    self.detectBarcode(in: firstImage)
                }
            }
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            controller.dismiss(animated: true)
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            controller.dismiss(animated: true)
        }
        
        private func detectBarcode(in image: UIImage) {
            guard let cgImage = image.cgImage else { return }
            
            let request = VNDetectBarcodesRequest { request, error in
                if let observations = request.results as? [VNBarcodeObservation],
                   let firstBarcode = observations.first,
                   let payload = firstBarcode.payloadStringValue {
                    DispatchQueue.main.async {
                        self.onScanComplete(payload)
                    }
                }
            }
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])
        }
    }
}

struct ManualISBNEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isbn = ""
    @State private var errorMessage: String?
    let onISBNEntered: (String) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 20) {
                    Image(systemName: "keyboard")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Enter ISBN")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Enter the 10 or 13 digit ISBN number")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 20) {
                    TextField("ISBN Number", text: $isbn)
                        .textFieldStyle(CustomTextFieldStyle())
                        .keyboardType(.numberPad)
                        .onChange(of: isbn) { newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered.count <= 13 {
                                isbn = filtered
                            } else {
                                isbn = String(filtered.prefix(13))
                            }
                        }
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                    }
                    
                    Button(action: {
                        if validateISBN(isbn) {
                            onISBNEntered(isbn)
                        } else {
                            errorMessage = "Please enter a valid ISBN (10 or 13 digits)"
                        }
                    }) {
                        Text("Search Book")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(25)
                    }
                    .disabled(isbn.isEmpty)
                    .opacity(isbn.isEmpty ? 0.6 : 1)
                }
                
                Spacer()
            }
            .padding()
            .background(Color.black)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }
    
    private func validateISBN(_ isbn: String) -> Bool {
        let cleanISBN = isbn.replacingOccurrences(of: "-", with: "").replacingOccurrences(of: " ", with: "")
        return cleanISBN.count == 10 || cleanISBN.count == 13
    }
}

struct BarcodeScannerView: UIViewRepresentable {
    let onBarcodeFound: (String) -> Void
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        
        guard let captureSession = AVCaptureSession.self else { return view }
        
        let session = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return view }
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return view
        }
        
        if session.canAddInput(videoInput) {
            session.addInput(videoInput)
        } else {
            return view
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if session.canAddOutput(metadataOutput) {
            session.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(context.coordinator, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.ean8, .ean13, .pdf417, .qr]
        } else {
            return view
        }
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        session.startRunning()
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onBarcodeFound: onBarcodeFound)
    }
    
    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        let onBarcodeFound: (String) -> Void
        
        init(onBarcodeFound: @escaping (String) -> Void) {
            self.onBarcodeFound = onBarcodeFound
        }
        
        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            if let metadataObject = metadataObjects.first {
                guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
                guard let stringValue = readableObject.stringValue else { return }
                
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                onBarcodeFound(stringValue)
            }
        }
    }
}

#Preview {
    BookScannerView()
        .preferredColorScheme(.dark)
}
