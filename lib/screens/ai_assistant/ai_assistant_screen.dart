import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../services/ai_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({required this.text, required this.isUser, required this.time});
}

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final AIService _ai = AIService();
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<ChatMessage> _messages = [];
  final List<Map<String, String>> _history = [];
  bool _isLoading = false;
  bool _hasApiKey = false;

  final List<String> _quickPrompts = [
    '📄 Documents needed for a property dispute case',
    '⚖️ How to prepare for a criminal bail hearing',
    '👨‍👩‍👧 Steps to file a divorce petition in Karnataka',
    '🏠 RTC extract and how to use it in a case',
    '📋 What to include in a written statement',
    '💰 Court fee calculation for civil cases',
    '🔍 How to draft cross-examination questions',
    '📑 Documents needed for a consumer complaint',
  ];

  @override
  void initState() {
    super.initState();
    _checkApiKey();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkApiKey() async {
    final key = await _ai.getApiKey();
    setState(() => _hasApiKey = key != null && key.isNotEmpty);
    if (_hasApiKey && _messages.isEmpty) {
      _addWelcome();
    }
  }

  void _addWelcome() {
    setState(() {
      _messages.add(ChatMessage(
        text: 'Namaskara! I am **LexAI**, your legal research assistant.\n\nI can help you with:\n• Case preparation & document checklists\n• Karnataka-specific legal procedures\n• Indian law references (IPC, CPC, CrPC)\n• Hearing preparation & arguments\n• Legal drafting guidance\n\nAsk me anything about your cases!',
        isUser: false,
        time: DateTime.now(),
      ));
    });
  }

  Future<void> _send([String? text]) async {
    final msg = (text ?? _inputCtrl.text).trim();
    if (msg.isEmpty || _isLoading) return;

    _inputCtrl.clear();
    setState(() {
      _messages.add(ChatMessage(text: msg, isUser: true, time: DateTime.now()));
      _isLoading = true;
    });
    _scrollToBottom();

    _history.add({'role': 'user', 'content': msg});

    try {
      final response = await _ai.chat(_history);
      _history.add({'role': 'assistant', 'content': response});
      setState(() {
        _messages.add(ChatMessage(text: response, isUser: false, time: DateTime.now()));
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      final errMsg = e.toString().contains('API_KEY_MISSING')
          ? 'Please set your API key in Settings.'
          : e.toString().contains('INVALID_API_KEY')
              ? 'Invalid API key. Please check your key.'
              : e.toString().contains('RATE_LIMITED')
                  ? 'Rate limited. Please wait a moment.'
                  : 'Error: ${e.toString().replaceAll('Exception: ', '')}';
      setState(() {
        _messages.add(ChatMessage(text: errMsg, isUser: false, time: DateTime.now()));
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.gradientGold),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('⚖', style: TextStyle(fontSize: 16))),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LexAI', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('Legal Assistant', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.goldLight)),
              ],
            ),
          ],
        ),
        backgroundColor: AppColors.navyDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: _showApiKeyDialog,
            tooltip: 'API Key Settings',
          ),
          if (_messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: _clearChat,
              tooltip: 'Clear chat',
            ),
        ],
      ),
      body: !_hasApiKey ? _buildSetupScreen() : _buildChat(),
    );
  }

  Widget _buildSetupScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.gradientGold),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 20)],
              ),
              child: const Center(child: Text('⚖', style: TextStyle(fontSize: 48))),
            ).animate().scale(curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              'LexAI — Your Legal Assistant',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            Text(
              'Powered by Claude AI. Enter your Anthropic API key to get legal research assistance, case preparation help, and Karnataka law guidance.',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _showApiKeyDialog,
              icon: const Icon(Icons.key),
              label: Text('Enter API Key', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => _launchUrl('https://console.anthropic.com/'),
              child: Text(
                'Get a free API key at console.anthropic.com',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.gold, decoration: TextDecoration.underline),
              ),
            ).animate().fadeIn(delay: 500.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildChat() {
    return Column(
      children: [
        // Messages
        Expanded(
          child: _messages.isEmpty
              ? _buildEmptyWithSuggestions()
              : ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  itemCount: _messages.length + (_isLoading ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == _messages.length) return _buildTypingIndicator();
                    return _buildMessage(_messages[i], i);
                  },
                ),
        ),

        // Quick prompts (show when no messages)
        if (_messages.length <= 1)
          _buildQuickPrompts(),

        // Input bar
        _buildInputBar(),
      ],
    );
  }

  Widget _buildEmptyWithSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'What can I help you with today?',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildQuickPrompts() {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(bottom: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _quickPrompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => _send(_quickPrompts[i].replaceAll(RegExp(r'^[^\s]+ '), '')),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)],
            ),
            child: Text(
              _quickPrompts[i],
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(ChatMessage msg, int index) {
    final isUser = msg.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.gradientGold),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('⚖', style: TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: msg.text));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Copied!', style: GoogleFonts.poppins()), duration: const Duration(seconds: 1)),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isUser ? AppColors.navy : AppColors.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isUser ? 16 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 16),
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: _buildMessageText(msg.text, isUser),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text('R', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: AppColors.navyDark)),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1);
  }

  Widget _buildMessageText(String text, bool isUser) {
    // Simple markdown-like rendering
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        if (line.startsWith('**') && line.endsWith('**')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              line.replaceAll('**', ''),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isUser ? Colors.white : AppColors.textPrimary,
              ),
            ),
          );
        } else if (line.startsWith('• ') || line.startsWith('- ')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 3, left: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: GoogleFonts.poppins(fontSize: 13, color: isUser ? AppColors.goldLight : AppColors.gold)),
                Expanded(
                  child: Text(
                    line.substring(2),
                    style: GoogleFonts.poppins(fontSize: 13, color: isUser ? Colors.white : AppColors.textPrimary, height: 1.5),
                  ),
                ),
              ],
            ),
          );
        } else if (line.trim().isEmpty) {
          return const SizedBox(height: 4);
        }
        // Handle inline bold
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: _buildInlineText(line, isUser),
        );
      }).toList(),
    );
  }

  Widget _buildInlineText(String text, bool isUser) {
    final boldColor = isUser ? Colors.white : AppColors.textPrimary;
    final normalColor = isUser ? Colors.white.withOpacity(0.9) : AppColors.textPrimary;

    if (!text.contains('**')) {
      return Text(text, style: GoogleFonts.poppins(fontSize: 13, color: normalColor, height: 1.5));
    }

    final parts = text.split('**');
    final spans = <TextSpan>[];
    for (int i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(TextSpan(
        text: parts[i],
        style: TextStyle(
          fontFamily: GoogleFonts.poppins().fontFamily,
          fontSize: 13,
          height: 1.5,
          color: i % 2 == 1 ? boldColor : normalColor,
          fontWeight: i % 2 == 1 ? FontWeight.w700 : FontWeight.w400,
        ),
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.gradientGold),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(child: Text('⚖', style: TextStyle(fontSize: 14))),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
            ),
            child: Row(
              children: [
                Text('Thinking', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(width: 8),
                SizedBox(
                  width: 30,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(3, (i) => Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                    ).animate(onPlay: (c) => c.repeat()).fadeIn(delay: (i * 200).ms).then().fadeOut()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              child: TextField(
                controller: _inputCtrl,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Ask about legal matters, case preparation...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: AppColors.navy, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  filled: true,
                  fillColor: AppColors.background,
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _isLoading ? null : _send,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: _isLoading
                    ? LinearGradient(colors: [AppColors.textSecondary.withOpacity(0.3), AppColors.textSecondary.withOpacity(0.3)])
                    : const LinearGradient(colors: AppColors.gradientNavy),
                shape: BoxShape.circle,
                boxShadow: _isLoading ? [] : [BoxShadow(color: AppColors.navy.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Icon(
                _isLoading ? Icons.hourglass_empty : Icons.send_rounded,
                color: _isLoading ? AppColors.textSecondary : Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showApiKeyDialog() {
    final ctrl = TextEditingController();
    _ai.getApiKey().then((k) {
      if (k != null) ctrl.text = k;
    });

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.key, color: AppColors.gold),
            const SizedBox(width: 8),
            Text('Anthropic API Key', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your Anthropic API key to enable LexAI. Get a free key at console.anthropic.com',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              obscureText: true,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'sk-ant-...',
                prefixIcon: const Icon(Icons.vpn_key_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your key is stored only on this device.',
              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () async {
              final key = ctrl.text.trim();
              if (key.isNotEmpty) {
                await _ai.saveApiKey(key);
                setState(() => _hasApiKey = true);
                if (_messages.isEmpty) _addWelcome();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('API key saved!', style: GoogleFonts.poppins()), backgroundColor: AppColors.success),
                );
              }
            },
            child: Text('Save Key', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Clear Chat', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Start a new conversation?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _messages.clear();
                _history.clear();
              });
              _addWelcome();
              Navigator.pop(context);
            },
            child: Text('Clear', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _launchUrl(String url) {
    // Simple clipboard copy of URL since url_launcher is not added
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('URL copied: $url', style: GoogleFonts.poppins(fontSize: 12)), duration: const Duration(seconds: 3)),
    );
  }
}
