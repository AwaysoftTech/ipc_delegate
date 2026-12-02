import 'package:ipc_delegates/core/utils/images.dart';
import 'package:ipc_delegates/core/utils/local_strings.dart';

import 'package:ipc_delegates/data/controller/session_quiz/session_quiz_controller.dart';
import 'package:ipc_delegates/data/repo/session_quiz/session_quiz_repo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ipc_delegates/core/utils/dimensions.dart';
import 'package:ipc_delegates/data/services/api_service.dart';
import 'package:ipc_delegates/view/components/app-bar/custom_appbar.dart';
import 'package:ipc_delegates/view/components/custom_loader/custom_loader.dart';

import 'package:ipc_delegates/core/helper/shared_preference_helper.dart';

import 'package:ipc_delegates/view/components/buttons/rounded_button.dart';
import 'package:ipc_delegates/view/components/text-form-field/custom_text_field.dart';
import 'package:ipc_delegates/view/components/dialog/warning_dialog.dart';

class SessionQuizAddScreen extends StatefulWidget {
  const SessionQuizAddScreen({super.key, required this.arguments});

  final Map<String, dynamic> arguments;

  @override
  State<SessionQuizAddScreen> createState() => _SessionQuizAddScreenState();
}

class _SessionQuizAddScreenState extends State<SessionQuizAddScreen>
{
  final formKey = GlobalKey<FormState>();

  bool showFab = true;
  String sessionId = "";
  String speakerId = "";
  String attendeeId = "";
  String eventId = "";
  late final controller;
  late SessionQuizRepo sessionQuizRepo;

  @override
  void initState()
  {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(SessionQuizRepo(apiClient: Get.find()));
    controller = Get.put(SessionQuizController(sessionQuizRepo: Get.find()));
    sessionQuizRepo = Get.put(SessionQuizRepo(apiClient: Get.find()));

    super.initState();

    controller.isLoading = false;

    // Get the arguments
    final args = widget.arguments;
    speakerId = args['speaker_id'];
    sessionId = args['session_id'];

    attendeeId = sessionQuizRepo.apiClient.sharedPreferences.getString(SharedPreferenceHelper.attendeeId) ?? "";
    eventId = sessionQuizRepo.apiClient.sharedPreferences.getString(SharedPreferenceHelper.eventId)!;
  }

  ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    controller.isLoading = false;
    controller.isSubmitLoading = false;
    scrollController.removeListener(() {});
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return GetBuilder<SessionQuizController>(
      builder: (controller) => SafeArea(
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F7FC),
          appBar: CustomAppBar(
            title: LocalStrings.str_session_quiz_title.tr,
            bgColor: primaryColor,
          ),
          body: controller.isLoading
              ? const CustomLoader()
              : Stack(
            children: [
              // Background decoration
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primaryColor,
                        primaryColor.withOpacity(0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(35),
                      bottomRight: Radius.circular(35),
                    ),
                  ),
                ),
              ),

              SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  16, 20, 16, 30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Information
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 65,
                            width: 65,
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.10),
                              borderRadius:
                              BorderRadius.circular(18),
                            ),
                            child: Center(
                              child: Image.asset(
                                MyImages.question,
                                height: 40,
                                width: 40,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  LocalStrings
                                      .str_session_quiz_title.tr,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF172B4D),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  LocalStrings
                                      .str_session_quiz_title_des.tr,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Section Heading
                    const Text(
                      'Ask Your Question',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF172B4D),
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Share your questions with the session speaker.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF718096),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Question Form
                    _attendeeDetail(controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _attendeeDetail(SessionQuizController controller) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Form Header
            Row(
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  color: primaryColor,
                  size: 27,
                ),
                const SizedBox(width: 9),
                const Text(
                  'Your Question',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172B4D),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Text(
              'Enter your question below',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF8994A5),
              ),
            ),

            const SizedBox(height: 20),

            // Question Text Field
            CustomTextField(
              animatedLabel: true,
              needOutlineBorder: true,
              labelText:
              LocalStrings.str_session_quiz_lbl_message.tr,
              textInputType: TextInputType.multiline,
              maxLines: 7,
              focusNode: controller.messageFocusNode,
              controller: controller.messageController,
              inputAction: TextInputAction.newline,
              onChanged: (value) {},
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please Enter Question'.tr;
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            // Information Text
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: primaryColor,
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Please keep your question clear and relevant '
                        'to the current session.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xFF8994A5),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: primaryColor.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    const WarningAlertDialog()
                        .warningAlertDialog(
                      context,
                          () {
                        Get.back();

                        controller.addQuestionUs(
                          context,
                          attendeeId,
                          speakerId,
                          sessionId,
                          eventId,
                        );
                      },
                      title: 'Confirm to',
                      image: MyImages.question,
                      subTitle: 'Submit Question',
                    );
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.send_rounded,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      LocalStrings.str_session_quiz_b_send_now.tr,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


}