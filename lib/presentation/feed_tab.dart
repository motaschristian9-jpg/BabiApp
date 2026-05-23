import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../core/theme.dart';

class FeedTab extends StatefulWidget {
  final VoidCallback? onChatOpen;
  const FeedTab({Key? key, this.onChatOpen}) : super(key: key);

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  final TextEditingController _postController = TextEditingController();
  final Map<String, TextEditingController> _commentControllers = {};
  String? _selectedPresetUrl;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  // Preset couples images for easy local testing
  final List<Map<String, String>> _presetImages = [
    {"label": "Sunset Beach 🌅", "url": "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=600"},
    {"label": "Rooftop Cafe ☕", "url": "https://images.unsplash.com/photo-1526401485004-46910ecc8e51?q=80&w=600"},
    {"label": "Cozy Picnic 🧺", "url": "https://images.unsplash.com/photo-1464366400600-7168b8af9bc3?q=80&w=600"},
    {"label": "Amusement Park 🎡", "url": "https://images.unsplash.com/photo-1513885535751-8b9238bd345a?q=80&w=600"},
  ];

  @override
  void dispose() {
    _postController.dispose();
    for (var controller in _commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, AppState state) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image == null) return;

      setState(() {
        _isUploading = true;
      });

      final bytes = await image.readAsBytes();
      final filename = image.name;

      final uploadedUrl = await state.uploadImage(bytes, filename);

      setState(() {
        _isUploading = false;
        if (uploadedUrl != null) {
          _selectedPresetUrl = uploadedUrl;
        }
      });
      
      if (uploadedUrl == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to upload image. Is the server running? 🧐"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _submitPost(AppState state) {
    final content = _postController.text.trim();
    if (content.isEmpty && _selectedPresetUrl == null) return;
    
    state.createPost(content, imageUrl: _selectedPresetUrl);
    
    _postController.clear();
    setState(() {
      _selectedPresetUrl = null;
    });

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Memory shared to our feed! 💖"),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.textPrimary, width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CouplesStateProvider.of(context);
    final posts = state.posts;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text("Our Feed 💖"),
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
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          physics: const BouncingScrollPhysics(),
          children: [
            // 1. Bento Memory Composer (Post Box)
            _buildPostComposer(state),
            const SizedBox(height: 16),

            // 2. Feed Title / Divider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
              child: Row(
                children: const [
                  Text(
                    "Shared Memories 📸",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Divider(color: AppTheme.border, thickness: 2.0),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // 3. Post Lists
            if (posts.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
                child: Column(
                  children: const [
                    Icon(Icons.photo_library_outlined, size: 48, color: AppTheme.textSecondary),
                    SizedBox(height: 12),
                    Text(
                      "No memories shared yet!\nStart sharing your adventures above.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.w700),
                    )
                  ],
                ),
              )
            else
              ...posts.map((post) => _buildPostCard(post, state)).toList(),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // BENTO MEMORY COMPOSER
  Widget _buildPostComposer(AppState state) {
    return Container(
      decoration: AppTheme.bentoDecoration(
        color: AppTheme.primaryLight,
        borderColor: AppTheme.primary.withOpacity(0.5),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(state.currentUserAvatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Share a memory, ${state.currentUserName}! ✨",
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _postController,
            maxLines: 3,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: "What are we up to? Share something cute...",
              hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.primary, width: 2.0),
              ),
              fillColor: AppTheme.surface,
              filled: true,
            ),
          ),
          const SizedBox(height: 12),
          
          // Uploading loading indicator
          if (_isUploading)
            Container(
              height: 160,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: AppTheme.bentoDecoration(
                color: AppTheme.surface,
                borderColor: AppTheme.border,
                borderWidth: 2,
                hasShadow: false,
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 3),
                    SizedBox(height: 12),
                    Text(
                      "Uploading your sweet memory... 📸",
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                    )
                  ],
                ),
              ),
            ),

          // Image upload preview
          if (_selectedPresetUrl != null)
            Stack(
              children: [
                Container(
                  height: 160,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border, width: 2),
                    image: DecorationImage(
                      image: NetworkImage(_selectedPresetUrl!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPresetUrl = null),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xD9000000), // black85 equivalent
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Photo attachment button
              ElevatedButton.icon(
                onPressed: () => _showPhotoSelectorSheet(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.surface,
                  foregroundColor: AppTheme.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppTheme.border, width: 1.5),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                label: const Text(
                  "Add Photo",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ),

              // Submit button
              ElevatedButton(
                onPressed: () => _submitPost(state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppTheme.textPrimary, width: 2),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text(
                  "Share Memory",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPhotoSelectorSheet() {
    final state = CouplesStateProvider.of(context);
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
                  "Select a Memory Photo 📸",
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
                        onPressed: () {
                          Navigator.pop(context);
                          _pickImage(ImageSource.gallery, state);
                        },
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
                        onPressed: () {
                          Navigator.pop(context);
                          _pickImage(ImageSource.camera, state);
                        },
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
                        "OR CHOOSE PRESET",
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
                        onTap: () {
                          setState(() {
                            _selectedPresetUrl = img["url"];
                          });
                          Navigator.pop(context);
                        },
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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

  // BENTO POST CARD
  Widget _buildPostCard(Post post, AppState state) {
    final hasLiked = post.likes.contains(state.currentUserName);
    
    if (!_commentControllers.containsKey(post.id)) {
      _commentControllers[post.id] = TextEditingController();
    }
    final commentCtrl = _commentControllers[post.id]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(post.authorAvatar),
                  radius: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(post.timestamp),
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Post Content
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
              child: Text(
                post.content,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          // Post Photo
          if (post.imageUrl != null)
            GestureDetector(
              onTap: () => _showFullscreenImage(context, post.imageUrl!),
              child: Container(
                height: 240,
                decoration: BoxDecoration(
                  border: const Border(
                    top: BorderSide(color: AppTheme.border, width: 2),
                    bottom: BorderSide(color: AppTheme.border, width: 2),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(post.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

          // Post Interaction Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Heart Like Button
                GestureDetector(
                  onTap: () => state.toggleLike(post.id),
                  child: Row(
                    children: [
                      AnimatedScale(
                        scale: hasLiked ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          hasLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: hasLiked ? AppTheme.primary : AppTheme.textSecondary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "${post.likes.length} ${post.likes.length == 1 ? 'like' : 'likes'}",
                        style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                // Comments Label
                Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.textSecondary, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      "${post.comments.length} ${post.comments.length == 1 ? 'comment' : 'comments'}",
                      style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(color: AppTheme.border, thickness: 2.0, height: 1),

          // Comments Thread List
          if (post.comments.isNotEmpty)
            Container(
              color: AppTheme.scaffoldBackground.withOpacity(0.5),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: post.comments.length,
                itemBuilder: (context, idx) {
                  final c = post.comments[idx];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundImage: NetworkImage(c.authorAvatar),
                          radius: 12,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 12.5, height: 1.3),
                                  children: [
                                    TextSpan(
                                      text: "${c.authorName}  ",
                                      style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    TextSpan(
                                      text: c.content,
                                      style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(c.timestamp),
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          const Divider(color: AppTheme.border, thickness: 1.5, height: 1),

          // Add a Comment Box
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(state.currentUserAvatar),
                  radius: 14,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: commentCtrl,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: "Add a comment...",
                      hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppTheme.primary, width: 2.0),
                      ),
                      fillColor: AppTheme.scaffoldBackground,
                      filled: true,
                    ),
                    onSubmitted: (val) {
                      if (val.trim().isEmpty) return;
                      state.addComment(post.id, val);
                      commentCtrl.clear();
                      FocusScope.of(context).unfocus();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppTheme.primary, size: 20),
                  onPressed: () {
                    if (commentCtrl.text.trim().isEmpty) return;
                    state.addComment(post.id, commentCtrl.text);
                    commentCtrl.clear();
                    FocusScope.of(context).unfocus();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFullscreenImage(BuildContext context, String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.network(imageUrl),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) {
      return "just now";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes}m ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours}h ago";
    } else {
      return "${dt.month}/${dt.day} at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
    }
  }
}
