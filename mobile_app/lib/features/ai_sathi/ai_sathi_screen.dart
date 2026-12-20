import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../shared/widgets.dart';

class _ChatMessage {
  final bool isUser;
  final String text;
  final String? tag;

  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.tag,
  });
}

class AiSathiScreen extends StatefulWidget {
  final String? initialPrompt;
  final String initialMode;

  const AiSathiScreen({
    super.key,
    this.initialPrompt,
    this.initialMode = 'doubt',
  });

  @override
  State<AiSathiScreen> createState() => _AiSathiScreenState();
}

class _AiSathiScreenState extends State<AiSathiScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();
  late String _mode = widget.initialMode; // doubt | study_plan | photo | mains_eval
  bool _sending = false;
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      isUser: false,
      tag: 'Sathi Mentor',
      text:
          'নমস্কার! আমি আপনার Sathi Mentor। WBCS, WBP, Food SI, Clerkship, ANM & GNM বা Primary TET-এর যেকোনো প্রশ্ন জিজ্ঞাসা করুন — অঙ্কের জন্য exam-hall শর্টকাট এবং GK, ইংরেজি, রিজনিং ও বিজ্ঞানের পরিষ্কার ও নির্ভুল ব্যাখ্যা পাবেন।',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendMessage(widget.initialPrompt!);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _sendMessage(String text, {String? imgB64, String? mime}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && imgB64 == null) return;

    _inputController.clear();
    setState(() {
      _messages.add(
        _ChatMessage(
          isUser: true,
          text: trimmed.isEmpty ? '[Uploaded Question Photo]' : trimmed,
        ),
      );
      _sending = true;
    });
    _scrollToBottom();

    final reply = await AppState.instance.askAiSathi(
      prompt: trimmed.isEmpty ? 'Solve this question photo step-by-step.' : trimmed,
      mode: _mode,
      imageBase64: imgB64,
      imageMimeType: mime,
    );

    if (!mounted) return;
    setState(() {
      _sending = false;
      _messages.add(_ChatMessage(isUser: false, tag: 'Sathi Mentor', text: reply));
    });
    _scrollToBottom();
  }

  Future<void> _pickPhotoDoubt() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final b64 = base64Encode(bytes);
    setState(() => _mode = 'photo');
    await _sendMessage(
      'Solve this West Bengal exam question step-by-step in Bengali & English (use a shortcut formula only if it is a Mathematics problem; otherwise explain the core concept and facts).',
      imgB64: b64,
      mime: 'image/jpeg',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final modes = [
      ('doubt', 'Doubt Chat'),
      ('study_plan', 'Study Plan'),
      ('photo', 'Photo Solve'),
      ('mains_eval', 'Mains Grader'),
    ];
    final quickChips = [
      'Analyze my weak topics & speed',
      'How do I boost accuracy & cut negatives?',
      'Explain train speed shortcut in বাংলা',
      'List 5 key WB Govt Schemes for WBCS',
      'Check my Clerkship Part-II report draft',
    ];
    final weakTopic = state.weakestTopics.isNotEmpty
        ? state.weakestTopics.first
        : null;
    final slowTopic = state.slowestTopics.isNotEmpty
        ? state.slowestTopics.first
        : null;
    final focusHeadline = weakTopic != null
        ? 'Weakest: ${weakTopic.topic} (${weakTopic.accuracyPercent.toStringAsFixed(0)}%) • Slowest: ${slowTopic?.avgSecondsPerQ.toStringAsFixed(0) ?? '--'}s/Q'
        : 'Weak Area: WB Geography & Arithmetic';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.indigoTintFor(context),
                    child: Icon(Icons.school_outlined, color: AppColors.primaryFor(context)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sathi Study Mentor',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          'WBCS & WBP Smart Coach',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  const LanguageTogglePill(),
                ],
              ),
            ),

            // Mode Switcher
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: modes.map((m) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(m.$2),
                      selected: _mode == m.$1,
                      onSelected: (_) => setState(() => _mode = m.$1),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Live AI Study Plan & Telemetry Coach Card
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bengalIndigo,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Study Coach • ${state.activePreset.titleEn} (${state.weeklyAccuracyPercent.toStringAsFixed(0)}% Acc)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            focusHeadline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.reviewAmber,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () {
                        setState(() => _mode = 'study_plan');
                        _sendMessage(
                          'Analyze my weak subjects, weak topics, fastest vs slowest topics, and build a 7-day study & accuracy plan for ${state.activePreset.titleEn}.',
                        );
                      },
                      child: const Text('7-Day Plan'),
                    ),
                  ],
                ),
              ),
            ),

            // Chat Thread
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _messages.length + (_sending ? 1 : 0),
                itemBuilder: (context, idx) {
                  if (_sending && idx == _messages.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: LinearProgressIndicator(minHeight: 3),
                    );
                  }
                  final msg = _messages[idx];
                  return Align(
                    alignment: msg.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.84,
                      ),
                      decoration: BoxDecoration(
                        color: msg.isUser
                            ? AppColors.bengalIndigo
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        border: msg.isUser
                            ? null
                            : Border.all(color: AppColors.borderFor(context)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (msg.tag != null) ...[
                            Text(
                              msg.tag!,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: AppColors.amberFor(context)),
                            ),
                            const SizedBox(height: 6),
                          ],
                          SelectableText(
                            msg.text,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: msg.isUser
                                      ? Colors.white
                                      : AppColors.inkFor(context),
                                  fontSize: 15,
                                  height: 1.55,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Quick Prompt Chips
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: quickChips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(quickChips[i], style: const TextStyle(fontSize: 12)),
                  onPressed: () => _sendMessage(quickChips[i]),
                ),
              ),
            ),

            // Composer Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Solve by Photo',
                    onPressed: _pickPhotoDoubt,
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      decoration: const InputDecoration(
                        hintText: 'Ask doubt in বাংলা / EN...',
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: _sending
                        ? null
                        : () => _sendMessage(_inputController.text),
                    icon: const Icon(Icons.send_rounded),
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
