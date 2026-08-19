import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const AICVAnalyzerApp());
}

class AICVAnalyzerApp extends StatelessWidget {
  const AICVAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI CV Analyzer',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? selectedFileName;
  Uint8List? selectedFileBytes;

  bool isLoading = false;
  String? extractedText;
  String? errorMessage;

  Future<void> pickAndAnalyzeCV() async {
    setState(() {
      errorMessage = null;
      extractedText = null;
    });

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result == null) {
      return;
    }

    final file = result.files.first;

    if (file.bytes == null) {
      setState(() {
        errorMessage = 'Не удалось прочитать PDF-файл.';
      });
      return;
    }

    selectedFileName = file.name;
    selectedFileBytes = file.bytes;

    setState(() {
      isLoading = true;
    });

    try {
      final dio = Dio();

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          selectedFileBytes!,
          filename: selectedFileName!,
        ),
      });

      final response = await dio.post(
        'http://127.0.0.1:8000/analyze-cv',
        data: formData,
      );

      setState(() {
        extractedText = response.data['text'];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Ошибка при отправке CV:\n$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI CV Analyzer'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),

            const Text(
              'Analyze your CV with AI',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Upload your CV and get AI-powered '
              'analysis and recommendations.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 35),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 70,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    selectedFileName ?? 'Upload your CV',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  const Text('PDF format'),

                  const SizedBox(height: 25),

                  ElevatedButton.icon(
                    onPressed: isLoading ? null : pickAndAnalyzeCV,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Choose CV'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            if (isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 15),
                    Text('Analyzing your CV...'),
                  ],
                ),
              ),

            if (errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.red.shade50,
                ),
                child: Text(
                  errorMessage!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                  ),
                ),
              ),

            if (extractedText != null && !isLoading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.grey.shade100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Extracted CV Text',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      extractedText!,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}