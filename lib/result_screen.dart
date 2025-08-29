import 'package:cactus/lm.dart';
import 'package:cactus/types.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

class ResultScreen extends StatefulWidget {
  final CactusLM lm;
  final String actionPrompt;
  final String userText;
  final String languagePrompt;

  const ResultScreen({
    super.key,
    required this.lm,
    required this.actionPrompt,
    required this.userText,
    required this.languagePrompt,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  String _resultText = '';
  bool _isGenerating = true;

  @override
  void initState() {
    super.initState();
    _generateResponse();
  }

  Future<void> _generateResponse() async {
    final fullPrompt = '${widget.actionPrompt}\n\n---\n\n${widget.userText}\n\n---\n\n${widget.languagePrompt}';

    try {
      await widget.lm.completion(
        [ChatMessage(role: 'user', content: fullPrompt)],
        onToken: (token) {
          if (mounted) {
            setState(() {
              if (token != '<|im_end|>') {
                _resultText += token;
              }
            });
          }
          return true;
        },
        stopSequences: ['<|im_end|>']
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _resultText = 'Error generating response: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Result', style: GoogleFonts.montserrat()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _isGenerating
                ? null
                : () {
                    Clipboard.setData(ClipboardData(text: _resultText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard')),
                    );
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: _isGenerating && _resultText.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : Text(_resultText),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Text(
                  'Private & secure. Local AI processing.',
                  style: GoogleFonts.montserrat(fontSize: 12, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'AI can make mistakes. Check results.',
                  style: GoogleFonts.montserrat(fontSize: 12, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                )
              ],
            )
          ),
        ],
      ),
    );
  }
}
