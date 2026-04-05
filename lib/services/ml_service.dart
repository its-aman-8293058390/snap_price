import 'dart:io';
import 'package:google_ml_kit/google_ml_kit.dart';

class MLService {
  final TextRecognizer _textRecognizer = TextRecognizer();
  final ImageLabeler _imageLabeler = ImageLabeler(options: ImageLabelerOptions());

  Future<String> recognizeText(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      // Filter out low confidence strings or common UI text if needed
      // For now, join all text
      String fullText = recognizedText.text;
      
      return fullText;
    } catch (e) {
      print('OCR Error: $e');
      return '';
    }
  }

  Future<List<String>> labelImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final List<ImageLabel> labels = await _imageLabeler.processImage(inputImage);
      
      // Filter labels by confidence
      return labels
          .where((label) => label.confidence > 0.7)
          .map((label) => label.label)
          .toList();
    } catch (e) {
      print('Image Labeling Error: $e');
      return [];
    }
  }

  void dispose() {
    _textRecognizer.close();
    _imageLabeler.close();
  }
}
