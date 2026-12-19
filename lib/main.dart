import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

const String cloudinaryCloudName = 'ccz66iwk';
const String cloudinaryUploadPreset = 'ml_default';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PhotkaPlayApp());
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
  final bool allowComments;
  final bool isShort;
  final List<String> tags;
  final String visibility;
  final String videoUrl;
  final String thumbnailUrl;
  int likes;

  VideoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.channel,
    required this.views,
    required this.time,
    this.duration = '05:12',
    required this.category,
    this.location = '',
    this.audience = 'Not made for kids',
    this.allowComments = true,
    this.isShort = false,
    required this.tags,
    this.visibility = 'Public',
    required this.videoUrl,
    required this.thumbnailUrl,
    this.likes = 0,
  });

  factory VideoItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VideoItem(
      id: doc.id,
      title: data['title'] ?? 'Untitled Video',
      description: data['description'] ?? '',
      channel: data['channel'] ?? 'Photka Creator',
      views: data['views'] ?? '1 view',
      time: data['time'] ?? 'Just now',
      duration: data['duration'] ?? '03:45',
      category: data['category'] ?? 'Natok',
      location: data['location'] ?? '',
      audience: data['audience'] ?? 'Not made for kids',
      allowComments: data['allowComments'] ?? true,
      isShort: data['isShort'] ?? false,
      tags: List<String>.from(data['tags'] ?? ['#PhotkaPlay']),
      visibility: data['visibility'] ?? 'Public',
      videoUrl: data['videoUrl'] ?? '',
      thumbnailUrl: data['thumbnailUrl'] ?? 'https://picsum.photos',
      likes: data['likes'] ?? 0,
    );
  }
}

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
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(isShort: true)));
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2C2C2C), child: Icon(Icons.upload, color: Colors.white)),
              title: const Text('Upload a video'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(isShort: false)));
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

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('videos').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final allVideos = docs.map((d) => VideoItem.fromFirestore(d)).toList();
        final normalVideos = allVideos.where((v) => !v.isShort && (currentCat == 'All' || v.category == currentCat)).toList();
        final shortVideos = allVideos.where((v) => v.isShort).toList();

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
                IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
                IconButton(icon: const Icon(Icons.search), onPressed: () => showSearch(context: context, delegate: VideoSearchDelegate(allVideos))),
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
            if (snapshot.connectionState == ConnectionState.waiting)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Colors.redAccent)))
            else if (allVideos.isEmpty)
              const SliverFillRemaining(
                child: Center(child: Text('এখনো কোনো ভিডিও আপলোড হয়নি।\nনিচের + বাটনে চেপে প্রথম ভিডিও আপলোড করুন!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
              )
            else ...[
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
          ],
        );
      },
    );
  }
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
            Image.network(
              video.thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFF272727), child: const Icon(Icons.play_arrow, size: 40)),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoSearchDelegate extends SearchDelegate {
  final List<VideoItem> videos;
  VideoSearchDelegate(this.videos);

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
    final results = videos.where((v) => v.title.toLowerCase().contains(q) || v.category.toLowerCase().contains(q)).toList();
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
                  Image.network(
                    video.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: const Color(0xFF272727), child: const Icon(Icons.play_circle_fill, size: 50, color: Colors.redAccent)),
                  ),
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
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
      ..initialize().then((_) {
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

  Future<void> _toggleLike() async {
    setState(() {
      isLiked = !isLiked;
      widget.video.likes += isLiked ? 1 : -1;
    });
    await FirebaseFirestore.instance.collection('videos').doc(widget.video.id).update({
      'likes': FieldValue.increment(isLiked ? 1 : -1),
    });
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    _commentController.clear();
    final userEmail = FirebaseAuth.instance.currentUser?.email?.split('@')[0] ?? 'user';
    await FirebaseFirestore.instance.collection('videos').doc(widget.video.id).collection('comments').add({
      'user': '@$userEmail',
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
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
                        onPressed: _toggleLike,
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
                    const Text('Comments', style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _commentController, decoration: const InputDecoration(hintText: 'Add a comment...'))),
                        IconButton(icon: const Icon(Icons.send, color: Colors.redAccent), onPressed: _addComment),
                      ],
                    ),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('videos').doc(widget.video.id).collection('comments').orderBy('createdAt', descending: true).snapshots(),
                      builder: (context, snap) {
                        final comments = snap.data?.docs ?? [];
                        return Column(
                          children: comments.map((c) {
                            final data = c.data() as Map<String, dynamic>;
                            return ListTile(
                              dense: true,
                              title: Text(data['user'] ?? '@user', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              subtitle: Text(data['text'] ?? '', style: const TextStyle(color: Colors.white)),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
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
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('videos').where('isShort', isEqualTo: true).snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(child: Text('এখনো কোনো Short আপলোড হয়নি', style: TextStyle(color: Colors.grey)));
        }
        final shortsList = docs.map((d) => VideoItem.fromFirestore(d)).toList();
        return PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: shortsList.length,
          itemBuilder: (context, index) => ShortPlayerItem(video: shortsList[index]),
        );
      },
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
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
      ..initialize().then((_) {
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
                onPressed: () {
                  setState(() => isLiked = !isLiked);
                  FirebaseFirestore.instance.collection('videos').doc(widget.video.id).update({'likes': FieldValue.increment(isLiked ? 1 : -1)});
                },
              ),
              Text('${widget.video.likes}', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 16),
              const Icon(Icons.share, size: 30),
              const Text('Share', style: TextStyle(fontSize: 12)),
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
  bool allowComments = true;
  bool isUploading = false;

  Future<void> _pickVideo() async {
    final video = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (video != null) setState(() => selectedVideo = video);
  }

  Future<void> _pickThumbnail() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) setState(() => selectedThumbnail = img);
  }

  Future<String?> _uploadToCloudinary(XFile file, String resourceType) async {
    final url = Uri.parse('https://cloudinary.com');
    final request = http.MultipartRequest('POST', url)..fields['upload_preset'] = cloudinaryUploadPreset;
    if (kIsWeb) {
      request.files.add(http.MultipartFile.fromBytes('file', await file.readAsBytes(), filename: file.name));
    } else {
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
    }
    final response = await request.send();
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      return jsonDecode(respStr)['secure_url'];
    }
    return null;
  }

  Future<void> _publish() async {
    if (selectedVideo == null || _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('আগে ভিডিও সিলেক্ট করুন এবং টাইটেল লিখুন!')));
      return;
    }

    setState(() => isUploading = true);

    try {
      final videoUrl = await _uploadToCloudinary(selectedVideo!, 'video');
      if (videoUrl == null) throw Exception('Video upload failed');

      String thumbUrl = 'https://picsum.photos{DateTime.now().second}/800/450';
      if (selectedThumbnail != null) {
        final uploadedThumb = await _uploadToCloudinary(selectedThumbnail!, 'image');
        if (uploadedThumb != null) thumbUrl = uploadedThumb;
      }

      final tags = _tagsController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .map((t) => t.startsWith('#') ? t : '#$t')
          .toList();

      final user = FirebaseAuth.instance.currentUser;
      final channelName = user?.email?.split('@')[0] ?? 'Photka Play Creator';

      await FirebaseFirestore.instance.collection('videos').add({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim().isEmpty ? 'Uploaded on Photka Play' : _descController.text.trim(),
        'channel': channelName,
        'views': '1 view',
        'time': 'Just now',
        'duration': widget.isShort ? '0:29' : '04:15',
        'category': category,
        'location': _locationController.text.trim(),
        'audience': audience,
        'allowComments': allowComments,
        'isShort': widget.isShort,
        'tags': tags.isEmpty ? ['#PhotkaPlay'] : tags,
        'visibility': visibility,
        'videoUrl': videoUrl,
        'thumbnailUrl': thumbUrl,
        'likes': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ভিডিও সফলভাবে অনলাইনে পাবলিশ হয়েছে!')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('আপলোড ব্যর্থ হয়েছে: $e')));
    } finally {
      if (mounted) setState(() => isUploading = false);
    }
  }

  void _showOptionDialog(List<String> options, String current, Function(String) onSelect) {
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
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add details')),
      body: isUploading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.redAccent),
                  SizedBox(height: 16),
                  Text('ভিডিও সার্ভারে আপলোড হচ্ছে...\nঅনুগ্রহ করে অপেক্ষা করুন', textAlign: TextAlign.center),
                ],
              ),
            )
          : Column(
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
                                hintText: widget.isShort ? 'Caption your Short' : 'Create a title',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.public),
                        title: const Text('Visibility'),
                        subtitle: Text(visibility, style: const TextStyle(color: Colors.grey)),
                        onTap: () => _showOptionDialog(['Public', 'Unlisted', 'Private'], visibility, (v) => setState(() => visibility = v)),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.people_outline),
                        title: const Text('Select audience'),
                        subtitle: Text(audience, style: const TextStyle(color: Colors.grey)),
                        onTap: () => _showOptionDialog(['Yes, it\'s made for kids', 'No, it\'s not made for kids'], audience, (v) => setState(() => audience = v)),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.notes),
                        title: const Text('Add description'),
                        subtitle: Text(_descController.text.isEmpty ? 'Write details...' : _descController.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey)),
                        onTap: () => _showTextInputDialog('Add description', _descController, 'Tell viewers about your video'),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.location_on_outlined),
                        title: const Text('Location'),
                        subtitle: Text(_locationController.text.isEmpty ? 'Add location' : _locationController.text, style: const TextStyle(color: Colors.grey)),
                        onTap: () => _showTextInputDialog('Location', _locationController, 'e.g. Gobindaganj, Bangladesh'),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.category_outlined),
                        title: const Text('Category'),
                        subtitle: Text(category, style: const TextStyle(color: Colors.grey)),
                        onTap: () => _showOptionDialog(['Natok', 'Music', 'Gaming', 'Tech', 'Comedy', 'News'], category, (v) => setState(() => category = v)),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.tag),
                        title: const Text('Tags'),
                        subtitle: Text(_tagsController.text.isEmpty ? 'Add comma separated tags' : _tagsController.text, style: const TextStyle(color: Colors.grey)),
                        onTap: () => _showTextInputDialog('Tags', _tagsController, 'Natok, Funny, Viral'),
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
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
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
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('videos').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('কোনো ভিডিও নেই', style: TextStyle(color: Colors.grey)));
                }
                final videos = docs.map((d) => VideoItem.fromFirestore(d)).toList();
                return ListView.builder(itemCount: videos.length, itemBuilder: (context, index) => VideoCard(video: videos[index]));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool isLoginMode = true;
  bool isLoading = false;

  Future<void> _submitAuth() async {
    final email = _emailController.text.trim();
    final password = _passController.text.trim();
    if (email.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সঠিক ইমেইল ও কমপক্ষে ৬ সংখ্যার পাসওয়ার্ড দিন!')));
      return;
    }

    setState(() => isLoading = true);
    try {
      if (isLoginMode) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isLoginMode ? 'লগইন সফল হয়েছে!' : 'নতুন চ্যানেল তৈরি হয়েছে!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('সমস্যা হয়েছে: $e')));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_circle, size: 80, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(isLoginMode ? 'Sign in to Photka Play' : 'Create a Channel Account', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(labelText: 'Password (6+ chars)', border: OutlineInputBorder())),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submitAuth,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                  child: Text(isLoading ? 'Please wait...' : (isLoginMode ? 'Sign In' : 'Create Account')),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => isLoginMode = !isLoginMode),
                child: Text(isLoginMode ? 'নতুন অ্যাকাউন্ট খুলতে চান? Sign Up' : 'আগেই অ্যাকাউন্ট আছে? Sign In'),
              ),
            ],
          ),
        ),
      );
    }

    final channelName = user.email?.split('@')[0] ?? 'Photka Creator';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(radius: 30, backgroundColor: Colors.redAccent, child: Text(channelName[0].toUpperCase(), style: const TextStyle(fontSize: 26, color: Colors.white))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(channelName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    Text('@$channelName • ${user.email}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  setState(() {});
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          const ListTile(leading: Icon(Icons.history), title: Text('History'), trailing: Text('View all')),
          const ListTile(leading: Icon(Icons.playlist_play), title: Text('Playlists'), trailing: Text('View all')),
          const ListTile(leading: Icon(Icons.smart_display_outlined), title: Text('Your videos'), trailing: Text('Online')),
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
          const Text('Channel Analytics (Live)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard('Status', 'Online', 'Firebase Active'),
              const SizedBox(width: 10),
              _statCard('Storage', 'Cloudinary', '25 GB Free'),
            ],
          ),
          const SizedBox(height: 20),
          const Text('All Published Videos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('videos').snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];
              return Column(
                children: docs.map((d) {
                  final v = VideoItem.fromFirestore(d);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.video_file, color: Colors.redAccent, size: 32),
                    title: Text(v.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${v.category} • ${v.visibility} • ${v.likes} Likes', style: const TextStyle(fontSize: 12, color: Colors.greenAccent)),
                  );
                }).toList(),
              );
            },
          ),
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
