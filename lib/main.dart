import 'package:flutter/material.dart';

void main() => runApp(const PhotkaPlayApp());

class PhotkaPlayApp extends StatelessWidget {
  const PhotkaPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photka Play',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F0F0F),
          elevation: 0,
        ),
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

  final List<Widget> _screens = [
    const HomeScreen(),
    const ShortsScreen(),
    const UploadVideoScreen(type: 'Video'),
    const SubscriptionsScreen(),
    const ProfileScreen(),
  ];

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
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(type: 'Short')));
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2C2C2C), child: Icon(Icons.upload, color: Colors.white)),
              title: const Text('Upload a video'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadVideoScreen(type: 'Video')));
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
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
  final List<String> categories = ['All', 'Shorts', 'Natok', 'Music', 'Gaming', 'Tech'];
  int selectedCategory = 0;

  @override
  Widget build(BuildContext context) {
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
            IconButton(icon: const Icon(Icons.search), onPressed: () {}),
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
          delegate: SliverChildBuilderDelegate((context, index) => VideoCard(index: index), childCount: 5),
        ),
      ],
    );
  }
}

class VideoCard extends StatelessWidget {
  final int index;
  const VideoCard({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final title = 'নতুন বাংলা নাটক ও মজার ভিডিও #${index + 1} | Photka Play';
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoTitle: title, channelName: 'Photka Drama'))),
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
                color: Colors.grey[850],
                child: const Center(child: Icon(Icons.play_circle_fill, size: 60, color: Colors.redAccent)),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(backgroundColor: Colors.redAccent, child: Text('P', style: TextStyle(color: Colors.white))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('Photka Drama • 1.2M views • 2 hours ago', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.more_vert, size: 20), onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class VideoPlayerScreen extends StatefulWidget {
  final String videoTitle;
  final String channelName;
  const VideoPlayerScreen({super.key, required this.videoTitle, required this.channelName});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool isPlaying = true;
  bool isSubscribed = false;
  bool isLiked = false;
  int likeCount = 1240;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    color: Colors.black,
                    child: IconButton(
                      iconSize: 64,
                      color: Colors.white,
                      icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled),
                      onPressed: () => setState(() => isPlaying = !isPlaying),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: IconButton(icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 30), onPressed: () => Navigator.pop(context)),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Text(widget.videoTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text('1.2M views • 2 hours ago  #PhotkaPlay', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const CircleAvatar(radius: 18, backgroundColor: Colors.redAccent, child: Text('P', style: TextStyle(color: Colors.white))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.channelName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                            const Text('450K subscribers', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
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
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ActionChip(
                          avatar: Icon(isLiked ? Icons.thumb_up : Icons.thumb_up_outlined, size: 18, color: Colors.white),
                          label: Text('$likeCount'),
                          backgroundColor: const Color(0xFF272727),
                          onPressed: () => setState(() {
                            isLiked = !isLiked;
                            likeCount += isLiked ? 1 : -1;
                          }),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(avatar: const Icon(Icons.share, size: 18, color: Colors.white), label: const Text('Share'), backgroundColor: const Color(0xFF272727), onPressed: () {}),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.flag_outlined, size: 18, color: Colors.orangeAccent),
                          label: const Text('Report Copyright'),
                          backgroundColor: const Color(0xFF272727),
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copyright Report জমা নেওয়া হয়েছে।'))),
                        ),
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

class ShortsScreen extends StatelessWidget {
  const ShortsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: 4,
      itemBuilder: (context, index) => Stack(
        children: [
          Container(color: const Color(0xFF1E272E), child: Center(child: Text('Photka Play Shorts #${index + 1}', style: const TextStyle(fontSize: 20)))),
          const Positioned(
            right: 14,
            bottom: 24,
            child: Column(
              children: [
                Icon(Icons.thumb_up_outlined, size: 30),
                Text('4.5K', style: TextStyle(fontSize: 12)),
                SizedBox(height: 18),
                Icon(Icons.comment, size: 30),
                Text('328', style: TextStyle(fontSize: 12)),
                SizedBox(height: 18),
                Icon(Icons.share, size: 30),
                Text('Share', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Positioned(left: 14, bottom: 24, child: Text('@PhotkaPlay • Shorts #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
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
  String copyrightStatus = 'Not Checked';
  bool isChecking = false;

  void _runCopyrightCheck() async {
    setState(() => isChecking = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      isChecking = false;
      copyrightStatus = 'No copyright issues found (Safe to Publish)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add ${widget.type} details'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.type} সফলভাবে Photka Play-তে আপলোড হয়েছে!')));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              child: const Text('Upload'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(color: const Color(0xFF1F1F1F), borderRadius: BorderRadius.circular(12)),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.video_library, size: 48, color: Colors.redAccent),
                SizedBox(height: 8),
                Text('গ্যালারি থেকে ভিডিও সিলেক্ট করুন', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const TextField(decoration: InputDecoration(labelText: 'Title (শিরোনাম লিখুন)', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1F1F1F), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Copyright & Content Check', style: TextStyle(fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      onPressed: isChecking ? null : _runCopyrightCheck,
                      icon: const Icon(Icons.verified_user, size: 16),
                      label: Text(isChecking ? 'Checking...' : 'Check Now'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      copyrightStatus.contains('Safe') ? Icons.check_circle : Icons.info_outline,
                      color: copyrightStatus.contains('Safe') ? Colors.greenAccent : Colors.orangeAccent,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(copyrightStatus, style: const TextStyle(fontSize: 13))),
                  ],
                ),
              ],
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
            height: 95,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(10),
              itemCount: channels.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Column(
                  children: [
                    CircleAvatar(radius: 24, backgroundColor: Colors.redAccent, child: Text(channels[index][0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    const SizedBox(height: 4),
                    Text(channels[index], style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          Expanded(child: ListView.builder(itemCount: 3, itemBuilder: (context, index) => VideoCard(index: index))),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            children: [
              CircleAvatar(radius: 32, backgroundColor: Colors.redAccent, child: Text('P', style: TextStyle(fontSize: 28, color: Colors.white))),
              SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Photka Play Creator', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('@photkaplay • View channel >', style: TextStyle(fontSize: 13, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const ListTile(leading: Icon(Icons.history), title: Text('History'), trailing: Text('View all')),
          const ListTile(leading: Icon(Icons.playlist_play), title: Text('Playlists'), trailing: Text('View all')),
          const ListTile(leading: Icon(Icons.smart_display_outlined), title: Text('Your videos')),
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
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1F1F1F), borderRadius: BorderRadius.circular(12)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Channel Copyright & Strike Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 6),
                Text('• Active Copyright Strikes: 0 of 3 (Good Standing)', style: TextStyle(fontSize: 13, color: Colors.greenAccent)),
                Text('• Community Guidelines Strikes: 0 of 3', style: TextStyle(fontSize: 13, color: Colors.greenAccent)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Latest Videos & Restrictions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.video_file, color: Colors.redAccent, size: 36),
            title: Text('নতুন বাংলা নাটক ও মজার ভিডিও #1'),
            subtitle: Text('Views: 45.2K • Restrictions: None (Copyright Free)', style: TextStyle(fontSize: 12, color: Colors.greenAccent)),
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
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(badge, style: const TextStyle(fontSize: 11, color: Colors.greenAccent)),
          ],
        ),
      ),
    );
  }
}
