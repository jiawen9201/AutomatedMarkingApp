// File: bounding_box_editor_dialog.dart
// Provides a dialog for manually editing the bounding box (BBX) of a student's handwritten answer on the answer sheet image.
// Supports zooming, panning, dragging, and resizing the box using corner handles.

import 'package:automark/src/common_widgets/answer_sheet/annotated_answer_sheet.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

class BoundingBoxEditorDialog extends StatefulWidget {
  final int index;
  final String imageUrl;
  final BoundingBox? initialBox;
  final void Function(BoundingBox updatedBox) onSave;

  const BoundingBoxEditorDialog({
    super.key,
    required this.index,
    required this.imageUrl,
    this.initialBox,
    required this.onSave,
  });

  @override
  State<BoundingBoxEditorDialog> createState() =>
      _BoundingBoxEditorDialogState();
}

class _BoundingBoxEditorDialogState extends State<BoundingBoxEditorDialog> {
  late BoundingBox box;

  // For dragging
  Offset? dragStartOffset;
  late double startLeft, startTop, startRight, startBottom;

  // For resizing, track which handle is active: 'topLeft', 'topRight', 'bottomLeft', 'bottomRight'
  String? activeHandle;

  final TransformationController _transformationController =
      TransformationController();

  // Initialize bounding box with existing value or a centered default box.
  @override
  void initState() {
    super.initState();
    if (widget.initialBox != null) {
      box = widget.initialBox!.copy();
    } else {
      box = BoundingBox(
        left: 0.45,
        top: 0.45,
        right: 0.55,
        bottom: 0.55,
      );
    }
  }

  // Converts gesture position to original image coordinates based on the zoom/pan matrix.
  Offset _toOriginalCoordinates(Offset localPos) {
    final matrix = _transformationController.value;
    final invertedMatrix = Matrix4.inverted(matrix);

    final Vector3 position = Vector3(localPos.dx, localPos.dy, 0);
    final Vector3 transformed = invertedMatrix.transform3(position);
    return Offset(transformed.x, transformed.y);
  }

  // Begins a drag operation, either moving the entire box or resizing based on active handle.
  void _startDrag(DragStartDetails details, String? handle) {
    // Convert start drag local pos into original coords
    dragStartOffset = _toOriginalCoordinates(details.localPosition);

    startLeft = box.left;
    startTop = box.top;
    startRight = box.right;
    startBottom = box.bottom;
    activeHandle = handle;
  }

  // Updates the box's position or size during drag, constrained to image bounds.
  void _onDrag(DragUpdateDetails details, Size imageSize) {
    // Convert updated gesture position to original coords
    final currentPos = _toOriginalCoordinates(details.localPosition);
    final dx = currentPos.dx - (dragStartOffset?.dx ?? 0);
    final dy = currentPos.dy - (dragStartOffset?.dy ?? 0);

    double deltaX = dx / imageSize.width;
    double deltaY = dy / imageSize.height;

    setState(() {
      if (activeHandle == null) {
        // Drag whole box
        double boxWidth = box.right - box.left;
        double boxHeight = box.bottom - box.top;

        double newLeft = (startLeft + deltaX).clamp(0.0, 1.0 - boxWidth);
        double newTop = (startTop + deltaY).clamp(0.0, 1.0 - boxHeight);

        box.left = newLeft;
        box.top = newTop;
        box.right = newLeft + boxWidth;
        box.bottom = newTop + boxHeight;
      } else {
        const minBoxSize = 0.01;
        // Resize
        switch (activeHandle) {
          case 'topLeft':
            box.left = (startLeft + deltaX).clamp(0.0, box.right - minBoxSize);
            box.top = (startTop + deltaY).clamp(0.0, box.bottom - minBoxSize);
            break;
          case 'topRight':
            box.right = (startRight + deltaX).clamp(box.left + minBoxSize, 1.0);
            box.top = (startTop + deltaY).clamp(0.0, box.bottom - minBoxSize);
            break;
          case 'bottomLeft':
            box.left = (startLeft + deltaX).clamp(0.0, box.right - minBoxSize);
            box.bottom = (startBottom + deltaY).clamp(box.top + minBoxSize, 1.0);
            break;
          case 'bottomRight':
            box.right = (startRight + deltaX).clamp(box.left + minBoxSize, 1.0);
            box.bottom = (startBottom + deltaY).clamp(box.top + minBoxSize, 1.0);
            break;
        }
      }
    });
  }

  // Ends the drag and resets tracking variables.
  void _endDrag(DragEndDetails details) {
    dragStartOffset = null;
    activeHandle = null;
  }

  // Builds a draggable handle for resizing at a given image-relative position.
  Widget _buildHandle(Offset pos, Size imageSize, String handleKey) {
    double handleSize = (imageSize.width + imageSize.height) / 2 * 0.02; // ~2%
    handleSize = handleSize.clamp(
        8.0, 16.0); // Clamp to avoid being too small or too large

    return Positioned(
      left: pos.dx - handleSize / 2,
      top: pos.dy - handleSize / 2,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (d) => _startDrag(d, handleKey),
        onPanUpdate: (d) => _onDrag(d, imageSize),
        onPanEnd: _endDrag,
        child: Container(
          width: handleSize,
          height: handleSize,
          alignment: Alignment.center,
          child: Container(
            width: handleSize * 0.6,
            height: handleSize * 0.6,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(handleSize * 0.3),
              border: Border.all(color: Colors.white, width: 1),
            ),
          ),
        ),
      ),
    );
  }

  // Builds the bounding box editor dialog with zoomable image and adjustable box overlays.
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return CustomDialog(
      title: "$edit Q.${widget.index + 1}'s Position",
      // Loads image dimensions before rendering the zoomable bounding box editor.
      contentWidget: FutureBuilder<Size>(
        future: getImageSize(widget.imageUrl),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final imageSize = snapshot.data!;

          if (imageSize.width == 0 || imageSize.height == 0) {
            return const Center(child: Text("Invalid image dimensions"));
          }

          final aspectRatio = imageSize.width / imageSize.height;
          final imageWidth = screenWidth - 5 * defaultSize;
          final imageHeight = imageWidth / aspectRatio;

          return SizedBox(
            // Uses InteractiveViewer for zooming and panning around the answer sheet.
            child: InteractiveViewer(
              transformationController: _transformationController,
              panEnabled: true,
              scaleEnabled: true,
              maxScale: 5.0,
              minScale: 1.0,
              child: Stack(
                children: [
                  // Underlying answer sheet image.
                  Image.network(
                    widget.imageUrl,
                    width: imageWidth,
                    height: imageHeight,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text("Failed to load image"),
                    ),
                  ),

                  // Draggable bounding box overlay.
                  Positioned(
                    left: box.left * imageWidth,
                    top: box.top * imageHeight,
                    width: (box.right - box.left) * imageWidth,
                    height: (box.bottom - box.top) * imageHeight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onPanStart: (d) => _startDrag(d, null),
                      onPanUpdate: (d) =>
                          _onDrag(d, Size(imageWidth, imageHeight)),
                      onPanEnd: _endDrag,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.blue,
                            width: 1.5,
                          ),
                          color: Colors.blue.withValues(alpha: 0.15),
                        ),
                      ),
                    ),
                  ),

                  // Four draggable corner handles.
                  _buildHandle(
                    Offset(box.left * imageWidth, box.top * imageHeight),
                    Size(imageWidth, imageHeight),
                    'topLeft',
                  ),
                  _buildHandle(
                    Offset(box.right * imageWidth, box.top * imageHeight),
                    Size(imageWidth, imageHeight),
                    'topRight',
                  ),
                  _buildHandle(
                    Offset(box.left * imageWidth, box.bottom * imageHeight),
                    Size(imageWidth, imageHeight),
                    'bottomLeft',
                  ),
                  _buildHandle(
                    Offset(box.right * imageWidth, box.bottom * imageHeight),
                    Size(imageWidth, imageHeight),
                    'bottomRight',
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [
        Row(
          children: [
            Expanded(
              // Cancel button dismisses dialog without saving.
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainRedColor,
                  side: const BorderSide(color: AppColors.mainRedColor),
                ),
                child: const Text(cancel),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              // Save button returns the updated bounding box to the parent via callback.
              child: ElevatedButton(
                onPressed: () {
                  widget.onSave.call(box.copy());
                  Navigator.pop(context);
                },
                child: const Text(save),
              ),
            ),
          ],
        )
      ],
    );
  }
}
