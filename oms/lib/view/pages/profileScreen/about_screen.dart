import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class AboutPrimeDeskScreen extends StatefulWidget {
  const AboutPrimeDeskScreen({super.key});

  @override
  State<AboutPrimeDeskScreen> createState() => _AboutPrimeDeskScreenState();
}

class _AboutPrimeDeskScreenState extends State<AboutPrimeDeskScreen> {
  late YoutubePlayerController _ytController;

  @override
  void initState() {
    super.initState();
    _ytController = YoutubePlayerController(
      initialVideoId: '4SCjXcBeW1E',
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        showLiveFullscreenButton: false,
        hideControls: true,
        enableCaption: false,
        loop: true,
      ),
    );
  }

  @override
  void dispose() {
    _ytController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("About PrimeDesk"),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Logo ---
          Center(
            child: Image.asset(
              theme.brightness == Brightness.light
                  ? "assets/logos/about_primedesk_logo.png"
                  : "assets/logos/about_primedesk_logo(white).png",
              width: 80,
              height: 80,
            ),
          ),
          const SizedBox(height: 20),

          // --- Text Content ---
          Text(
            "PrimeDesk — A Quick Overview",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "PrimeDesk is a community-driven workspace marketplace that makes it easy for businesses to find fully serviced, flexible office spaces. Their mission is to connect companies with inspiring and ready-to-move-in environments that support productivity—like desks, high-speed internet, and a polished workspace—without the hassle of traditional long-term leases.",
            style: theme.textTheme.bodyMedium,
          ),

          const SizedBox(height: 24),

          Text(
            "PrimeDesk — Video Walkthrough",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // --- Video Player ---
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: YoutubePlayerBuilder(
              player: YoutubePlayer(
                controller: _ytController,
                showVideoProgressIndicator: true,
                progressIndicatorColor: theme.colorScheme.primary,
              ),
              builder: (context, player) {
                return player;
              },
            ),
          ),
        ],
      ),
    );
  }
}
