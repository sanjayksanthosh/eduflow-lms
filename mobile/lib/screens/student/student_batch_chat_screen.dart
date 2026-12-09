import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../repos/student_repository.dart';

class StudentBatchChatScreen extends StatefulWidget {
  const StudentBatchChatScreen({super.key, required this.repo});

  final StudentRepository repo;

  @override
  State<StudentBatchChatScreen> createState() => _StudentBatchChatScreenState();
}

class _StudentBatchChatScreenState extends State<StudentBatchChatScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;
  PlatformFile? _picked;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final msgs = await widget.repo.messages();
      if (!mounted) return;
      setState(() {
        _messages = msgs;
        _loading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickFile() async {
    final res = await FilePicker.platform.pickFiles(withData: true);
    if (res == null || res.files.isEmpty) return;
    final f = res.files.single;
    if (f.bytes == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not read file bytes.')));
      return;
    }
    setState(() => _picked = f);
  }

  Future<void> _send() async {
    final text = _msgController.text.trim();
    if ((text.isEmpty && _picked == null) || _sending) return;
    setState(() => _sending = true);
    try {
      String? attachmentUrl;
      if (_picked != null) {
        final up = await widget.repo.uploadChatAttachment(
          filename: _picked!.name,
          bytes: _picked!.bytes!,
        );
        attachmentUrl = up['url']?.toString();
      }
      final msg = await widget.repo.sendMessage(content: text, attachmentUrl: attachmentUrl);
      if (!mounted) return;
      _msgController.clear();
      setState(() {
        _picked = null;
        _messages = [..._messages, msg];
        _sending = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Chat'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadMessages),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.danger), textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              ElevatedButton(onPressed: _loadMessages, child: const Text('Retry')),
                            ],
                          ),
                        ),
                      )
                    : _messages.isEmpty
                        ? Center(
                            child: Text('No messages yet.\nSay hello or share a file!', style: AppTextStyles.caption, textAlign: TextAlign.center),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(12),
                            itemCount: _messages.length,
                            itemBuilder: (context, i) {
                              final m = _messages[i];
                              return _MessageBubble(message: m);
                            },
                          ),
          ),
          if (_picked != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              color: AppColors.surface,
              child: Row(
                children: [
                  const Icon(Icons.attach_file_rounded, size: 16, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Expanded(child: Text(_picked!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: _sending ? null : () => setState(() => _picked = null),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, -2))],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file_rounded),
                    onPressed: _sending ? null : _pickFile,
                    tooltip: 'Attach file/photo/doc',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Message your batch...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  bool _isImage(String url) => RegExp(r'\.(jpg|jpeg|png|gif|webp|bmp|svg|heic|heif)(\?|$)', caseSensitive: false).hasMatch(url);

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final name = (message.senderName != null && message.senderName!.isNotEmpty) ? message.senderName! : 'User';
    final role = message.senderRole ?? '';
    final time = _fmtTime(message.createdAt);
    final attachment = message.attachmentUrl;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.accentSoft,
            child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: AppTextStyles.bodyStrong),
                    if (role.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(6)),
                        child: Text(role, style: const TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ),
                    ],
                    const Spacer(),
                    if (time.isNotEmpty) Text(time, style: AppTextStyles.caption),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.content.trim().isNotEmpty)
                        Text(message.content, style: AppTextStyles.body),
                      if (attachment != null && attachment.isNotEmpty) ...[
                        if (message.content.trim().isNotEmpty) const SizedBox(height: 8),
                        if (_isImage(attachment))
                          GestureDetector(
                            onTap: () => _open(attachment),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                attachment,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (a, b, c) => _AttachmentLink(url: attachment, onTap: () => _open(attachment)),
                              ),
                            ),
                          )
                        else
                          _AttachmentLink(url: attachment, onTap: () => _open(attachment)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'now';
      if (diff.inHours < 1) return '${diff.inMinutes}m ago';
      if (diff.inDays < 1) return '${diff.inHours}h ago';
      return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }
}

class _AttachmentLink extends StatelessWidget {
  const _AttachmentLink({required this.url, required this.onTap});
  final String url;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = Uri.tryParse(url)?.pathSegments.isNotEmpty == true ? Uri.parse(url).pathSegments.last : 'Open attachment';
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.attach_file_rounded, size: 16, color: AppColors.accent),
          const SizedBox(width: 4),
          Flexible(child: Text(name, style: AppTextStyles.caption.copyWith(color: AppColors.accent, decoration: TextDecoration.underline), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

