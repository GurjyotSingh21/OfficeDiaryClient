import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oms/blocs/task/task_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oms/controllers/services/task_service.dart';

Future<bool> showSubmitDailyLogDialog({
  required BuildContext context,
  required String taskId,
}) async {
  final logController = TextEditingController();
  Map<String, dynamic>? result;
  bool isSubmitted = false;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Theme.of(context).colorScheme.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 4,
            title: Text(
              "Submit Daily Log",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: LogDialogContent(
              logController: logController,
              onSubmit: (hours, taggedImages, isValid) {
                result = {
                  "log": logController.text.trim(),
                  "hoursWorked": hours,
                  "images": taggedImages,
                };
                setState(() => isSubmitted = isValid);
              },
            ),
            actions: [
              TextButton(
                onPressed: () {
                  result = null;
                  Navigator.pop(dialogContext);
                },
                child: Text(
                  "Cancel",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: isSubmitted
                    ? () {
                        Navigator.pop(dialogContext);
                        context.read<TaskBloc>().add(
                          SubmitDailyLogEvent(
                            taskId: taskId,
                            log: result!["log"],
                            hoursWorked: result!["hoursWorked"],
                            images: result!["images"],
                          ),
                        );
                      }
                    : null,
                label: const Text("Submit"),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: isSubmitted
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.primary.withAlpha(100),
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ],
          );
        },
      );
    },
  );

  return isSubmitted &&
      result != null &&
      result!["log"].isNotEmpty &&
      result!["hoursWorked"] > 0 &&
      result!["images"].isNotEmpty;
}

class LogDialogContent extends StatefulWidget {
  final TextEditingController logController;
  final void Function(
    double hours,
    List<Map<String, dynamic>> images,
    bool isValid,
  )
  onSubmit;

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
  bool _isUploading = false;
  String? _logError = 'Log description is required';
  String? _hoursError = 'Must be greater than 0';
  String? _imagesError = 'At least one image is required';

  Future<bool> _requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await _showLocationServiceDialog(
        "Location services are disabled. Please enable them in Settings.",
      );
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        await _showLocationServiceDialog(
          "Location permission denied. Please grant access.",
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      await _showLocationServiceDialog(
        "Location permission permanently denied. Please enable in Settings > Privacy > Location Services > Office Diary.",
      );
      // Optionally open settings: await Geolocator.openAppSettings();
      return false;
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<Map<String, dynamic>?> _getGPS() async {
    try {
      if (!await _requestLocationPermission()) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return {
        "latitude": position.latitude,
        "longitude": position.longitude,
        "capturedAt": DateTime.fromMillisecondsSinceEpoch(
          position.timestamp.millisecondsSinceEpoch,
        ).toIso8601String(),
      };
    } catch (e) {
      if (e is LocationServiceDisabledException) {
        await _showLocationServiceDialog(
          "Location services disabled. Please enable them.",
        );
      } else if (e is PermissionDeniedException) {
        await _showLocationServiceDialog(
          "Location permission denied. Please grant access.",
        );
      } else {
        debugPrint("GPS Error: $e");
        await _showLocationServiceDialog(
          "Failed to get GPS data. Please try again.",
        );
      }
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> pickImagesWithGPS() async {
    setState(() => _isUploading = true);

    final picker = ImagePicker();
    final images = await picker.pickMultiImage();

    if (images.isEmpty) {
      setState(() {
        _isUploading = false;
        _imagesError = "At least one image is required";
      });
      return null;
    }

    for (final image in images) {
      final gps = await _getGPS();
      if (gps == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Failed to get GPS data"),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
        continue;
      }

      try {
        final uploadResponse = await TaskService.uploadLogsImage(image);
        final imageUrl = uploadResponse['url'];
        taggedImages.add({
          "imageUrl": imageUrl,
          "latitude": gps["latitude"],
          "longitude": gps["longitude"],
          "capturedAt": gps["capturedAt"],
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Error uploading selected image"),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }

    if (taggedImages.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Image(s) uploaded successfully"),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
      setState(() => _imagesError = null);
    } else {
      setState(() => _imagesError = "At least one image is required");
    }

    setState(() => _isUploading = false);
    widget.onSubmit(
      _hoursWorked,
      taggedImages,
      _logError == null && _hoursError == null && _imagesError == null,
    );
    return taggedImages.isEmpty ? null : taggedImages;
  }

  Future<void> _showLocationServiceDialog(String message) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Access Required"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Geolocator.openLocationSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      taggedImages.removeAt(index);
      _imagesError = taggedImages.isEmpty
          ? "At least one image is required"
          : null;
    });
  }

  void _validateLog() {
    setState(() {
      _logError = widget.logController.text.trim().isEmpty
          ? "Log description is required"
          : null;
    });
  }

  void _validateHours() {
    setState(() {
      _hoursError = _hoursWorked <= 0 ? "Must be greater than 0" : null;
    });
  }

  @override
  void initState() {
    super.initState();
    widget.logController.addListener(_validateLog);
  }

  @override
  void dispose() {
    widget.logController.removeListener(_validateLog);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Log Description
          Text(
            "Log Description",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: _logError != null
                  ? BorderSide(color: theme.colorScheme.error, width: 1.5)
                  : BorderSide(
                      color: theme.colorScheme.outlineVariant,
                      width: 1,
                    ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: widget.logController,
                    maxLines: 5,
                    minLines: 3,
                    maxLength: 100,
                    decoration: InputDecoration(
                      hintText: "Describe what you worked on today",
                      border: InputBorder.none,
                      hintStyle: textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      counterStyle: textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      errorText: _logError,
                      errorStyle: textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                    style: textTheme.bodyLarge,
                    onChanged: (_) {
                      _validateLog();
                      widget.onSubmit(
                        _hoursWorked,
                        taggedImages,
                        _logError == null &&
                            _hoursError == null &&
                            _imagesError == null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Hours Worked
          Text(
            "Hours Worked",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: _hoursError != null
                  ? BorderSide(color: theme.colorScheme.error, width: 1.5)
                  : BorderSide(
                      color: theme.colorScheme.outlineVariant,
                      width: 1,
                    ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 12,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 20,
                      ),
                      activeTrackColor: theme.colorScheme.primary,
                      inactiveTrackColor: theme.colorScheme.primary.withValues(
                        alpha: 0.2,
                      ),
                      thumbColor: theme.colorScheme.primary,
                      valueIndicatorColor: theme.colorScheme.primaryContainer,
                      valueIndicatorTextStyle: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    child: Slider(
                      value: _hoursWorked,
                      min: 0,
                      max: 12,
                      divisions: 24,
                      label: "${_hoursWorked.toStringAsFixed(1)} Hr",
                      onChanged: (val) {
                        setState(() => _hoursWorked = val);
                        _validateHours();
                        widget.onSubmit(
                          _hoursWorked,
                          taggedImages,
                          _logError == null &&
                              _hoursError == null &&
                              _imagesError == null,
                        );
                      },
                    ),
                  ),
                  Text(
                    "${_hoursWorked.toStringAsFixed(1)} Hours",
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_hoursError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _hoursError!,
                        style: textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Image Upload
          Text(
            "Upload Work Images",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          if (taggedImages.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: taggedImages.asMap().entries.map((entry) {
                final index = entry.key;
                final img = entry.value;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.network(
                          img["imageUrl"],
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const SizedBox(
                              width: 80,
                              height: 80,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.broken_image,
                                size: 80,
                                color: Colors.grey,
                              ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -8,
                      right: -8,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.onError,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: theme.colorScheme.onError,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          if (_imagesError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _imagesError!,
                style: textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton.icon(
              onPressed: _isUploading
                  ? null
                  : () async {
                      final result = await pickImagesWithGPS();
                      if (result != null) {
                        setState(() {});
                      }
                    },
              icon: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_rounded),
              label: Text(_isUploading ? "Uploading..." : "Add Images"),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                disabledBackgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.5,
                ),
                disabledForegroundColor: theme.colorScheme.onPrimary.withValues(
                  alpha: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
