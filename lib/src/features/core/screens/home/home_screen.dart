// File: home_screen.dart
// Displays the main dashboard for the user, showing all created quizzes.
// Allows quiz creation, deletion (multi-select), search filtering, and navigation to settings.
// Listens for connectivity changes to refresh quiz data and provides UI feedback like pull-to-refresh and scroll-to-top button.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/card/custom_card.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/overlay/offline_screen_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:automark/src/features/core/controllers/quiz_controller.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/created_quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/core/screens/home/create_new_quiz_screen.dart';
import 'package:automark/src/features/core/screens/settings/settings_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTopButton = false;

  final controller = Get.put(QuizController(), permanent: true);
  final networkController = Get.find<NetworkController>();

  bool isMultiSelectMode = false;
  Set<String> selectedQuizIds = {};

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final FocusNode _searchFocusNode = FocusNode();
  final RouteObserver<PageRoute> routeObserver =
      Get.find<RouteObserver<PageRoute>>();

  // Sets up UI listeners (scrolling, search) and network listeners.
  @override
  void initState() {
    super.initState();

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
        controller.fetchQuizData();
      }
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  // Cleans up controllers and listeners on widget disposal.
  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Subscribes to route observer when widget dependencies change.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  // Unfocuses search field when returning from another screen.
  @override
  void didPopNext() {
    _searchFocusNode.unfocus();
  }

  // Builds the main screen with app bar, quiz list, search bar, and FAB scroll-to-top.
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isMultiSelectMode,
      onPopInvokedWithResult: (bool didPop, dynamic result) => {
        if (isMultiSelectMode)
          {
            setState(() {
              isMultiSelectMode = false;
              selectedQuizIds.clear();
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
                          selectedQuizIds.clear();
                        });
                      },
                    )
                  : null,
              title: Text(
                automark,
                style: GoogleFonts.lobster(
                    fontSize: 25, fontWeight: FontWeight.bold),
              ),
              elevation: 0,
              actions: isMultiSelectMode
                  ? [
                      Padding(
                          padding: const EdgeInsets.only(
                              right: 8.0), // Adjust space as needed
                          child: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: selectedQuizIds.isEmpty
                                ? null
                                : () {
                                    _showDeleteQuizzesDialog(context);
                                  },
                          )),
                    ]
                  : [
                      IconButton(
                        onPressed: () {
                          Get.to(
                            const CreateNewQuizScreen(),
                            transition: Transition.rightToLeft,
                          );
                        },
                        icon: const Icon(Icons.create_new_folder_rounded),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            right: 8.0), // Adjust space as needed
                        child: IconButton(
                          onPressed: () {
                            Get.to(
                              const SettingsScreen(),
                              transition: Transition.rightToLeft,
                            );
                          },
                          icon: const Icon(Icons.settings),
                        ),
                      ),
                    ],
            ),
            body: Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    await controller.fetchQuizData();
                  },
                  child: Obx(() {
                    final quizzes = controller.getQuizData();

                    if (quizzes == null && !networkController.isOnline.value) {
                      return const OfflineScreen();
                    }

                    if (quizzes == null) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final filteredQuizzes = _searchQuery.isEmpty
                        ? quizzes
                        : quizzes.where((quiz) {
                            final name = quiz.quizName.toLowerCase();
                            return name.contains(_searchQuery);
                          }).toList();

                    return ListView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(defaultSize),
                        children: [
                          quizzes.isNotEmpty
                              ? Column(
                                  children: [
                                    TextField(
                                      focusNode: _searchFocusNode,
                                      controller: _searchController,
                                      decoration: InputDecoration(
                                        hintText: searchByQuizTitle,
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
                                          ? "$relatedQuiz${filteredQuizzes.length > 1 ? 'zes' : ''}: ${filteredQuizzes.length}"
                                          : "$totalQuiz${quizzes.length > 1 ? 'zes' : ''}: ${quizzes.length}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 15.0,
                                    ),
                                    ...filteredQuizzes
                                        .map((quiz) => _buildQuizCard(quiz))
                                  ],
                                )
                              : const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: defaultSize, vertical: 10),
                                  child: Text(
                                    noQuizCreatedSubtitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ))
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

  // Builds each quiz card and handles tap/long-press logic (select, delete, navigate).
  Widget _buildQuizCard(QuizModel quiz) {
    final isSelected = selectedQuizIds.contains(quiz.quizID);

    return Padding(
      padding: const EdgeInsets.only(bottom: 7.5),
      child: InkWell(
        onLongPress: () {
          if (!isMultiSelectMode) {
            setState(() {
              isMultiSelectMode = true;
              selectedQuizIds.add(quiz.quizID!);
            });
          }
        },
        child: CustomCard(
          icon: isMultiSelectMode
              ? (isSelected ? Icons.check_box : Icons.check_box_outline_blank)
              : Icons.folder,
          title: quiz.quizName,
          subtitle:
              "$created ${DateFormat('yyyy-MM-dd HH:mm').format(quiz.createdAt!)}",
          trailing: const Icon(Icons.chevron_right),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          onTap: () {
            if (isMultiSelectMode) {
              setState(() {
                if (isSelected) {
                  selectedQuizIds.remove(quiz.quizID);
                  if (selectedQuizIds.isEmpty) {
                    isMultiSelectMode = false;
                  }
                } else {
                  selectedQuizIds.add(quiz.quizID!);
                }
              });
            } else {
              Get.to(
                CreatedQuizScreen(quiz: quiz),
                transition: Transition.rightToLeft,
              );
            }
          },
        ),
      ),
    );
  }

  // Shows confirmation dialog for deleting selected quizzes.
  void _showDeleteQuizzesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isLoadingDelete],
        child: CustomDialog(
          title: deleteQuiz,
          iconWidget: const Icon(
            Icons.delete_forever,
            size: 80,
            color: AppColors.mainRedColor,
          ),
          content:
              "Delete ${selectedQuizIds.length} selected quiz${selectedQuizIds.length > 1 ? 'zes' : ''}? $thisActionCannotBeUndone",
          actions: [
            LoadingButton(
              isLoading: controller.isLoadingDelete,
              text: delete,
              onPressed: () async {
                await controller.deleteQuizzes(
                    selectedQuizIds.toList(), context, false);
                setState(() {
                  isMultiSelectMode = false;
                  selectedQuizIds.clear();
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
