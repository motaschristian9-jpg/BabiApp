import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../core/theme.dart';

class ChatTab extends StatefulWidget {
  final VoidCallback? onBack;
  const ChatTab({Key? key, this.onBack}) : super(key: key);

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isOtherTyping = false; // Developer utility simulation
  final ImagePicker _picker = ImagePicker();

  // Preset images to easily simulate picture messaging
  final List<Map<String, String>> _presetImages = [
    {"label": "Picnic Date 🧺", "url": "https://images.unsplash.com/photo-1526401485004-46910ecc8e51?q=80&w=600"},
    {"label": "Cozy Evening ☕", "url": "https://images.unsplash.com/photo-1447752875215-b2761acb3c5d?q=80&w=600"},
    {"label": "Beach Sunset 🌅", "url": "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=600"},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(animate: false));
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    if (_scrollController.hasClients) {
      if (animate) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent + 120);
      }
    }
  }

  void _sendMessage(AppState state) {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    state.sendChatMessage(text);
    _msgController.clear();
    
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _pickAndSendPhoto(ImageSource source, AppState state) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image == null) return;

      // Close the bottom sheet immediately
      if (mounted) Navigator.pop(context);

      // Show temporary snackbar about sending progress
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Sending photo... 📤"),
            duration: Duration(seconds: 2),
          ),
        );
      }

      final bytes = await image.readAsBytes();
      final filename = image.name;

      final uploadedUrl = await state.uploadImage(bytes, filename);

      if (uploadedUrl != null) {
        state.sendChatMessage("Sent a photo 📸", imageUrl: uploadedUrl);
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to send photo. Is the server running? 🧐"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Error picking photo for chat: $e");
    }
  }

  void _sendPresetPhoto(AppState state, String url) {
    state.sendChatMessage("Sent a photo 📸", imageUrl: url);
    Navigator.pop(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _showClearConfirmation(BuildContext context, AppState state, bool forEveryone) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.border, width: 2.0)),
        title: Text(forEveryone ? "Delete for everyone? 💔" : "Delete for me? 🧹", style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
        content: Text(
          forEveryone
              ? "This will clear all messages in this conversation for both you and your partner. This action cannot be undone."
              : "This will hide the conversation on your device only. Your partner will still see it.",
          style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (forEveryone) {
                state.clearChatForEveryone();
              } else {
                state.clearChatForMeOnly();
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Conversation cleared! 🧹"),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppTheme.primary,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: forEveryone ? Colors.red : AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 0,
            ),
            child: const Text("Delete", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CouplesStateProvider.of(context);
    final messages = state.chatMessages;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(
            color: AppTheme.border,
            height: 2.0,
          ),
        ),
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.textPrimary, size: 18),
                onPressed: widget.onBack,
              )
            : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: NetworkImage(state.otherUserAvatar),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: state.isPartnerOnline ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.surface, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.otherUserName,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                ),
                Text(
                  state.isPartnerOnline ? "Online • Couples Room" : "Offline",
                  style: TextStyle(
                    fontSize: 10,
                    color: state.isPartnerOnline ? Colors.green : AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppTheme.textPrimary),
            color: AppTheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppTheme.border, width: 1.5)),
            onSelected: (value) {
              if (value == 'clear_everyone') {
                _showClearConfirmation(context, state, true);
              } else if (value == 'clear_me') {
                _showClearConfirmation(context, state, false);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'clear_me',
                child: Text('Delete Chat for Me', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary)),
              ),
              const PopupMenuItem<String>(
                value: 'clear_everyone',
                child: Text(
                  'Clear Chat for Everyone 💔',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat bubbles scrollable area
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              physics: const BouncingScrollPhysics(),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isMe = msg.senderName == state.currentUserName;
                return _buildMessageBubble(msg, isMe, state);
              },
            ),
          ),

          // Typing status indicator
          if (_isOtherTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundImage: NetworkImage(state.otherUserAvatar),
                    radius: 12,
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: AppTheme.bentoDecoration(
                      color: AppTheme.surface,
                      borderRadius: 16,
                      borderWidth: 1.5,
                      hasShadow: false,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        _buildTypingDot(0),
                        const SizedBox(width: 4),
                        _buildTypingDot(150),
                        const SizedBox(width: 4),
                        _buildTypingDot(300),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Text composer bottom area
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 16.0),
            child: SafeArea(
              child: Row(
                children: [
                  // Attachment trigger
                  IconButton(
                    icon: const Icon(Icons.add_photo_alternate_outlined, color: AppTheme.secondary, size: 28),
                    onPressed: () => _showPhotoAttachmentSheet(state),
                  ),
                  
                  // Text input
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(state),
                      decoration: InputDecoration(
                        hintText: "Type a sweet message...",
                        hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        filled: true,
                        fillColor: AppTheme.scaffoldBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppTheme.border, width: 2.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppTheme.border, width: 2.0),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppTheme.primary, width: 2.0),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Send button
                  GestureDetector(
                    onTap: () => _sendMessage(state),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.textPrimary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.textPrimary, width: 2.0),
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isMe, AppState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) ...[
                CircleAvatar(
                  backgroundImage: NetworkImage(state.otherUserAvatar),
                  radius: 12,
                ),
                const SizedBox(width: 8),
              ],
              
              GestureDetector(
                onLongPress: () => _showReactionSheet(msg, state),
                onDoubleTap: () => state.reactToMessage(msg.id, "❤️"),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: isMe
                          ? BoxDecoration(
                              gradient: AppTheme.romanticGradient,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(4),
                              ),
                              border: Border.all(color: AppTheme.textPrimary, width: 2.0),
                            )
                          : AppTheme.bentoDecoration(
                              color: AppTheme.surface,
                              borderRadius: 20,
                              borderColor: AppTheme.border,
                              borderWidth: 2.0,
                              hasShadow: false,
                            ).copyWith(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                                bottomLeft: Radius.circular(4),
                                bottomRight: Radius.circular(20),
                              ),
                            ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (msg.imageUrl != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                msg.imageUrl!,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            msg.content,
                            style: TextStyle(
                              color: isMe ? Colors.white : AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Reaction overlay badge
                    if (msg.reaction != null)
                      Positioned(
                        bottom: -10,
                        right: isMe ? null : -6,
                        left: isMe ? -6 : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.primary, width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0C3E2D27),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          child: Text(
                            msg.reaction!,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          
          // Bubble Timestamp
          Padding(
            padding: EdgeInsets.only(
              top: 4.0, 
              left: isMe ? 0 : 36.0, 
              right: isMe ? 8.0 : 0
            ),
            child: Text(
              "${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}",
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 9, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingDot(int startDelayMs) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.2, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, val, child) {
        return Opacity(
          opacity: val,
          child: Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  void _showPhotoAttachmentSheet(AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Send a Photo 📸",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickAndSendPhoto(ImageSource.gallery, state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.surface,
                          foregroundColor: AppTheme.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: AppTheme.border, width: 2),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.photo_library_rounded, size: 20),
                        label: const Text(
                          "Gallery",
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickAndSendPhoto(ImageSource.camera, state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.surface,
                          foregroundColor: AppTheme.secondary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: AppTheme.border, width: 2),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 20),
                        label: const Text(
                          "Camera",
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: const [
                    Expanded(child: Divider(color: AppTheme.border, thickness: 1.5)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "OR SEND PRESET",
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w900),
                      ),
                    ),
                    Expanded(child: Divider(color: AppTheme.border, thickness: 1.5)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _presetImages.length,
                    itemBuilder: (context, idx) {
                      final img = _presetImages[idx];
                      return GestureDetector(
                        onTap: () => _sendPresetPhoto(state, img["url"]!),
                        child: Container(
                          width: 110,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.border, width: 2),
                            image: DecorationImage(
                              image: NetworkImage(img["url"]!),
                              fit: BoxFit.cover,
                            ),
                          ),
                          alignment: Alignment.bottomCenter,
                          clipBehavior: Clip.antiAlias,
                          child: Container(
                            width: double.infinity,
                            color: Colors.black54,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              img["label"]!,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReactionSheet(ChatMessage msg, AppState state) {
    final isMe = msg.senderName == state.currentUserName;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "React to Message",
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ["❤️", "🥰", "😂", "😮", "😢", "👍"].map((emoji) {
                    return GestureDetector(
                      onTap: () {
                        state.reactToMessage(msg.id, emoji);
                        Navigator.pop(context);
                      },
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 28),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Divider(color: AppTheme.border, thickness: 1.5),
                const SizedBox(height: 12),
                if (isMe)
                  ListTile(
                    leading: const Icon(Icons.undo_rounded, color: Colors.red),
                    title: const Text(
                      "Unsend for Everyone",
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      state.unsendMessageForEveryone(msg.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Message unsent for everyone! 💫")),
                      );
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppTheme.textPrimary),
                  title: const Text(
                    "Delete for Me Only",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    state.deleteMessageForMe(msg.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Message deleted locally! 🧹")),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
