import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const PhotkaPlayApp());

class CommentItem {
  final String user;
  final String text;
  final String time;

  CommentItem({required this.user, required this.text, required this.time});
}

class VideoItem {
  final String id;
  final String title;
  final String description;
  final String channel;
  final String views;
  final String time;
  final String duration;
  final String category;
  final String location;
  final String audience;
  final bool isPaidPromotion;
  final bool allowComments;
  final bool isShort;
  final List<String> tags;
  final String visibility;
  final String videoUrl;
  final String? thumbnailUrl;
  final bool isLocalVideo;
  final bool isLocalThumb;
  int likes;
  final List<CommentItem> comments;

  VideoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.channel,
    required this.views,
    required this.time,
    this.duration = '05:24',
    required this.category,
    this.location = '',
    this.audience = 'Not made for kids',
    this.isPaidPromotion = false,
    this.allowComments = true,
    this.isShort = false,
    required this.tags,
    this.visibility = 'Public',
    required this.videoUrl,
    this.thumbnailUrl,
    this.isLocalVideo = false,
    this.isLocalThumb = false,
    this.likes = 1200,
    List<CommentItem>? comments,
  }) : comments = comments ?? [];
}

final List<VideoItem> globalVideos = [
  VideoItem(
    id: '1',
    title: 'নতুন বাংলা নাটক ও মজার ভিডিও #1 | Photka Play Exclusive',
    description: 'আমাদের চ্যানেলের নতুন বাংলা কমেডি নাটক।',
    channel: 'Photka Drama',
    views: '1.2M views',
    time: '2 hours ago',
    duration: '12:45',
    category: 'Natok',
    location: 'Dhaka, Bangladesh',
    tags: ['#BanglaNatok', '#Comedy', '#PhotkaPlay'],
    videoUrl: 'https://googleapis.com',
    thumbnailUrl: 'https://picsum.photos',
    likes: 45200,
    comments: [
      CommentItem(user: '@rahim_bd', text: 'অসাধারণ হয়েছে নাটকটা!', time: '1 hour ago'),
    ],
  ),
  VideoItem(
    id: '2',
    title: 'সেরা বাংলা রোমান্টিক গান ২০২৬ | Official Music Video',
    description: 'মন ছুঁয়ে যাওয়া নতুন বাংলা গান।',
    channel: 'Photka Music',
    views: '850K views',
    time: '5 hours ago',
    duration: '04:18',
    category: 'Music',
    location: 'Gobindaganj, Bangladesh',
    tags: ['#BanglaSong', '#PhotkaMusic'],
    videoUrl: 'https://googleapis.com',
    thumbnailUrl: 'https://picsum.photos',
    likes: 32100,
  ),
  VideoItem(
    id: 's1',
    title: 'বিশ্বের কোনো দেশেই এইরকম সুন্দর দৃশ্য দেখিনি!',
    description: 'অসাধারণ মুহূর্ত',
    channel: 'Photka Shorts',
    views: '45K views',
    time: '1 hour ago',
    duration: '0:29',
    category: 'Comedy',
    isShort: true,
    tags: ['#Shorts', '#Viral'],
    videoUrl: 'https://googleapis.com',
    thumbnailUrl: 'https://picsum.photos',
    likes: 5400,
  ),
  VideoItem(
    id: 's2',
    title: 'গ্রামের ঐতিহ্যবাহী মজার খেলা ও আনন্দ',
    description: 'গ্রাম বাংলার ঐতিহ্য',
    channel: 'BD Village',
    views: '89K views',
    time: '3 hours ago',
    duration: '0:45',
    category: 'Comedy',
    isShort: true,
    tags: ['#VillageLife', '#Shorts'],
    videoUrl: 'https://googleapis.com',
    thumbnailUrl: 'https://picsum.photos',
    likes: 9200,
  ),
];

class PhotkaPlayApp extends StatelessWidget {
  const PhotkaPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photka Play',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0F0F0F), elevation: 0),
      ),
      home: const MainScreen(),
    );
  }
}
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _refreshApp() => setState(() {});

  void _showCreateSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Create', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2C2C2C), child: Icon(Icons.play_arrow, color: Colors.white)),
              title: const Text('Create a Short'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(isShort: true)));
                _refreshApp();
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2C2C2C), child: Icon(Icons.upload, color: Colors.white)),
              title: const Text('Upload a video'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(isShort: false)));
                _refreshApp();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const HomeScreen(),
      const ShortsScreen(),
      const SizedBox(),
      const SubscriptionsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 2) {
            _showCreateSheet();
          } else {
            setState(() => _selectedIndex = index);
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0F0F0F),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), label: 'Shorts'),
          BottomNavigationBarItem(
            icon: CircleAvatar(backgroundColor: Color(0xFF272727), radius: 18, child: Icon(Icons.add, color: Colors.white)),
            label: '',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.subscriptions_outlined), label: 'Subs'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'You'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> categories = ['All', 'Natok', 'Music', 'Gaming', 'Tech', 'Comedy', 'News'];
  int selectedCategory = 0;

  @override
  Widget build(BuildContext context) {
    final currentCat = categories[selectedCategory];
    final normalVideos = globalVideos.where((v) => !v.isShort && (currentCat == 'All' || v.category == currentCat)).toList();
    final shortVideos = globalVideos.where((v) => v.isShort).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              const Text('Photka Play', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.cast), onPressed: () {}),
            IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
            IconButton(icon: const Icon(Icons.search), onPressed: () => showSearch(context: context, delegate: VideoSearchDelegate())),
          ],
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final isSelected = selectedCategory == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(categories[index], style: TextStyle(color: isSelected ? Colors.black : Colors.white)),
                    selected: isSelected,
                    selectedColor: Colors.white,
                    backgroundColor: const Color(0xFF272727),
                    onSelected: (_) => setState(() => selectedCategory = index),
                  ),
                );
              },
            ),
          ),
        ),
        if (shortVideos.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.bolt, color: Colors.redAccent, size: 24),
                      SizedBox(width: 6),
                      Text('Shorts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: shortVideos.length > 4 ? 4 : shortVideos.length,
                    itemBuilder: (context, index) => ShortGridCard(video: shortVideos[index]),
                  ),
                ],
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => VideoCard(video: normalVideos[index]),
            childCount: normalVideos.length,
          ),
        ),
      ],
    );
  }
}
Widget buildThumbnailImage(VideoItem video) {
  if (video.thumbnailUrl != null && video.thumbnailUrl!.isNotEmpty) {
    if (video.isLocalThumb && !kIsWeb) {
      return Image.file(
        File(video.thumbnailUrl!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else {
      return Image.network(
        video.thumbnailUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF272727),
          child: const Icon(Icons.play_circle_fill, size: 50, color: Colors.redAccent),
        ),
      );
    }
  }
  return Container(
    color: const Color(0xFF272727),
    child: const Center(child: Icon(Icons.play_circle_fill, size: 50, color: Colors.redAccent)),
  );
}

class ShortGridCard extends StatelessWidget {
  final VideoItem video;
  const ShortGridCard({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            buildThumbnailImage(video),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Text(
                video.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoSearchDelegate extends SearchDelegate {
  @override
  ThemeData appBarTheme(BuildContext context) => ThemeData.dark();

  @override
  List<Widget>? buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _buildList();

  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    final q = query.toLowerCase();
    final results = globalVideos.where((v) => v.title.toLowerCase().contains(q) || v.category.toLowerCase().contains(q)).toList();
    return ListView.builder(itemCount: results.length, itemBuilder: (context, index) => VideoCard(video: results[index]));
  }
}

class VideoCard extends StatelessWidget {
  final VideoItem video;
  const VideoCard({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video))),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 210,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  buildThumbnailImage(video),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
                      child: Text(video.duration, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(backgroundColor: Colors.redAccent, child: Text(video.channel[0], style: const TextStyle(color: Colors.white))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 3),
                        Text('${video.channel} • ${video.views} • ${video.time}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class VideoPlayerScreen extends StatefulWidget {
  final VideoItem video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool isSubscribed = false;
  bool isLiked = false;
  bool showDescription = false;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = (widget.video.isLocalVideo && !kIsWeb)
        ? VideoPlayerController.file(File(widget.video.videoUrl))
        : VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl));
    _controller.initialize().then((_) {
      setState(() {});
      _controller.play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _addComment() {
    if (_commentController.text.trim().isEmpty) return;
    setState(() {
      widget.video.comments.insert(0, CommentItem(user: '@user', text: _commentController.text.trim(), time: 'Just now'));
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.black,
                child: _controller.value.isInitialized
                    ? GestureDetector(
                        onTap: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_controller),
                            if (!_controller.value.isPlaying) const Icon(Icons.play_circle_fill, size: 64, color: Colors.white70),
                            Positioned(bottom: 0, left: 0, right: 0, child: VideoProgressIndicator(_controller, allowScrubbing: true)),
                          ],
                        ),
                      )
                    : const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  InkWell(
                    onTap: () => setState(() => showDescription = !showDescription),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.video.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.video.views} • ${widget.video.time} ${widget.video.location.isNotEmpty ? "• ${widget.video.location}" : ""}  ${showDescription ? "less" : "...more"}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  if (showDescription) ...[
                    const SizedBox(height: 8),
                    Text(widget.video.description, style: const TextStyle(fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('Audience: ${widget.video.audience}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(widget.video.tags.join(' '), style: const TextStyle(fontSize: 12, color: Colors.blueAccent)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(backgroundColor: Colors.redAccent, child: Text(widget.video.channel[0])),
                      const SizedBox(width: 10),
                      Expanded(child: Text(widget.video.channel, style: const TextStyle(fontWeight: FontWeight.bold))),
                      ElevatedButton(
                        onPressed: () => setState(() => isSubscribed = !isSubscribed),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSubscribed ? const Color(0xFF272727) : Colors.white,
                          foregroundColor: isSubscribed ? Colors.white : Colors.black,
                        ),
                        child: Text(isSubscribed ? 'Subscribed' : 'Subscribe'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ActionChip(
                        avatar: Icon(isLiked ? Icons.thumb_up : Icons.thumb_up_outlined, size: 18),
                        label: Text('${widget.video.likes}'),
                        onPressed: () => setState(() {
                          isLiked = !isLiked;
                          widget.video.likes += isLiked ? 1 : -1;
                        }),
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        avatar: const Icon(Icons.share, size: 18),
                        label: const Text('Share'),
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('লিংক কপি হয়েছে'))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.video.allowComments) ...[
                    Text('Comments (${widget.video.comments.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _commentController, decoration: const InputDecoration(hintText: 'Add a comment...'))),
                        IconButton(icon: const Icon(Icons.send, color: Colors.redAccent), onPressed: _addComment),
                      ],
                    ),
                    ...widget.video.comments.map((c) => ListTile(
                          dense: true,
                          title: Text(c.user, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          subtitle: Text(c.text, style: const TextStyle(color: Colors.white)),
                        )),
                  ] else
                    const Text('Comments are turned off for this video.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShortsScreen extends StatelessWidget {
  const ShortsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shortsList = globalVideos.where((v) => v.isShort).toList();
    final listToShow = shortsList.isEmpty ? globalVideos : shortsList;

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: listToShow.length,
      itemBuilder: (context, index) => ShortPlayerItem(video: listToShow[index]),
    );
  }
}

class ShortPlayerItem extends StatefulWidget {
  final VideoItem video;
  const ShortPlayerItem({super.key, required this.video});

  @override
  State<ShortPlayerItem> createState() => _ShortPlayerItemState();
}

class _ShortPlayerItemState extends State<ShortPlayerItem> {
  late VideoPlayerController _controller;
  bool isLiked = false;

  @override
  void initState() {
    super.initState();
    _controller = (widget.video.isLocalVideo && !kIsWeb)
        ? VideoPlayerController.file(File(widget.video.videoUrl))
        : VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl));
    _controller.initialize().then((_) {
      setState(() {});
      _controller.setLooping(true);
      _controller.play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: Colors.black,
          child: _controller.value.isInitialized
              ? Center(child: AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller)))
              : const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
        ),
        Positioned(
          right: 14,
          bottom: 24,
          child: Column(
            children: [
              IconButton(
                icon: Icon(isLiked ? Icons.thumb_up : Icons.thumb_up_outlined, size: 30, color: isLiked ? Colors.redAccent : Colors.white),
                onPressed: () => setState(() => isLiked = !isLiked),
              ),
              Text('${widget.video.likes}', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 16),
              const Icon(Icons.comment, size: 30),
              Text('${widget.video.comments.length}', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 16),
              const Icon(Icons.share, size: 30),
              const Text('Share', style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        Positioned(
          left: 14,
          bottom: 24,
          right: 70,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('@${widget.video.channel.replaceAll(' ', '')}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(widget.video.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}
class UploadVideoScreen extends StatefulWidget {
  final bool isShort;
  const UploadVideoScreen({super.key, required this.isShort});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  XFile? selectedVideo;
  XFile? selectedThumbnail;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _tagsController = TextEditingController();

  String visibility = 'Public';
  String audience = 'Not made for kids';
  String category = 'Natok';
  bool paidPromotion = false;
  bool allowComments = true;

  Future<void> _pickVideo() async {
    final video = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (video != null) setState(() => selectedVideo = video);
  }

  Future<void> _pickThumbnail() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) setState(() => selectedThumbnail = img);
  }

  void _showOptionDialog(String title, List<String> options, String current, Function(String) onSelect) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: options
            .map((opt) => ListTile(
                  title: Text(opt),
                  trailing: opt == current ? const Icon(Icons.check, color: Colors.white) : null,
                  onTap: () {
                    onSelect(opt);
                    Navigator.pop(context);
                  },
                ))
            .toList(),
      ),
    );
  }

  void _showTextInputDialog(String title, TextEditingController controller, String hint) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        title: Text(title),
        content: TextField(controller: controller, maxLines: 3, decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
        ],
      ),
    ).then((_) => setState(() {}));
  }

  void _publish() {
    if (selectedVideo == null || _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('আগে ভিডিও সিলেক্ট করুন এবং ক্যাপশন/টাইটেল লিখুন!')));
      return;
    }

    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .map((t) => t.startsWith('#') ? t : '#$t')
        .toList();

    globalVideos.insert(
      0,
      VideoItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty ? 'Uploaded on Photka Play' : _descController.text.trim(),
        channel: 'Photka Play Creator',
        views: '1 view',
        time: 'Just now',
        duration: widget.isShort ? '0:29' : '05:12',
        category: category,
        location: _locationController.text.trim(),
        audience: audience,
        isPaidPromotion: paidPromotion,
        allowComments: allowComments,
        isShort: widget.isShort,
        tags: tags.isEmpty ? ['#PhotkaPlay'] : tags,
        visibility: visibility,
        videoUrl: selectedVideo!.path,
        thumbnailUrl: selectedThumbnail?.path ?? 'https://picsum.photos{DateTime.now().second}/800/450',
        isLocalVideo: true,
        isLocalThumb: selectedThumbnail != null,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.isShort ? "Short" : "Video"} সফলভাবে আপলোড হয়েছে!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add details')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: _pickVideo,
                      child: Stack(
                        children: [
                          Container(
                            width: 90,
                            height: 120,
                            decoration: BoxDecoration(color: const Color(0xFF272727), borderRadius: BorderRadius.circular(10)),
                            child: selectedThumbnail != null && !kIsWeb
                                ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(selectedThumbnail!.path), fit: BoxFit.cover))
                                : Icon(selectedVideo != null ? Icons.check_circle : Icons.video_call, color: selectedVideo != null ? Colors.greenAccent : Colors.white, size: 36),
                          ),
                          Positioned(
                            top: 4,
                            left: 4,
                            child: GestureDetector(
                              onTap: _pickThumbnail,
                              child: const CircleAvatar(radius: 13, backgroundColor: Colors.black87, child: Icon(Icons.edit, size: 14, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _titleController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: widget.isShort ? 'Caption your Short' : 'Create a title (type @ to mention a channel)',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(backgroundColor: Colors.redAccent, child: Text('P', style: TextStyle(color: Colors.white))),
                  title: Text('Photka Play Creator', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('@photkaplay', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.public),
                  title: const Text('Visibility'),
                  subtitle: Text(visibility, style: const TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOptionDialog('Visibility', ['Public', 'Unlisted', 'Private'], visibility, (v) => setState(() => visibility = v)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Select audience'),
                  subtitle: Text(audience, style: const TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOptionDialog('Audience', ['Yes, it\'s made for kids', 'No, it\'s not made for kids'], audience, (v) => setState(() => audience = v)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notes),
                  title: const Text('Add description'),
                  subtitle: Text(_descController.text.isEmpty ? 'Write details...' : _descController.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showTextInputDialog('Add description', _descController, 'Tell viewers about your video'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Location'),
                  subtitle: Text(_locationController.text.isEmpty ? 'Add location' : _locationController.text, style: const TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showTextInputDialog('Location', _locationController, 'e.g. Gobindaganj, Bangladesh'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Category'),
                  subtitle: Text(category, style: const TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOptionDialog('Category', ['Natok', 'Music', 'Gaming', 'Tech', 'Comedy', 'News'], category, (v) => setState(() => category = v)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.tag),
                  title: const Text('AI use, Tags'),
                  subtitle: Text(_tagsController.text.isEmpty ? 'Add comma separated tags' : _tagsController.text, style: const TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showTextInputDialog('Tags', _tagsController, 'Natok, Funny, Viral'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.paid_outlined),
                  title: const Text('Paid promotion & brands'),
                  value: paidPromotion,
                  onChanged: (v) => setState(() => paidPromotion = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.comment_outlined),
                  title: const Text('Allow Comments'),
                  value: allowComments,
                  onChanged: (v) => setState(() => allowComments = v),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _publish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(widget.isShort ? 'Upload Short' : 'Upload Video', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final channels = ['Photka Drama', 'Photka Music', 'BD Gaming', 'Funny Clips', 'Tech Bangla'];
    return SafeArea(
      child: Column(
        children: [
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(10),
              itemCount: channels.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Column(
                  children: [
                    CircleAvatar(radius: 22, backgroundColor: Colors.redAccent, child: Text(channels[index][0], style: const TextStyle(color: Colors.white))),
                    const SizedBox(height: 4),
                    Text(channels[index], style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          Expanded(child: ListView.builder(itemCount: globalVideos.length, itemBuilder: (context, index) => VideoCard(video: globalVideos[index]))),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myVideos = globalVideos.where((v) => v.channel == 'Photka Play Creator').toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            children: [
              CircleAvatar(radius: 30, backgroundColor: Colors.redAccent, child: Text('P', style: TextStyle(fontSize: 26, color: Colors.white))),
              SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Photka Play Creator', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  Text('@photkaplay • View channel >', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const ListTile(leading: Icon(Icons.history), title: Text('History'), trailing: Text('View all')),
          const ListTile(leading: Icon(Icons.playlist_play), title: Text('Playlists'), trailing: Text('View all')),
          ListTile(
            leading: const Icon(Icons.smart_display_outlined),
            title: const Text('Your videos'),
            trailing: Text('${myVideos.length} videos', style: const TextStyle(color: Colors.grey)),
          ),
          const Divider(color: Colors.white12),
          ListTile(
            leading: const Icon(Icons.analytics, color: Colors.greenAccent),
            title: const Text('Photka Play Studio & Earnings'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhotkaStudioScreen())),
          ),
        ],
      ),
    );
  }
}

class PhotkaStudioScreen extends StatelessWidget {
  const PhotkaStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Photka Play Studio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Channel Analytics (Last 28 days)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard('Views', '124.5K', '+18%'),
              const SizedBox(width: 10),
              _statCard('Watch Time', '4.2K hrs', '+12%'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _statCard('Subscribers', '+1,850', '+25%'),
              const SizedBox(width: 10),
              _statCard('Revenue', '৳ 12,450', 'Active'),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Channel Content & Restrictions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ...globalVideos.map((v) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.video_file, color: Colors.redAccent, size: 32),
                title: Text(v.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${v.category} • ${v.visibility} • Safe', style: const TextStyle(fontSize: 12, color: Colors.greenAccent)),
              )),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, String badge) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF1F1F1F), borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(badge, style: const TextStyle(fontSize: 11, color: Colors.greenAccent)),
          ],
        ),
      ),
    );
  }
}

