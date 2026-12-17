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
  final String category;
  final List<String> tags;
  final String visibility;
  final String videoUrl;
  final bool isLocalFile;
  final Color thumbColor;
  int likes;
  final List<CommentItem> comments;

  VideoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.channel,
    required this.views,
    required this.time,
    required this.category,
    required this.tags,
    this.visibility = 'Public',
    required this.videoUrl,
    this.isLocalFile = false,
    required this.thumbColor,
    this.likes = 1200,
    List<CommentItem>? comments,
  }) : comments = comments ?? [];
}

final List<VideoItem> globalVideos = [
  VideoItem(
    id: '1',
    title: 'নতুন বাংলা নাটক ও মজার ভিডিও #1 | Photka Play',
    description: 'আমাদের চ্যানেলের নতুন বাংলা কমেডি নাটক।',
    channel: 'Photka Drama',
    views: '1.2M views',
    time: '2 hours ago',
    category: 'Natok',
    tags: ['#BanglaNatok', '#Comedy', '#PhotkaPlay'],
    videoUrl: 'https://googleapis.com',
    thumbColor: const Color(0xFF2C3E50),
    likes: 45200,
    comments: [
      CommentItem(user: '@rahim_bd', text: 'অসাধারণ হয়েছে নাটকটা!', time: '1 hour ago'),
    ],
  ),
  VideoItem(
    id: '2',
    title: 'সেরা বাংলা রোমান্টিক গান ২০২৬ | Official Music',
    description: 'মন ছুঁয়ে যাওয়া নতুন বাংলা গান।',
    channel: 'Photka Music',
    views: '850K views',
    time: '5 hours ago',
    category: 'Music',
    tags: ['#BanglaSong', '#PhotkaMusic'],
    videoUrl: 'https://googleapis.com',
    thumbColor: const Color(0xFF4A235A),
    likes: 32100,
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
                const Text('Create on Photka Play', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2C2C2C), child: Icon(Icons.play_arrow, color: Colors.white)),
              title: const Text('Create a Short'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(type: 'Short')));
                _refreshApp();
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2C2C2C), child: Icon(Icons.upload, color: Colors.white)),
              title: const Text('Upload a video'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(type: 'Video')));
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
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), label: 'Shorts'),
          BottomNavigationBarItem(
            icon: CircleAvatar(backgroundColor: Colors.redAccent, radius: 16, child: Icon(Icons.add, color: Colors.white)),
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
    final filteredVideos = currentCat == 'All'
        ? globalVideos
        : globalVideos.where((v) => v.category.toLowerCase() == currentCat.toLowerCase()).toList();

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
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('কোনো নতুন নোটিফিকেশন নেই'))),
            ),
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => showSearch(context: context, delegate: VideoSearchDelegate()),
            ),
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
                    label: Text(categories[index]),
                    selected: isSelected,
                    selectedColor: Colors.redAccent,
                    backgroundColor: const Color(0xFF272727),
                    onSelected: (_) => setState(() => selectedCategory = index),
                  ),
                );
              },
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => VideoCard(video: filteredVideos[index]),
            childCount: filteredVideos.length,
          ),
        ),
      ],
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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 200,
                width: double.infinity,
                color: video.thumbColor,
                child: const Icon(Icons.play_circle_fill, size: 64, color: Colors.redAccent),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(backgroundColor: Colors.redAccent, child: Text(video.channel[0], style: const TextStyle(color: Colors.white))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      Text('${video.channel} • ${video.views} • ${video.time}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(video.tags.join(' '), style: const TextStyle(fontSize: 11, color: Colors.blueAccent)),
                    ],
                  ),
                ),
              ],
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
    if (widget.video.isLocalFile && !kIsWeb) {
      _controller = VideoPlayerController.file(File(widget.video.videoUrl))
        ..initialize().then((_) {
          setState(() {});
          _controller.play();
        });
    } else {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
        ..initialize().then((_) {
          setState(() {});
          _controller.play();
        });
    }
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
                        Text('${widget.video.views} • ${widget.video.category} • ${showDescription ? "less" : "...more"}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  if (showDescription) ...[
                    const SizedBox(height: 8),
                    Text(widget.video.description, style: const TextStyle(fontSize: 13)),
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
                        avatar: const Icon(Icons.flag_outlined, size: 18, color: Colors.orangeAccent),
                        label: const Text('Report'),
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report জমা হয়েছে'))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: globalVideos.length,
      itemBuilder: (context, index) => ShortPlayerItem(video: globalVideos[index]),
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

  @override
  void initState() {
    super.initState();
    _controller = (widget.video.isLocalFile && !kIsWeb)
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
          left: 14,
          bottom: 24,
          child: Text('@${widget.video.channel}\n${widget.video.title}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class UploadVideoScreen extends StatefulWidget {
  final String type;
  const UploadVideoScreen({super.key, required this.type});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  XFile? selectedVideo;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagsController = TextEditingController();
  String selectedCategory = 'Natok';
  String selectedVisibility = 'Public';

  Future<void> _pickVideo() async {
    final video = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (video != null) setState(() => selectedVideo = video);
  }

  void _publishVideo() {
    if (selectedVideo == null || _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ভিডিও এবং টাইটেল দিন!')));
      return;
    }
    final tags = _tagsController.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).map((t) => t.startsWith('#') ? t : '#$t').toList();
    globalVideos.insert(
      0,
      VideoItem(
        id: DateTime.now().toString(),
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        channel: 'Photka Play Creator',
        views: '1 view',
        time: 'Just now',
        category: selectedCategory,
        tags: tags.isEmpty ? ['#PhotkaPlay'] : tags,
        visibility: selectedVisibility,
        videoUrl: selectedVideo!.path,
        isLocalFile: true,
        thumbColor: Colors.redAccent.shade700,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Upload ${widget.type}'),
        actions: [ElevatedButton(onPressed: _publishVideo, child: const Text('Publish'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InkWell(
            onTap: _pickVideo,
            child: Container(
              height: 120,
              color: const Color(0xFF1F1F1F),
              child: Center(child: Text(selectedVideo != null ? selectedVideo!.name : 'গ্যালারি থেকে ভিডিও সিলেক্ট করুন')),
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
            items: ['Natok', 'Music', 'Gaming', 'Tech', 'Comedy', 'News'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => selectedCategory = v!),
          ),
          const SizedBox(height: 12),
          TextField(controller: _tagsController, decoration: const InputDecoration(labelText: 'Tags (কমা দিয়ে লিখুন)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: selectedVisibility,
            decoration: const InputDecoration(labelText: 'Visibility', border: OutlineInputBorder()),
            items: ['Public', 'Unlisted', 'Private'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => selectedVisibility = v!),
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

