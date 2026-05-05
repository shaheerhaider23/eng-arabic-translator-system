import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:provider/provider.dart";

import "../viewmodels/translation_viewmodel.dart";

class TranslationView extends StatefulWidget {
  const TranslationView({super.key});

  @override
  State<TranslationView> createState() => _TranslationViewState();
}

class _TranslationViewState extends State<TranslationView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTranslate(BuildContext context) async {
    final viewModel = context.read<TranslationViewModel>();
    try {
      await viewModel.translate();
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Translation failed. Check your connection."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bodyStyle = GoogleFonts.sora(textStyle: theme.textTheme.bodyLarge);
    const background = Color(0xFFFBF8F3);
    const accent = Color(0xFF1F2933);
    const cardBorder = Color(0xFFE3DDD4);

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          Container(color: background),
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE6DB),
                borderRadius: BorderRadius.circular(90),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -70,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFF1EAE0),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Text(
                      "ENGLISH  ->  ARABIC",
                      style: GoogleFonts.sora(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: const Color(0xFF5B5348),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "English to Arabic",
                    style: GoogleFonts.sora(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Translate effortlessly with a clean, focused experience.",
                    style: bodyStyle.copyWith(
                      color: const Color(0xFF4A4A4A),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "English input",
                    style: GoogleFonts.sora(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: const Color(0xFF6A635A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InputCard(
                    controller: _controller,
                    onSubmit: () => _handleTranslate(context),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    "Arabic output",
                    style: GoogleFonts.sora(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: const Color(0xFF6A635A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Consumer<TranslationViewModel>(
                    builder: (context, viewModel, child) {
                      final output = viewModel.translatedText;
                      return _OutputCard(output: output);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Consumer<TranslationViewModel>(
            builder: (context, viewModel, child) {
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : () => _handleTranslate(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: const Color(0x22000000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: viewModel.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          "Translate",
                          style: GoogleFonts.sora(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TranslationViewModel>();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7E1D8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: 6,
        minLines: 4,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => onSubmit(),
        onChanged: viewModel.updateInput,
        decoration: InputDecoration(
          hintText: "Type the English text you want to translate...",
          hintStyle: GoogleFonts.sora(color: const Color(0xFF9A9A9A)),
          border: InputBorder.none,
        ),
        style: GoogleFonts.sora(
          fontSize: 16,
          height: 1.4,
          color: const Color(0xFF1A1A1A),
        ),
      ),
    );
  }
}

class _OutputCard extends StatelessWidget {
  const _OutputCard({required this.output});

  final String output;

  @override
  Widget build(BuildContext context) {
    final displayText = output.isEmpty ? "Arabic translation" : output;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      constraints: const BoxConstraints(minHeight: 140),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7E1D8)),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          displayText,
          textAlign: TextAlign.center,
          style: GoogleFonts.sora(
            fontSize: 18,
            height: 1.6,
            color: output.isEmpty
                ? const Color(0xFF8A8A8A)
                : const Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }
}
