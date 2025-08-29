import 'dart:math';

import 'package:cactus/cactus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spiegami/config/app_config.dart';
import 'package:spiegami/result_screen.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      [AppConfig.modelName], // Nombre del paquete
      AppConfig.modelLicense,
    );
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spiegami',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  final String title = 'Spiegami';

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int? _selectedActionIndex;
  int? _selectedLanguageIndex;
  final _textController = TextEditingController();

  CactusLM? _lm;
  bool _isLoading = true;
  String _loadingStatus = 'Initializing Model...';

  void _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  final Map<String, String> _actionPrompts = {
    'Summarize': 'Create a concise summary of this text:',
    'Explain': 'Explain this text in simple, clear terms:',
    'Paraphrase': 'Rewrite this text using different words while keeping the same meaning:',
    'Enhance': 'Improve this text by fixing grammar, clarity, and flow:',
    'Casual Tone': 'Rewrite this text in a friendly, conversational tone:',
    'Corporate Tone': 'Rewrite this text in a professional, business-appropriate tone:',
  };

  final Map<String, String> _languagePrompts = {
    'English': 'Provide your response in English.',
    'Spanish': 'Proporciona tu respuesta en español.',
    'French': 'Fournissez votre réponse en français.',
    'German': 'Geben Sie Ihre Antwort auf Deutsch.',
    'Italian': 'Fornisci la tua risposta in italiano.',
    'Portuguese': 'Forneça sua resposta em português.',
  };

  @override
  void initState() {
    super.initState();
    _initModel();
  }

  @override
  void dispose() {
    _lm?.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _initModel() async {
    try {
      final lm = CactusLM();
      await lm.download(
        modelUrl: AppConfig.modelUrl,
        onProgress: (progress, status, isError) {
          if (mounted) {
            setState(() {
              _loadingStatus = 'Downloading ${status}';
            });
          }
        },
      );
      await lm.init(contextSize: 2048);
      _lm = lm;
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingStatus = 'Error initializing model: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isGenerateEnabled = !_isLoading && _selectedActionIndex != null && _selectedLanguageIndex != null;
    final actionNames = _actionPrompts.keys.toList();
    final languageNames = _languagePrompts.keys.toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: Container(
          margin: EdgeInsets.all(4), // margen externo
          padding: EdgeInsets.all(2), // espacio entre borde e imagen
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              "assets/images/app_logo.jpeg",
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(widget.title, style: GoogleFonts.montserrat()),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationIcon: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    "assets/images/app_logo.jpeg",
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                applicationName: 'Spiegami',
                applicationVersion: '1.0.0',
                applicationLegalese: '© ${DateTime.now().year} Spiegami',
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 15),
                    child: Text(
                      'This app uses AI to help you rewrite and understand text.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Powered by Qwen2.5-0.5B-Instruct running on your device and other open source technologies.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Standing on the shoulders of giants.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => _launchURL(AppConfig.repoUrl),
                    child: const Text('View Source Code (Apache 2.0)'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_loadingStatus),
                ],
              ),
            )
          : GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Source', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _textController.clear();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.content_paste),
                                onPressed: () async {
                                  final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
                                  if (clipboardData != null) {
                                    _textController.text = clipboardData.text!;
                                  }
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _textController,
                        maxLines: 8,
                        decoration: InputDecoration(
                          hintText: 'Write anything. We’ll handle the rest',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text('Action (${_actionPrompts.length} available)', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List<Widget>.generate(actionNames.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: ChoiceChip(
                              label: Text(actionNames[index]),
                              selected: _selectedActionIndex == index,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedActionIndex = selected ? index : null;
                                });
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Target Language (${_languagePrompts.length} available)', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List<Widget>.generate(languageNames.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: ChoiceChip(
                              label: Text(languageNames[index]),
                              selected: _selectedLanguageIndex == index,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedLanguageIndex = selected ? index : null;
                                });
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isGenerateEnabled
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ResultScreen(
                                      lm: _lm!,
                                      actionPrompt: _actionPrompts[actionNames[_selectedActionIndex!]]!,
                                      userText: _textController.text,
                                      languagePrompt: _languagePrompts[languageNames[_selectedLanguageIndex!]]!,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Generate', style: GoogleFonts.montserrat(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      )
    );
  }
}
