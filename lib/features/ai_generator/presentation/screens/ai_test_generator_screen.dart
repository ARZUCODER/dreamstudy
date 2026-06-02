import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../my_tests/presentation/providers/my_tests_provider.dart';
import '../providers/ai_test_generator_provider.dart';

class AiTestGeneratorScreen extends ConsumerStatefulWidget {
  const AiTestGeneratorScreen({super.key});

  @override
  ConsumerState<AiTestGeneratorScreen> createState() => _AiTestGeneratorScreenState();
}

class _AiTestGeneratorScreenState extends ConsumerState<AiTestGeneratorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _topicController = TextEditingController();
  double _questionCount = 5;
  String _testType = "Asosiy";
  Uint8List? _selectedImageBytes;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() => _selectedImageBytes = null);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(aiTestGeneratorProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _subjectController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _selectedImageBytes = bytes);
    }
  }

  void _generate() {
    FocusScope.of(context).unfocus();
    if (_subjectController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fanni kiritishingiz shart!"), backgroundColor: Color(0xFFF43F5E)));
      return;
    }

    String mode = "topic";
    if (_tabController.index == 1) mode = "test_image";
    if (_tabController.index == 2) mode = "note_image";

    if ((mode == "test_image" || mode == "note_image") && _selectedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rasm yuklashingiz shart!"), backgroundColor: Color(0xFFF43F5E)));
      return;
    }

    ref.read(aiTestGeneratorProvider.notifier).generateTest(
      subject: _subjectController.text.trim(),
      topic: _topicController.text.trim(),
      type: _testType,
      count: _questionCount.toInt(),
      mode: mode,
      imageBytes: _selectedImageBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiTestGeneratorProvider);

    ref.listen(aiTestGeneratorProvider, (previous, next) {
      if (next is AsyncData && next.value != null) {
        ref.read(myTestsProvider.notifier).saveTest(next.value!);
        context.pushReplacement('/share', extra: next.value!);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children:[
            const Icon(Icons.auto_awesome, color: Color(0xFF38BDF8)),
            const SizedBox(width: 8),
            Text("AI Test Yaratish", style: AppTextStyles.h2.copyWith(color: Colors.white)),
          ],
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: aiState.when(
        data: (_) => _buildForm(),
        loading: () => _buildLoading(),
        error: (err, stack) => _buildError(err.toString()),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      children:[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          color: const Color(0xFFF59E0B).withOpacity(0.15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              const Text("👑", style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Sinov muddati: AI xizmatlari hozircha cheksiz va bepul!",
                  style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFFFCD34D), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF38BDF8),
          unselectedLabelColor: const Color(0xFF94A3B8),
          indicatorColor: const Color(0xFF38BDF8),
          dividerColor: const Color(0xFF334155),
          tabs: const[
            Tab(icon: Icon(Icons.text_fields_rounded), text: "Mavzu"),
            Tab(icon: Icon(Icons.document_scanner_rounded), text: "Test Rasm"),
            Tab(icon: Icon(Icons.menu_book_rounded), text: "Ma'ruza Rasm")
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                _buildSectionTitle("Fan nomi"),
                _buildTextField(_subjectController, "Masalan: Tarix, Matematika", Icons.science_rounded),
                const SizedBox(height: 24),

                _buildSectionTitle("Fan turi"),
                Row(
                  children:[
                    Expanded(
                        child: RadioListTile<String>(
                          title: const Text("Asosiy", style: TextStyle(color: Colors.white)),
                          value: "Asosiy",
                          groupValue: _testType,
                          onChanged: (v) => setState(() => _testType = v!),
                          activeColor: const Color(0xFF38BDF8),
                          contentPadding: EdgeInsets.zero,
                        )
                    ),
                    Expanded(
                        child: RadioListTile<String>(
                          title: const Text("Majburiy", style: TextStyle(color: Colors.white)),
                          value: "Majburiy",
                          groupValue: _testType,
                          onChanged: (v) => setState(() => _testType = v!),
                          activeColor: const Color(0xFF38BDF8),
                          contentPadding: EdgeInsets.zero,
                        )
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _buildSectionTitle("Savollar soni: ${_questionCount.toInt()} ta"),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: const Color(0xFF38BDF8),
                    inactiveTrackColor: const Color(0xFF334155),
                    thumbColor: const Color(0xFF38BDF8),
                    overlayColor: const Color(0xFF38BDF8).withOpacity(0.2),
                    valueIndicatorColor: const Color(0xFF38BDF8),
                    valueIndicatorTextStyle: const TextStyle(color: Colors.white),
                  ),
                  child: Slider(
                      value: _questionCount,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: _questionCount.toInt().toString(),
                      onChanged: (v) => setState(() => _questionCount = v)
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 300,
                  child: TabBarView(
                    controller: _tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children:[
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children:[
                            _buildSectionTitle("Mavzu"),
                            _buildTextField(_topicController, "Masalan: Amir Temur davlati", Icons.topic_rounded),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children:[
                                _buildPromptChip("Ikkinchi jahon urushi"),
                                _buildPromptChip("Logarifm qiyin masalalar"),
                                _buildPromptChip("O'zbekiston iqlimi"),
                              ],
                            )
                          ]
                      ),
                      _buildImagePickerBox("Test savollari rasmini yuklang", Icons.document_scanner_rounded),
                      _buildImagePickerBox("Ma'ruza matni rasmini yuklang", Icons.menu_book_rounded),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _generate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      shadowColor: const Color(0xFF38BDF8).withOpacity(0.5),
                      elevation: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const[
                        Icon(Icons.auto_awesome, color: Colors.white),
                        SizedBox(width: 8),
                        Text("Sehrni Boshlash", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ).animate().scale(delay: const Duration(milliseconds: 200)),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon) {
    return TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
          prefixIcon: Icon(icon, color: const Color(0xFF38BDF8)),
          filled: true,
          fillColor: const Color(0xFF1E293B),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 2)),
        )
    );
  }

  Widget _buildPromptChip(String text) {
    return InkWell(
      onTap: () {
        _topicController.text = text;
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5)),
        ),
        child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF38BDF8))),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(title, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold))
    );
  }

  Widget _buildImagePickerBox(String text, IconData icon) {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            border: Border.all(color: const Color(0xFF38BDF8), width: 2, style: BorderStyle.solid),
            borderRadius: BorderRadius.circular(24),
            boxShadow:[BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.1), blurRadius: 20)]
        ),
        child: _selectedImageBytes != null
            ? ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover))
            : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF38BDF8).withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, size: 50, color: const Color(0xFF38BDF8)),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: const Duration(seconds: 1), begin: const Offset(1, 1), end: const Offset(1.1, 1.1)),
              const SizedBox(height: 16),
              Text(text, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold))
            ]
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children:[
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow:[BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.5), blurRadius: 40, spreadRadius: 10)]
            ),
            child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 4),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: const Duration(milliseconds: 1500)),
          const SizedBox(height: 40),
          Text("Gemini 2.5 Flash ulanmoqda...", style: AppTextStyles.h2.copyWith(color: Colors.white)).animate(onPlay: (c) => c.repeat()).fadeIn(duration: const Duration(milliseconds: 800)).fadeOut(delay: const Duration(milliseconds: 800)),
          const SizedBox(height: 12),
          const Text("Yangi test yaratilmoqda...", style: TextStyle(color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:[
            const Icon(Icons.error_outline_rounded, color: Color(0xFFF43F5E), size: 80),
            const SizedBox(height: 24),
            Text("Xatolik yuz berdi", style: AppTextStyles.h1.copyWith(color: Colors.white)),
            const SizedBox(height: 12),
            Text(error.replaceAll("Exception:", "").trim(), textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8))),
            const SizedBox(height: 40),
            ElevatedButton.icon(
                onPressed: () => ref.read(aiTestGeneratorProvider.notifier).reset(),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF43F5E), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: const Text("Qaytadan urinib ko'rish", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
            )
          ],
        ),
      ),
    );
  }
}