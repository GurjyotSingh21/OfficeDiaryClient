import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  Future<void> openWhatsApp(
    BuildContext context,
    String phone,
    String message,
  ) async {
    final url = Uri.parse(
      "https://wa.me/$phone?text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Could not launch WhatsApp");
      showToast(
        context,
        "Error",
        "Could not launch WhatsApp",
        ToastificationType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: const Text(
          'Help & Support',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const SizedBox(height: 10),
            _SupportOptionTile(
              icon: Icons.headset_mic_outlined,
              text: 'Talk to us',
              onTap: () {
                showToast(
                  context,
                  "Not Implemented",
                  "Page not implemented yet",
                  ToastificationType.info,
                );
              },
            ),
            const SizedBox(height: 16),
            _SupportOptionTile(
              icon: FontAwesomeIcons.whatsapp,
              iconColor: Colors.green,
              text: 'Connect us with WhatsApp',
              onTap: () {
                openWhatsApp(
                  context, // Pass the context
                  "18002428478", // replace with actual help number
                  "Hello, I need help with the app!",
                );
              },
            ),
            const SizedBox(height: 16),
            _SupportOptionTile(
              icon: FontAwesomeIcons.meta,
              iconColor: Colors.blue.shade800,
              text: 'Connect us with Meta',
              onTap: () {
                showToast(
                  context,
                  "Not Implemented",
                  "Page not implemented yet",
                  ToastificationType.info,
                );
              },
            ),
            const SizedBox(height: 16),
            _SupportOptionTile(
              icon: FontAwesomeIcons.xTwitter,
              iconColor: isDarkMode ? Colors.white : Colors.black,
              text: 'Connect us with X',
              onTap: () {
                showToast(
                  context,
                  "Not Implemented",
                  "Page not implemented yet",
                  ToastificationType.info,
                );
              },
            ),
            const SizedBox(height: 16),
            _SupportOptionTile(
              icon: FontAwesomeIcons.instagram,
              iconColor: Colors.pink,
              text: 'Connect us with Instagram',
              onTap: () {
                showToast(
                  context,
                  "Not Implemented",
                  "Page not implemented yet",
                  ToastificationType.info,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportOptionTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final Color? iconColor;

  const _SupportOptionTile({
    required this.icon,
    required this.text,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Material(
      color: isDarkMode ? Colors.grey[900] : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDarkMode ? Colors.grey[800]! : Colors.grey[200]!,
            ),
          ),
          child: Row(
            children: [
              FaIcon(icon, color: iconColor ?? theme.iconTheme.color, size: 22),
              const SizedBox(width: 16),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
