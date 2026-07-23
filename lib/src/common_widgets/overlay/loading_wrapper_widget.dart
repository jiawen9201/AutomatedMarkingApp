// File: loading_wrapper_widget.dart
// A wrapper widget that overlays a loading state over its child based on multiple reactive boolean flags.
// Disables interaction and optionally shows a loading body or dim effect. Prevents back navigation while loading.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoadingWrapperWidget extends StatelessWidget {
  final List<RxBool> loadingStates; // List of reactive loading flags to observe
  final Widget child; // Main content to be displayed when not loading
  final Widget? loadingBody; // Optional custom widget shown during loading
  final Color dimColor; // Background dim color if no loadingBody is used

  const LoadingWrapperWidget({
    super.key,
    required this.loadingStates,
    required this.child,
    this.loadingBody,
    this.dimColor = const Color.fromARGB(128, 0, 0, 0), // Default dim effect
  });

  // Returns true if any loading state is active
  bool get isAnyLoading => loadingStates.any((state) => state.value);

  // Returns true only if all loading states are false (safe to pop)
  bool get canPop => loadingStates.every((state) => !state.value);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Prevent back button while any loading
        Obx(() => PopScope(
              canPop: canPop, // Only allow back button if ALL loading states are false
              child: const SizedBox.shrink(),
            )),

        // Main content, disables interaction if loading
        Obx(() => AbsorbPointer(
              absorbing: isAnyLoading,
              child: isAnyLoading && loadingBody != null ? loadingBody! : child,
            )),

        // Optional dim overlay when no custom loadingBody is provided
        Obx(() {
          return isAnyLoading && loadingBody == null
              ? Container(
                  color: dimColor, // Dim effect
                  width: double.infinity,
                  height: double.infinity,
                )
              : const SizedBox.shrink();
        }),
      ],
    );
  }
}
