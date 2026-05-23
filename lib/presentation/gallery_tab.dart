import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../core/theme.dart';

class GalleryTab extends StatefulWidget {
  const GalleryTab({Key? key}) : super(key: key);

  @override
  State<GalleryTab> createState() => _GalleryTabState();
}

class _GalleryTabState extends State<GalleryTab> {
  String _activeFilter = "All"; // "All", "Favorites"
  
  @override
  Widget build(BuildContext context) {
    final state = CouplesStateProvider.of(context);
    
    // Filter posts that contain media (images)
    final allMedia = state.posts.where((p) => p.imageUrl != null).toList();
    
    // Apply filters
    final mediaPosts = allMedia.where((p) {
      if (_activeFilter == "Favorites") {
        return p.likes.isNotEmpty;
      }
      return true;
    }).toList();

    // Group posts by Month/Year for clean layout
    final Map<String, List<Post>> groupedMedia = {};
    for (var post in mediaPosts) {
      final dt = post.timestamp;
      final key = _getMonthYearKey(dt);
      if (!groupedMedia.containsKey(key)) {
        groupedMedia[key] = [];
      }
      groupedMedia[key]!.add(post);
    }

    final groupKeys = groupedMedia.keys.toList();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text("Our Gallery 🎨"),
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
            // Filter row
            Row(
              children: [
                _buildFilterChip("All", allMedia.length),
                const SizedBox(width: 10),
                _buildFilterChip("Favorites", allMedia.where((p) => p.likes.isNotEmpty).length),
              ],
            ),
            const SizedBox(height: 16),

            // Empty state if no media
            if (mediaPosts.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
                decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.photo_library_outlined,
                      size: 56,
                      color: AppTheme.textSecondary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "No memories in this tab! ✨",
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Shared photos from your feed will automatically stream here.",
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              // Grouped Chronological Galleries
              ...groupKeys.map((key) {
                final postsForMonth = groupedMedia[key]!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4.0, 16.0, 16.0, 8.0),
                      child: Row(
                        children: [
                          Text(
                            key,
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Divider(color: AppTheme.border, thickness: 1.5),
                          ),
                        ],
                      ),
                    ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: postsForMonth.length,
                      itemBuilder: (context, index) {
                        final post = postsForMonth[index];
                        final allIndex = mediaPosts.indexOf(post);
                        return _buildGalleryTile(post, allIndex, mediaPosts);
                      },
                    ),
                  ],
                );
              }).toList(),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: AppTheme.bentoDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.surface,
          borderRadius: 20,
          borderWidth: 2.0,
          hasShadow: false,
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.3) : AppTheme.border,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGalleryTile(Post post, int allIndex, List<Post> allMedia) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => FullscreenGalleryViewer(
              initialIndex: allIndex,
              mediaPosts: allMedia,
            ),
          ),
        );
      },
      child: Hero(
        tag: "gallery_${post.id}",
        child: Container(
          decoration: AppTheme.bentoDecoration(
            borderColor: AppTheme.border,
            borderWidth: 2.0,
            borderRadius: 16,
            color: Colors.transparent,
            hasShadow: false,
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.network(
            post.imageUrl!,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  String _getMonthYearKey(DateTime dt) {
    const months = [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return "${months[dt.month - 1]} ${dt.year}";
  }
}

// Fullscreen Viewer with support for zoom & details
class FullscreenGalleryViewer extends StatefulWidget {
  final int initialIndex;
  final List<Post> mediaPosts;

  const FullscreenGalleryViewer({
    Key? key,
    required this.initialIndex,
    required this.mediaPosts,
  }) : super(key: key);

  @override
  State<FullscreenGalleryViewer> createState() => _FullscreenGalleryViewerState();
}

class _FullscreenGalleryViewerState extends State<FullscreenGalleryViewer> {
  late PageController _pageController;
  late int _currentIndex;
  bool _showDetails = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Swipeable PageView
          GestureDetector(
            onTap: () {
              setState(() {
                _showDetails = !_showDetails;
              });
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.mediaPosts.length,
              onPageChanged: (idx) {
                setState(() {
                  _currentIndex = idx;
                });
              },
              itemBuilder: (context, index) {
                final post = widget.mediaPosts[index];
                return Hero(
                  tag: "gallery_${post.id}",
                  child: Center(
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Image.network(
                        post.imageUrl!,
                        fit: BoxFit.contain,
                        width: double.infinity,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Header Overlay
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            top: _showDetails ? 0 : -100,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        "${_currentIndex + 1} / ${widget.mediaPosts.length}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom Info Overlay
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            bottom: _showDetails ? 0 : -200,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withOpacity(0.85), Colors.black],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              padding: const EdgeInsets.all(24.0),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: NetworkImage(widget.mediaPosts[_currentIndex].authorAvatar),
                          radius: 16,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Shared by ${widget.mediaPosts[_currentIndex].authorName}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(widget.mediaPosts[_currentIndex].timestamp),
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (widget.mediaPosts[_currentIndex].content.isNotEmpty)
                      Text(
                        widget.mediaPosts[_currentIndex].content,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return "${months[dt.month - 1]} ${dt.day}, ${dt.year} at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
  }
}
