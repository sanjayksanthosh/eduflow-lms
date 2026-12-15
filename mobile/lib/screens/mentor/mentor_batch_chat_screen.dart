import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../repos/mentor_repository.dart';

class MentorBatchChatScreen extends StatefulWidget {
  const MentorBatchChatScreen({super.key, required this.repo, required this.batchId, required this.batchName});
  final MentorRepository repo;
  final String batchId;
  final String batchName;

  @override
  State<MentorBatchChatScreen> createState() => _MentorBatchChatScreenState();
}

class _MentorBatchChatScreenState extends State<MentorBatchChatScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;
  PlatformFile? _picked;

  @override
  void initState() { super.initState(); _loadMessages(); }
  @override
  void dispose() { _msgController.dispose(); _scrollController.dispose(); super.dispose(); }

  Future<void> _loadMessages() async {
    setState(() { _loading = true; _error = null; });
    try {
      final msgs = await widget.repo.messages(widget.batchId);
      if (!mounted) return;
      setState(() { _messages = msgs; _loading = false; });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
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
        final up = await widget.repo.uploadChatAttachment(filename: _picked!.name, bytes: _picked!.bytes!);
        attachmentUrl = up['url']?.toString();
      }
      final msg = await widget.repo.sendMessage(widget.batchId, content: text, attachmentUrl: attachmentUrl);
      if (!mounted) return;
      _msgController.clear();
      setState(() { _picked = null; _messages = [..._messages, msg]; _sending = false; });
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
      appBar: AppBar(title: Text('Chat · ${widget.batchName}'), actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadMessages)]),
      body: Column(children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.danger), textAlign: TextAlign.center), const SizedBox(height: 12), ElevatedButton(onPressed: _loadMessages, child: const Text('Retry'))])))
                  : _messages.isEmpty
                      ? Center(child: Text('No messages yet.\nSay hello or share a file!', style: AppTextStyles.caption, textAlign: TextAlign.center))
                      : ListView.builder(controller: _scrollController, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), itemCount: _messages.length, itemBuilder: (context, i) => _MessageBubble(message: _messages[i])),
        ),
        if (_picked != null)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            color: AppColors.background,
            child: Row(children: [const Icon(Icons.attach_file, size: 16, color: AppColors.muted), const SizedBox(width: 6), Expanded(child: Text(_picked!.name, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis)), IconButton(icon: const Icon(Icons.close, size: 18), onPressed: _sending ? null : () => setState(() => _picked = null))]),
          ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.line))),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.attach_file_rounded, color: AppColors.muted), onPressed: _sending ? null : _pickFile),
              Expanded(child: TextField(controller: _msgController, minLines: 1, maxLines: 4, textInputAction: TextInputAction.send, onSubmitted: (_) => _send(), decoration: const InputDecoration(hintText: 'Type a message…', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10)))),
              const SizedBox(width: 4),
              IconButton(onPressed: _sending ? null : _send, icon: _sending ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded, color: AppColors.primary)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;
  bool _isImage(String url) => RegExp(r'\.(jpg|jpeg|png|gif|webp|bmp|svg|heic|heif)(\?|$)', caseSensitive: false).hasMatch(url);
  Future<void> _open(String url) async { final uri = Uri.tryParse(url); if (uri == null) return; await launchUrl(uri, mode: LaunchMode.externalApplication); }
  @override
  Widget build(BuildContext context) {
    final name = (message.senderName != null && message.senderName!.isNotEmpty) ? message.senderName! : 'User';
    final role = message.senderRole ?? '';
    final time = _fmtTime(message.createdAt);
    final attachment = message.attachmentUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 16, backgroundColor: AppColors.accentSoft, child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w700))),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Text(name, style: AppTextStyles.bodyStrong), if (role.isNotEmpty) ...[const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(6)), child: Text(role, style: const TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.w600)))], const Spacer(), if (time.isNotEmpty) Text(time, style: AppTextStyles.caption)]),
          const SizedBox(height: 4),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (message.content.trim().isNotEmpty) Text(message.content, style: AppTextStyles.body),
            if (attachment != null && attachment.isNotEmpty) ...[
              if (message.content.trim().isNotEmpty) const SizedBox(height: 8),
              if (_isImage(attachment))
                GestureDetector(onTap: () => _open(attachment), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(attachment, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (a,b,c) => _AttachmentLink(url: attachment, onTap: () => _open(attachment)))))
              else
                _AttachmentLink(url: attachment, onTap: () => _open(attachment)),
            ],
          ])),
        ])),
      ]),
    );
  }
  String _fmtTime(String iso) {
    try { final dt = DateTime.parse(iso).toLocal(); final now = DateTime.now(); final diff = now.difference(dt); if (diff.inMinutes < 1) return 'now'; if (diff.inHours < 1) return '${diff.inMinutes}m ago'; if (diff.inDays < 1) return '${diff.inHours}h ago'; return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}'; } catch (_) { return ''; }
  }
}

class _AttachmentLink extends StatelessWidget {
  const _AttachmentLink({required this.url, required this.onTap});
  final String url; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final name = Uri.tryParse(url)?.pathSegments.isNotEmpty == true ? Uri.parse(url).pathSegments.last : 'Open attachment';
    return InkWell(onTap: onTap, child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.insert_drive_file_outlined, size: 18, color: AppColors.primary), const SizedBox(width: 6), Flexible(child: Text(name, style: AppTextStyles.caption.copyWith(color: AppColors.primary, decoration: TextDecoration.underline), overflow: TextOverflow.ellipsis))]));
  }
}
