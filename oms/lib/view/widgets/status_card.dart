// The reusable StatusCard widget
import 'package:flutter/material.dart';

class StatusCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final List<String> userImageUrls;

  const StatusCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.userImageUrls,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.cardColor, // adapts to dark/light
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          if (!isDark) // Only show shadow in light mode
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header row with title and count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Text(
                  count.toString(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ), // Row of user avatars
          if (userImageUrls.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20.0),
                child: SizedBox(
                  height: 40,
                  width: userImageUrls.length * 28.0 + 12.0,
                  child: Stack(
                    children: List.generate(
                      userImageUrls.length,
                      (index) => Positioned(
                        left: index * 28.0,
                        child: CircleAvatar(
                          radius: 19,
                          backgroundColor: color,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundImage: NetworkImage(userImageUrls[index]),
                            onBackgroundImageError: (exception, stackTrace) {
                              // fallback icon if error
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Text(
              'No users in this category.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
        ],
      ),
    );
  }
}

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16.0),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.0),
//         border: Border.all(color: color, width: 2),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             spreadRadius: 2,
//             blurRadius: 5,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       // The content of the card is wrapped in a scroll view
//       // to handle extreme cases with a very large number of images.
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min, // Takes up minimum vertical space
//           children: [
//             // Header row with title and count
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Flexible widget allows the title to wrap if it's too long
//                 Flexible(
//                   child: Text(
//                     title,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8.0),
//                   ),
//                   child: Text(
//                     count.toString(),
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                       color: color,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16), // Space between title and images
//             // Row of user avatars
//             if (userImageUrls.isNotEmpty)
//               // Using a Wrap widget to display avatars without overlap.
//               // It automatically wraps to a new line if there's not enough space.
//               Wrap(
//                 spacing: 4.0, // Horizontal space between avatars
//                 runSpacing: 4.0, // Vertical space between rows of avatars
//                 children: userImageUrls
//                     .map((url) => CircleAvatar(
//                           radius: 18,
//                           backgroundImage: NetworkImage(url),
//                           onBackgroundImageError: (exception, stackTrace) {
//                             // Handle image loading errors gracefully
//                           },
//                         ))
//                     .toList(),
//               )
//             else
//               // Show a message if there are no users
//               Text(
//                 'No users in this category.',
//                 style: TextStyle(color: Colors.grey[600]),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
