// File: created_quiz_screen.dart
// Screen for managing a created quiz after submission.
// Displays answer sheets, supports marking via image upload, deletion, filtering,
// and navigation to result analysis or quiz detail views.
// Includes support for offline handling, search, multi-select, and marking summary dialogs.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/card/custom_card.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/overlay/offline_screen_widget.dart';
import 'package:automark/src/common_widgets/overlay/overlay_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/answer_sheet_controller.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/marked_sheet_screen.dart';
import 'package:automark/src/features/core/screens/home/quiz_details_screen.dart';
import 'package:automark/src/features/core/screens/home/view_analysis_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CreatedQuizScreen extends StatefulWidget {
  final QuizModel quiz;

  const CreatedQuizScreen({super.key, required this.quiz});

  @override
  State<CreatedQuizScreen> createState() => _CreatedQuizScreenState();
}

class _CreatedQuizScreenState extends State<CreatedQuizScreen> with RouteAware {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTopButton = false;

  late final AnswerSheetController controller;
  final networkController = Get.find<NetworkController>();

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  List<File> _imageFiles = [];

  bool isMultiSelectMode = false;
  Set<String> selectedAnswerSheetIds = {};

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final FocusNode _searchFocusNode = FocusNode();

  final RouteObserver<PageRoute> routeObserver =
      Get.find<RouteObserver<PageRoute>>();

  // Initializes controllers and listeners.
  // Subscribes to scroll, search, and network connectivity events.
  @override
  void initState() {
    super.initState();
    controller = Get.put(AnswerSheetController(widget.quiz.quizID!));

    // Show button when scrolling down
    _scrollController.addListener(() {
      if (_scrollController.offset >= 150 && !_showScrollToTopButton) {
        setState(() => _showScrollToTopButton = true);
      } else if (_scrollController.offset < 150 && _showScrollToTopButton) {
        setState(() => _showScrollToTopButton = false);
      }
    });

    // Listen for network connectivity changes
    ever(networkController.isOnline, (isOnline) {
      if (isOnline) {
        // Trigger a refresh when the device goes online
        controller.fetchAnswerSheetData();
      }
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  // Disposes controllers and unsubscribes from the route observer.
  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Subscribes the route observer when dependencies change.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  // Unfocuses the search field when returning from another screen.
  @override
  void didPopNext() {
    _searchFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isMultiSelectMode,
      onPopInvokedWithResult: (bool didPop, dynamic result) => {
        if (isMultiSelectMode)
          {
            setState(() {
              isMultiSelectMode = false;
              selectedAnswerSheetIds.clear();
            })
          }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
            appBar: AppBar(
              leading: isMultiSelectMode
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          isMultiSelectMode = false;
                          selectedAnswerSheetIds.clear();
                        });
                      },
                    )
                  : IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(CupertinoIcons.back),
                    ),
              title: Text(widget.quiz.quizName),
              centerTitle: true,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: isMultiSelectMode
                      ? IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: selectedAnswerSheetIds.isEmpty
                              ? null
                              : () {
                                  _showDeleteAnswerSheetsDialog(context);
                                },
                        )
                      : IconButton(
                          onPressed: () {
                            Get.to(
                              QuizDetailsScreen(quiz: widget.quiz),
                              transition: Transition.rightToLeft,
                            );
                          },
                          icon: const Icon(Icons.folder),
                        ),
                ),
              ],
            ),
            body: Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    await controller.fetchAnswerSheetData();
                  },
                  child: Obx(() {
                    final answerSheets = controller.getAnswerSheetData();

                    if (answerSheets == null &&
                        !networkController.isOnline.value) {
                      return const OfflineScreen();
                    }

                    if (answerSheets == null) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final filteredAnswerSheets = _searchQuery.isEmpty
                        ? answerSheets
                        : answerSheets.where((sheet) {
                            final name = sheet.studentName.toLowerCase();
                            return name.contains(_searchQuery);
                          }).toList();

                    return ListView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(defaultSize),
                        children: [
                          Column(children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      _showPerformMarkingDialog(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.mainRedColor,
                                      side: const BorderSide(
                                          color: AppColors.mainRedColor),
                                    ),
                                    child: const Text(performMarking),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      answerSheets.isNotEmpty
                                          ? Get.to(
                                              ViewAnalysisScreen(
                                                quiz: widget.quiz,
                                                answerSheets: answerSheets,
                                              ),
                                              transition:
                                                  Transition.rightToLeft,
                                            )
                                          : showCustomSnackbar(
                                              "Unable to View Analysis",
                                              "Sorry, you must have at least one marked answer sheet to view the analysis.",
                                              duration: 5);
                                    },
                                    child: const Text(viewAnalysis),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            answerSheets.isNotEmpty
                                ? Column(
                                    children: [
                                      TextField(
                                        focusNode: _searchFocusNode,
                                        controller: _searchController,
                                        decoration: InputDecoration(
                                          hintText: searchByStudentName,
                                          prefixIcon: const Icon(Icons.search),
                                          suffixIcon: _searchQuery.isNotEmpty
                                              ? IconButton(
                                                  icon: const Icon(Icons.clear),
                                                  onPressed: () {
                                                    _searchController.clear();
                                                  },
                                                )
                                              : null,
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 15),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 15.0,
                                      ),
                                      Text(
                                        _searchQuery.isNotEmpty
                                            ? "$relatedAnswerSheet${filteredAnswerSheets.length > 1 ? 's' : ''}: ${filteredAnswerSheets.length}"
                                            : "$totalAnswerSheet${answerSheets.length > 1 ? 's' : ''}: ${answerSheets.length}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 15.0,
                                      ),
                                      ...filteredAnswerSheets.map(
                                          (answerSheet) =>
                                              _buildAnswerSheetCard(
                                                  answerSheet)),
                                    ],
                                  )
                                : const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: defaultSize, vertical: 2.5),
                                    child: Text(
                                      noAnswerSheetMarkedSubtitle,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )),
                          ]),
                        ]);
                  }),
                ),
                if (_showScrollToTopButton)
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: FloatingActionButton(
                      onPressed: () {
                        _scrollController.animateTo(
                          0,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      backgroundColor: AppColors.mainBlueColor,
                      child: const Icon(
                        Icons.arrow_upward,
                        color: AppColors.whiteColor,
                      ),
                    ),
                  ),
              ],
            )),
      ),
    );
  }

  // Builds a tappable card representing a single answer sheet.
  // Supports normal navigation or multi-select mode toggle.
  Widget _buildAnswerSheetCard(AnswerSheetModel answerSheet) {
    final isSelected = selectedAnswerSheetIds.contains(answerSheet.sheetID);

    return Padding(
      padding: const EdgeInsets.only(bottom: 7.5),
      child: InkWell(
        onLongPress: () {
          if (!isMultiSelectMode) {
            setState(() {
              isMultiSelectMode = true;
              selectedAnswerSheetIds.add(answerSheet.sheetID!);
            });
          }
        },
        child: CustomCard(
          icon: isMultiSelectMode
              ? (isSelected ? Icons.check_box : Icons.check_box_outline_blank)
              : Icons.insert_drive_file_rounded,
          title: answerSheet.studentName,
          titleWidget: Row(
            children: [
              Expanded(
                child: Text(
                  answerSheet.studentName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 15),
              Text(
                "$marks: ${answerSheet.marks}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          subtitle:
              "$marked ${DateFormat('yyyy-MM-dd HH:mm').format(answerSheet.createdAt!)}",
          trailing: const Icon(Icons.chevron_right),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 7.5),
          onTap: () {
            if (isMultiSelectMode) {
              setState(() {
                if (isSelected) {
                  selectedAnswerSheetIds.remove(answerSheet.sheetID);
                  if (selectedAnswerSheetIds.isEmpty) {
                    isMultiSelectMode = false;
                  }
                } else {
                  selectedAnswerSheetIds.add(answerSheet.sheetID!);
                }
              });
            } else {
              // Normal tap: open the detail screen
              Get.to(
                MarkedSheetScreen(
                  quiz: widget.quiz,
                  answerSheet: answerSheet,
                ),
                transition: Transition.rightToLeft,
              );
            }
          },
        ),
      ),
    );
  }

  // Opens a dialog allowing the user to choose marking via camera or gallery upload.
  void _showPerformMarkingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CustomDialog(
        title: performMarking,
        iconWidget: const Icon(CupertinoIcons.photo, size: 80),
        content: selectImageToUpload,
        actions: [
          ElevatedButton(
            onPressed: () async {
              await _pickImage(ImageSource.camera);
            },
            child: const Text(captureUsingCamera),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              await _pickMultipleImages();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainGreenColor,
              side: const BorderSide(color: AppColors.mainGreenColor),
            ),
            child: const Text(chooseFromGallery),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainRedColor,
              side: const BorderSide(color: AppColors.mainRedColor),
            ),
            child: const Text(cancel),
          ),
        ],
      ),
    );
  }

  // Picks a single image from the selected source, performs marking,
  // and displays the result in a dialog.
  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      // logger.i('Picked image: ${_imageFile!.path}');

      Navigator.pop(Get.context!); // Close the dialog

      if (!mounted) return;

      try {
        OverlayHelper.showOverlay(context, message: markingInProgress);
        final List<AnswerSheetModel> markedAnswerSheet = await controller
            .markAnswerSheets(widget.quiz.quizID!, [_imageFile!]);
        OverlayHelper.removeOverlay();

        if (!mounted) return;
        if (markedAnswerSheet.isNotEmpty) {
          _showMarkingResultsDialog(context, markedAnswerSheet);
        }
      } catch (e) {
        showCustomSnackbar("Perform Marking Failed", e.toString(),
            type: "error");
      }
    }
  }

  // Allows selection of multiple images from the gallery,
  // sends them for marking, and shows marking results.
  Future<void> _pickMultipleImages() async {
    // ignore: unnecessary_nullable_for_final_variable_declarations
    final List<XFile>? pickedFiles = await _picker.pickMultiImage();

    if (pickedFiles!.isNotEmpty) {
      setState(() {
        _imageFiles = pickedFiles.map((file) => File(file.path)).toList();
      });
      // logger.i('Picked ${_imageFiles.length} images');

      Navigator.pop(Get.context!); // Close the dialog

      if (!mounted) return;

      try {
        OverlayHelper.showOverlay(context, message: markingInProgress);
        final results = await controller.markAnswerSheets(
          widget.quiz.quizID!,
          _imageFiles,
        );
        OverlayHelper.removeOverlay();

        final successfulSheets = results.whereType<AnswerSheetModel>().toList();
        if (!mounted) return;
        if (successfulSheets.isNotEmpty) {
          _showMarkingResultsDialog(context, successfulSheets);
        }
      } catch (e) {
        showCustomSnackbar("Perform Marking Failed", e.toString(),
            type: "error");
      }
    }
  }

  // Displays a dialog showing the results of the marking operation.
  // Lists marked answer sheets and provides navigation options.
  void _showMarkingResultsDialog(
      BuildContext context, List<AnswerSheetModel> answerSheets) {
    final isSingle = answerSheets.length == 1;

    showDialog(
      context: context,
      builder: (context) => CustomDialog(
        title: markingResult,
        contentWidget: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isSingle
                      ? 'Marked 1 answer sheet successfully'
                      : 'Marked ${answerSheets.length} answer sheets successfully',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                if (isSingle)
                  _buildAnswerSheetListTile(context, answerSheets.first)
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.3,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: answerSheets.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) =>
                          _buildAnswerSheetListTile(
                              context, answerSheets[index]),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showPerformMarkingDialog(context);
            },
            child: const Text(markAnotherPaper),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainRedColor,
              side: const BorderSide(color: AppColors.mainRedColor),
            ),
            child: const Text(cancel),
          ),
        ],
      ),
    );
  }

  // Builds a ListTile for a single marked answer sheet inside a dialog.
  // Allows navigation to detailed sheet view.
  Widget _buildAnswerSheetListTile(
      BuildContext context, AnswerSheetModel sheet) {
    return ListTile(
      title: Text(sheet.studentName),
      subtitle: Text('$marks: ${sheet.marks}'),
      trailing: const Icon(Icons.chevron_right),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      onTap: () {
        Navigator.pop(context); // close dialog
        Get.to(
          MarkedSheetScreen(
            quiz: widget.quiz,
            answerSheet: sheet,
          ),
          transition: Transition.rightToLeft,
        );
      },
    );
  }

  // Displays a confirmation dialog to delete selected answer sheets.
  // Handles confirmation and invokes deletion logic.
  void _showDeleteAnswerSheetsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isLoadingDelete],
        child: CustomDialog(
          title: deleteAnswerSheet,
          iconWidget: const Icon(
            Icons.delete_forever,
            size: 80,
            color: AppColors.mainRedColor,
          ),
          content:
              "Delete ${selectedAnswerSheetIds.length} selected answer sheet${selectedAnswerSheetIds.length > 1 ? 's' : ''}? $thisActionCannotBeUndone",
          actions: [
            LoadingButton(
              isLoading: controller.isLoadingDelete,
              text: delete,
              expand: false,
              onPressed: () async {
                await controller.deleteAnswerSheets(widget.quiz.quizID!,
                    selectedAnswerSheetIds.toList(), context, false);
                setState(() {
                  isMultiSelectMode = false;
                  selectedAnswerSheetIds.clear();
                });
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainRedColor,
                side: const BorderSide(color: AppColors.mainRedColor),
              ),
              child: const Text(cancel),
            ),
          ],
        ),
      ),
    );
  }
}
