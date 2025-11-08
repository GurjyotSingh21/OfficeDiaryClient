import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class StatusCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final List<String> userNames;
  final List<String> userProfile;

  const StatusCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.userNames,
    required this.userProfile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final avatarCount = userNames.length > 5
        ? 6
        : userNames.length; // Include +N avatar if needed

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          if (!isDark)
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
          // Title + Count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          ),

          // Avatars with initials
          if (userNames.isNotEmpty)
            Container(
              height: 40,
              constraints: BoxConstraints(
                maxWidth:
                    MediaQuery.of(context).size.width -
                    32, // Adjust based on padding
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: avatarCount > 1
                      ? (avatarCount - 1) * 28.0 + 36.0
                      : 36.0,
                  height: 40,
                  child: Stack(
                    children: [
                      ...List.generate(
                        userNames.length > 5 ? 5 : userNames.length,
                        (index) {
                          final name = userNames[index];
                          final initial = name.isNotEmpty
                              ? name[0].toUpperCase()
                              : "?";

                          return Positioned(
                            left: index * 28.0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: color,
                              backgroundImage:
                                  (userProfile[index] != "null" &&
                                      userProfile[index].trim().isNotEmpty)
                                  ? CachedNetworkImageProvider(
                                      userProfile[index],
                                    )
                                  : null,
                              child: Text(
                                (userProfile[index] == "null") ? initial : '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      if (userNames.length > 5)
                        Positioned(
                          left: 5 * 28.0, // Position after the 5th avatar
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: color.withValues(alpha: 0.5),
                            child: Text(
                              '+${userNames.length - 5}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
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
