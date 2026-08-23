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
  String? errorMessage;

  Map<String, dynamic>? analysis;

  Future<void> pickAndAnalyzeCV() async {
    setState(() {
      errorMessage = null;
      analysis = null;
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
        analysis = Map<String, dynamic>.from(
          response.data['analysis'],
        );
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Ошибка при анализе CV:\n$e';
      });
    }
  }

  Widget buildListSection(
    String title,
    List<dynamic>? items,
    IconData icon,
  ) {
    if (items == null || items.isEmpty) {
      return const SizedBox();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(fontSize: 18),
                    ),
                    Expanded(
                      child: Text(
                        item.toString(),
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 900,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),

                const Text(
                  'Analyze your CV with AI',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Upload your CV and get AI-powered '
                  'analysis and recommendations.',
                  style: TextStyle(
                    fontSize: 16,
                  ),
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
                        onPressed:
                            isLoading ? null : pickAndAnalyzeCV,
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
                        Text(
                          'AI is analyzing your CV...',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                if (errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 20),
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

                if (analysis != null && !isLoading) ...[
                  const SizedBox(height: 10),

                  const Text(
                    'AI Analysis',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SCORE
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        children: [
                          const Text(
                            'CV Score',
                            style: TextStyle(
                              fontSize: 18,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            '${analysis!['overall_score'] ?? 0}/100',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // SUMMARY
                  if (analysis!['summary'] != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Summary',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              analysis!['summary'].toString(),
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  buildListSection(
                    'Strengths',
                    analysis!['strengths'],
                    Icons.thumb_up_outlined,
                  ),

                  buildListSection(
                    'Weaknesses',
                    analysis!['weaknesses'],
                    Icons.warning_amber_outlined,
                  ),

                  buildListSection(
                    'Skills',
                    analysis!['skills'],
                    Icons.code,
                  ),

                  buildListSection(
                    'Recommendations',
                    analysis!['recommendations'],
                    Icons.lightbulb_outline,
                  ),

                  buildListSection(
                    'Suitable Roles',
                    analysis!['suitable_roles'],
                    Icons.work_outline,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}