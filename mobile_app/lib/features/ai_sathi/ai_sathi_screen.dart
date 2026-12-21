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
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final showMains = state.activeExamHasDescriptive ||
            widget.initialMode == 'mains_eval';
        final effectiveMode =
            (!showMains && _mode == 'mains_eval') ? 'doubt' : _mode;
        final modes = [
          ('doubt', state.tr('প্রশ্ন ও ডাউট', 'Doubt Chat')),
          ('study_plan', state.tr('স্টাডি প্ল্যান', 'Study Plan')),
          ('photo', state.tr('ফটো সল্ভ', 'Photo Solve')),
          if (showMains)
            ('mains_eval', state.tr('মেইনস মূল্যায়ন', 'Mains Grader')),
        ];
        final quickChips = [
          state.tr(
            'আমার দুর্বল টপিক ও স্পিড বিশ্লেষণ করো',
            'Analyze my weak topics & speed',
          ),
          state.tr(
            'নেগেটিভ মার্কস কমিয়ে একুরেসি কীভাবে বাড়াবো?',
            'How to cut negative marks?',
          ),
          state.tr(
            'ট্রেন ও গতির শর্টকাট ফর্মুলা বাংলায় বোঝাও',
            'Explain train speed shortcut in বাংলা',
          ),
          state.tr(
            'WBCS-এর জন্য ৫টি গুরুত্বপূর্ণ প্রকল্প বলো',
            'List 5 key WB Govt Schemes',
          ),
          showMains
              ? state.tr(
                  'ক্লার্কশিপ পার্ট-২ রিপোর্ট লেখার নিয়ম দাও',
                  'Clerkship Part-II report format',
                )
              : state.tr(
                  '${state.activePreset.titleBn}-এ নম্বর বাড়ানোর উপায় বলো',
                  'How to boost ${state.activePreset.titleEn} score?',
                ),
        ];
        final weakTopic = state.weakestTopics.isNotEmpty
            ? state.weakestTopics.first
            : null;
        final slowTopic = state.slowestTopics.isNotEmpty
            ? state.slowestTopics.first
            : null;
        final focusHeadline = weakTopic != null
            ? state.tr(
                'দুর্বল: ${weakTopic.topic} (${weakTopic.accuracyPercent.toStringAsFixed(0)}%) • সময়: ${slowTopic?.avgSecondsPerQ.toStringAsFixed(0) ?? '--'}s/Q',
                'Weakest: ${weakTopic.topic} (${weakTopic.accuracyPercent.toStringAsFixed(0)}%) • ${slowTopic?.avgSecondsPerQ.toStringAsFixed(0) ?? '--'}s/Q',
              )
            : state.tr(
                'টার্গেট ফোকাস: পশ্চিমবঙ্গ ভূগোল ও পাটিগণিত',
                'Focus Area: WB Geography & Arithmetic',
              );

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
                              state.tr('সাথী স্টাডি মেন্টর', 'Sathi Study Mentor'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${state.activePreset.titleEn} • ${state.tr('স্টাডি কোচ', 'Study Coach')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                          selected: effectiveMode == m.$1,
                          onSelected: (_) => setState(() => _mode = m.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Live Study Plan & Telemetry Coach Card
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
                                '${state.tr('স্টাডি কোচ', 'Study Coach')} • ${state.activePreset.titleEn} (${state.weeklyAccuracyPercent.toStringAsFixed(0)}%)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                focusHeadline,
                                maxLines: 3,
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
                          child: Text(state.tr('৭ দিনের প্ল্যান', '7-Day Plan')),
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
                        tooltip: state.tr('ছবি থেকে সমাধান', 'Solve by Photo'),
                        onPressed: _pickPhotoDoubt,
                        icon: const Icon(Icons.camera_alt_outlined),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          decoration: InputDecoration(
                            hintText: state.tr(
                              'বাংলা বা ইংরেজিতে প্রশ্ন লিখুন...',
                              'Ask doubt in English or বাংলা...',
                            ),
                          ),
                          onSubmitted: _sendMessage,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: state.tr('পাঠান', 'Send message'),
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
      },
    );
  }
}
