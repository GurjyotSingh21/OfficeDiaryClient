import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oms/blocs/task/task_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oms/controllers/services/task_service.dart';

/// Shows the *Submit Daily Log* dialog for a given task.
///
/// Opens a dialog to collect log text, hours, and images, then dispatches
/// [SubmitDailyLogEvent] on submission.
///
/// Returns `true` if a log was sent, `false` otherwise (e.g., cancelled).
Future<bool> showSubmitDailyLogDialog({
  required BuildContext context,
  required String taskId,
}) async {
  // Gather log data (text, hours, images)
  final logController = TextEditingController();
  Map<String, dynamic>? result;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text("Submit Daily Log"),
      content: LogDialogContent(
        logController: logController,
        onSubmit: (hours, taggedImages) {
          // User pressed "Submit" inside LogDialogContent
          Navigator.pop(dialogContext); // Close the dialog
          result = {
            "log": logController.text.trim(),
            "hoursWorked": hours,
            "images": taggedImages,
          };
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text("Cancel"),
        ),
      ],
    ),
  );

  // Dispatch the event if we got valid data
  if (result != null && result!["log"].isNotEmpty) {
    context.read<TaskBloc>().add(
      SubmitDailyLogEvent(
        taskId: taskId,
        log: result!["log"],
        hoursWorked: result!["hoursWorked"],
        images: result!["images"],
      ),
    );
    return true;
  }

  return false;
}

class LogDialogContent extends StatefulWidget {
  final TextEditingController logController;
  final void Function(double hours, List<Map<String, dynamic>> images) onSubmit;

  const LogDialogContent({
    super.key,
    required this.logController,
    required this.onSubmit,
  });

  @override
  State<LogDialogContent> createState() => _LogDialogContentState();
}

class _LogDialogContentState extends State<LogDialogContent> {
  double _hoursWorked = 0;
  final List<Map<String, dynamic>> taggedImages = [];

  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  Future<Map<String, dynamic>?> getGPS() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return {
        "latitude": position.latitude,
        "longitude": position.longitude,
        "capturedAt": DateTime.fromMillisecondsSinceEpoch(
          position.timestamp.millisecondsSinceEpoch,
        ).toIso8601String(),
      };
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> pickImagesWithGPS() async {
    final hasPermission = await requestLocationPermission();
    if (!hasPermission) return null;

    final picker = ImagePicker();
    final images = await picker.pickMultiImage();

    if (images.isEmpty) return null;

    for (final image in images) {
      final gps = await getGPS();
      if (gps == null) continue;

      try {
        final uploadResponse = await TaskService.uploadLogsImage(image);
        final imageUrl = uploadResponse['url']; // extract the URL string
        taggedImages.add({
          "imageUrl": imageUrl,
          "latitude": gps["latitude"],
          "longitude": gps["longitude"],
          "capturedAt": gps["capturedAt"],
        });
      } catch (e) {
        throw ("Error uploading selected image, try again!");
      }
    }

    if (taggedImages.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image(s) uploaded successfully")),
      );
    }

    return taggedImages.isEmpty ? null : taggedImages;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: .15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📝 Log Input
            Text(
              "Daily Work Log",
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: widget.logController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Describe what you worked on today...",
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ⏱ Hours Worked Section
            Text(
              "Hours Worked",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                activeTrackColor: theme.colorScheme.primary,
                inactiveTrackColor: theme.colorScheme.primary.withValues(
                  alpha: 0.3,
                ),
                thumbColor: theme.colorScheme.primary,
                valueIndicatorColor: theme.colorScheme.primaryContainer,
              ),
              child: Slider(
                value: _hoursWorked,
                min: 0,
                max: 12,
                divisions: 24,
                label: "${_hoursWorked.toStringAsFixed(1)} hrs",
                onChanged: (val) => setState(() => _hoursWorked = val),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Selected: ${_hoursWorked.toStringAsFixed(1)} hours",
                style: textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 📸 Image Upload Section
            Text(
              "Upload Work Images",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),

            if (taggedImages.isNotEmpty)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: taggedImages
                    .map(
                      (img) => ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.network(
                            img["imageUrl"],
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 12),
            Center(
              child: ElevatedButton.icon(
                onPressed: pickImagesWithGPS,
                icon: const Icon(Icons.cloud_upload_rounded),
                label: const Text("Add Images"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ✅ Submit Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  widget.onSubmit(_hoursWorked, taggedImages);
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text(
                  "Submit Log",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
