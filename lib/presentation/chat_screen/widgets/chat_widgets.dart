import 'package:anandhu_s_application4/core/app_export.dart';
import 'package:anandhu_s_application4/core/colors_res.dart';
import 'package:anandhu_s_application4/core/utils/extentions.dart';
import 'package:anandhu_s_application4/http/socket_io.dart';
import 'package:anandhu_s_application4/presentation/chat_screen/controller/chat_controller.dart';
import 'package:anandhu_s_application4/presentation/chat_screen/controller/moderation_service.dart';
import 'package:anandhu_s_application4/presentation/home_page/controller/home_controller.dart';
import 'package:anandhu_s_application4/presentation/home_page/models/home_model.dart';
import 'package:anandhu_s_application4/presentation/home_page/video_individual_screen.dart';
import 'package:anandhu_s_application4/presentation/profile/controller/profile_controller.dart';
import 'package:anandhu_s_application4/widgets/custom_icon_button.dart';
import 'package:anandhu_s_application4/widgets/custom_text_form_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// _showReportUserDialog — Report a teacher/HOD from the chat AppBar menu
// ---------------------------------------------------------------------------
void _showReportUserDialog(
    BuildContext context, String teacherName, int teacherId) {
  final List<String> reportReasons = [
    'Inappropriate behaviour',
    'Harassment or bullying',
    'Sending spam or irrelevant messages',
    'Sharing offensive content',
    'Impersonation',
    'Other',
  ];

  String? selectedReason;
  bool isSubmitting = false;
  String? validationError;
  final TextEditingController commentsController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Report $teacherName',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: ColorResources.colorgrey700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select a reason for reporting this user.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: ColorResources.colorgrey500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...reportReasons.map((reason) {
                    return RadioListTile<String>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        reason,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: ColorResources.colorgrey700,
                        ),
                      ),
                      value: reason,
                      groupValue: selectedReason,
                      activeColor: ColorResources.colorBlue500,
                      onChanged: isSubmitting
                          ? null
                          : (value) {
                              setSheetState(() {
                                selectedReason = value;
                                validationError = null;
                              });
                            },
                    );
                  }).toList(),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentsController,
                    maxLines: 2,
                    enabled: !isSubmitting,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Additional comments (optional)',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: ColorResources.colorgrey500,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                  ),
                  if (validationError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      validationError!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedReason == null
                            ? Colors.red[700]!.withOpacity(0.6)
                            : Colors.red[700],
                        disabledBackgroundColor:
                            Colors.red[700]!.withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (selectedReason == null) {
                                setSheetState(() {
                                  validationError =
                                      'Please select a reason before submitting.';
                                });
                                return;
                              }
                              setSheetState(() {
                                isSubmitting = true;
                                validationError = null;
                              });
                              try {
                                final result =
                                    await ModerationService.reportUser(
                                  teacherId: teacherId,
                                  teacherName: teacherName,
                                  reason: selectedReason!,
                                  additionalComments:
                                      commentsController.text.trim(),
                                );

                                if (result.success) {
                                  if (ctx.mounted) {
                                    Navigator.of(ctx).pop();
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          result.message,
                                          style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13),
                                        ),
                                        backgroundColor: Colors.red[700],
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                } else {
                                  setSheetState(() {
                                    isSubmitting = false;
                                    validationError = result.message;
                                  });
                                }
                              } catch (e) {
                                setSheetState(() {
                                  isSubmitting = false;
                                  validationError =
                                      'Failed to submit report. Please try again.';
                                });
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'Submit Report',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(() => commentsController.dispose());
}

// ---------------------------------------------------------------------------
// _showBlockUserDialog — Block or unblock a teacher/user from the chat AppBar menu
// ---------------------------------------------------------------------------
void _showBlockUserDialog(
    BuildContext context, String teacherName, int teacherId,
    {bool isUnblock = false}) {
  showDialog(
    context: context,
    builder: (ctx) {
      bool isSubmitting = false;
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              isUnblock ? 'Unblock $teacherName?' : 'Block $teacherName?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ColorResources.colorgrey700,
              ),
            ),
            content: Text(
              isUnblock
                  ? 'Are you sure you want to unblock $teacherName? You will be able to message and call this user again.'
                  : 'Are you sure you want to block $teacherName? You will no longer receive messages or calls from this user.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: ColorResources.colorgrey700.withOpacity(0.8),
                height: 1.4,
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.plusJakartaSans(
                    color: ColorResources.colorgrey500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isUnblock
                      ? ColorResources.colorBlue500
                      : Colors.red[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() => isSubmitting = true);
                        try {
                          final result = isUnblock
                              ? await ModerationService.unblockUser(
                                  teacherId: teacherId,
                                )
                              : await ModerationService.blockUser(
                                  teacherId: teacherId,
                                  teacherName: teacherName,
                                );

                          if (result.success) {
                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result.message,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13),
                                  ),
                                  backgroundColor: isUnblock
                                      ? ColorResources.colorBlue500
                                      : Colors.red[700],
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          } else {
                            setDialogState(() => isSubmitting = false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result.message,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13),
                                  ),
                                  backgroundColor: Colors.redAccent,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          setDialogState(() => isSubmitting = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isUnblock
                                      ? 'Failed to unblock user. Please try again.'
                                      : 'Failed to block user. Please try again.',
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13),
                                ),
                                backgroundColor: Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        isUnblock ? 'Unblock User' : 'Block User',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          );
        },
      );
    },
  );
}

// ---------------------------------------------------------------------------
// _showCommunityGuidelines — scrollable bottom sheet with community rules
// ---------------------------------------------------------------------------
void _showCommunityGuidelines(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollController) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Community Guidelines',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: ColorResources.colorgrey700,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _guidelineItem(
                        icon: Icons.volunteer_activism_outlined,
                        title: 'Be Respectful',
                        body:
                            'Treat every member of the community with respect. Harassment, bullying, or any form of intimidation is strictly prohibited.',
                      ),
                      _guidelineItem(
                        icon: Icons.no_adult_content_outlined,
                        title: 'No Inappropriate Content',
                        body:
                            'Do not share offensive, sexually explicit, hateful, or violent content. Content must be appropriate for an educational environment.',
                      ),
                      _guidelineItem(
                        icon: Icons.block_outlined,
                        title: 'No Spam',
                        body:
                            'Avoid sending repetitive, irrelevant, or promotional messages. Keep conversations focused on learning.',
                      ),
                      _guidelineItem(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Protect Privacy',
                        body:
                            'Do not share personal information of others without their consent. Respect the privacy of your teachers and fellow students.',
                      ),
                      _guidelineItem(
                        icon: Icons.gavel_outlined,
                        title: 'Follow the Law',
                        body:
                            'Do not share copyrighted material, engage in illegal activities, or violate any applicable laws or regulations.',
                      ),
                      _guidelineItem(
                        icon: Icons.report_gmailerrorred_outlined,
                        title: 'Report Violations',
                        body:
                            'If you see content or behaviour that violates these guidelines, use the "Report" option on a message or user. Our moderation team reviews all reports.',
                      ),
                      _guidelineItem(
                        icon: Icons.warning_amber_outlined,
                        title: 'Consequences',
                        body:
                            'Violations may result in content removal, account suspension, or permanent ban depending on severity.',
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Widget _guidelineItem({
  required IconData icon,
  required String title,
  required String body,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ColorResources.colorBlue100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: ColorResources.colorBlue500, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ColorResources.colorgrey700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: ColorResources.colorgrey500,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// buildAppBar — chat screen AppBar with 3-dot menu (Report User / Guidelines)
// ---------------------------------------------------------------------------
Widget buildAppBar(String isHod, String teacherName, String profileUrl,
    int teacherId, BuildContext context) {
  final ChatHistoryController chatHistoryController =
      Get.find<ChatHistoryController>();
  final ProfileController profileController = Get.find<ProfileController>();
  return Container(
    decoration: const BoxDecoration(color: ColorResources.colorwhite),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8.h),
      child: Row(
        children: [
          // ── Back button ─────────────────────────────────────────────────
          Container(
              height: 35,
              width: 35,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: ColorResources.colorBlue100),
              child: IconButton(
                  padding: EdgeInsets.all(0),
                  onPressed: () async {
                    SharedPreferences preferences =
                        await SharedPreferences.getInstance();
                    String studentId =
                        preferences.getString('breffini_student_id') ?? '';
                    if (studentId.isNotEmpty) {
                      try {
                        chatHistoryController.getChatAndCallHistory();
                        int parsedTeacherId = (teacherId);
                        ChatSocket.leaveConversationRoom(
                            studentId.toString(), parsedTeacherId, isHod);
                      } catch (e) {
                        print('Error parsing teacherId: $e');
                      }
                    } else {
                      print('teacherId is empty');
                    }
                    Get.back();
                  },
                  icon: Icon(
                    CupertinoIcons.back,
                    color: ColorResources.colorgrey500,
                    size: 22,
                  ))),
          SizedBox(width: 12.h),
          // ── Teacher avatar ───────────────────────────────────────────────
          Container(
            height: 35.h,
            width: 35.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: CachedNetworkImageProvider(profileUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 8.h),
          // ── Teacher name ─────────────────────────────────────────────────
          Expanded(
            child: Text(
              teacherName,
              style: GoogleFonts.plusJakartaSans(
                color: ColorResources.colorgrey700,
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // ── 3-dot overflow menu ──────────────────────────────────────────
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                color: ColorResources.colorgrey500),
            onSelected: (value) {
              if (value == 'block_user') {
                _showBlockUserDialog(context, teacherName, teacherId);
              } else if (value == 'unblock_user') {
                _showBlockUserDialog(context, teacherName, teacherId,
                    isUnblock: true);
              } else if (value == 'report_user') {
                _showReportUserDialog(context, teacherName, teacherId);
              } else if (value == 'guidelines') {
                _showCommunityGuidelines(context);
              }
            },
            itemBuilder: (ctx) {
              final isBlocked =
                  ModerationService.isTeacherBlockedLocal(teacherId);
              return [
                PopupMenuItem<String>(
                  value: isBlocked ? 'unblock_user' : 'block_user',
                  child: Row(
                    children: [
                      Icon(
                          isBlocked
                              ? Icons.check_circle_outline
                              : Icons.block_outlined,
                          color: isBlocked
                              ? ColorResources.colorBlue500
                              : Colors.redAccent,
                          size: 20),
                      const SizedBox(width: 10),
                      Text(
                        isBlocked ? 'Unblock User' : 'Block User',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: isBlocked
                                ? ColorResources.colorBlue500
                                : Colors.redAccent),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'report_user',
                  child: Row(
                    children: [
                      const Icon(Icons.flag_outlined,
                          color: Colors.orangeAccent, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Report User',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14, color: ColorResources.colorgrey700),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'guidelines',
                  child: Row(
                    children: [
                      const Icon(Icons.policy_outlined,
                          color: ColorResources.colorBlue500, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Community Guidelines',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14, color: ColorResources.colorgrey700),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// buildMessageSection — message input bar (unchanged)
// ---------------------------------------------------------------------------
Widget buildMessageSection({
  void Function()? onTap,
  void Function()? onTapFile,
  void Function()? onTapDocument,
  void Function()? onStopVoice,
  void Function()? onPause,
  void Function()? onResume,
  void Function(String)? onTextChanged,
  double? height,
  required BuildContext context,
  TextEditingController? controller,
  required String fileName,
  required Widget imageWidget,
  required bool isVoiceMessage,
  required bool isRecording,
  required bool isRecordingPaused,
  required String formattedTime,
  required bool isMicOn,
  required bool isMessageTyped,
  required bool isSendingMessage,
}) {
  return Container(
    height: height ?? 64.h,
    decoration: const BoxDecoration(color: ColorResources.colorwhite),
    child: Column(
      children: [
        imageWidget,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isVoiceMessage)
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (BuildContext context) {
                        return Container(
                          decoration: const BoxDecoration(
                            color: ColorResources.colorwhite,
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16)),
                          ),
                          height: 170.h,
                          child: Column(
                            children: [
                              SizedBox(height: 12.h),
                              Container(
                                width: 36.h,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: ColorResources.colorgrey400,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              SizedBox(height: 24.h),
                              ListTile(
                                leading: const Icon(
                                  Icons.image_outlined,
                                  size: 24,
                                  color: ColorResources.colorgrey700,
                                ),
                                title: Text(
                                  'Attach photos & videos',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: ColorResources.colorgrey700,
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                onTap: onTapFile,
                              ),
                              ListTile(
                                leading: const Icon(
                                  Icons.upload_file,
                                  size: 24,
                                  color: ColorResources.colorgrey700,
                                ),
                                title: Text(
                                  'Upload file',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: ColorResources.colorgrey700,
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                onTap: onTapDocument,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: Container(
                    height: 38.h,
                    width: 38.h,
                    decoration: BoxDecoration(
                      color: ColorResources.colorgrey200,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Icon(CupertinoIcons.add),
                  ),
                ),
              if (!isVoiceMessage) SizedBox(width: 10.h),
              if (!isVoiceMessage)
                Expanded(
                  child: CustomTextFormField(
                    fillColor: ColorResources.colorgrey200,
                    filled: true,
                    height: 40.h,
                    controller: controller,
                    onTextChanged: onTextChanged,
                    hintText: "Type your message",
                    textStyle: CustomTextStyles.bodySmallBlack900.copyWith(
                      fontSize: 14.0,
                    ),
                    hintStyle: CustomTextStyles.bodySmallBluegray40001.copyWith(
                      fontSize: 14.0,
                    ),
                    textInputAction: TextInputAction.done,
                    alignment: Alignment.center,
                  ),
                )
              else
                InkWell(
                  onTap: isRecording ? onPause : onResume,
                  child: CustomIconButton(
                    height: 38.h,
                    width: 38.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFF4F7FA),
                          Color(0xFFF4F7FA),
                        ],
                      ),
                    ),
                    child: Icon(
                      isRecording ? Icons.pause : Icons.play_arrow,
                      color: const Color(0xFF283B52),
                      size: 20,
                    ),
                  ),
                ),
              SizedBox(width: 10.h),
              if (isVoiceMessage)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3E7EE),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Row(
                        children: [
                          if (isRecording)
                            Lottie.asset('assets/lottie/record.json',
                                animate: isRecording),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Row(
                            children: [
                              (isRecording)
                                  ? Text(
                                      'Recording...',
                                      style:
                                          TextStyle(color: Color(0xFF6A7487)),
                                    )
                                  : (isRecordingPaused)
                                      ? Text(
                                          'Paused...',
                                          style: TextStyle(
                                              color: Color(0xFF6A7487)),
                                        )
                                          .animate(
                                            onPlay: (controller) =>
                                                controller.repeat(),
                                          )
                                          .fadeIn(
                                              duration: 600.ms,
                                              delay: 200.ms)
                                          .scale(
                                              delay: 200.ms,
                                              curve: Curves.easeOut)
                                          .then()
                                          .fadeOut(duration: 600.ms)
                                      : Text(""),
                            ],
                          )),
                          Text(formattedTime),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: onStopVoice,
                            child: CustomIconButton(
                              height: 25.h,
                              width: 25.h,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(50),
                                  color: const Color(0xFF283B52)),
                              child: const Icon(
                                Icons.close,
                                color: Color(0xFFE3E7EE),
                                size: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                        ],
                      ),
                    ),
                  ),
                ),
              SizedBox(width: 10),
              isSendingMessage
                  ? Container(
                      height: 38.h,
                      width: 38.h,
                      padding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: CircularProgressIndicator(
                        color: ColorResources.colorBlue500,
                      ),
                    )
                  : (!isMessageTyped &&
                          !isRecording &&
                          !isRecordingPaused &&
                          fileName.isNullOrEmpty())
                      ? InkWell(
                          onTap: onTap,
                          child: CustomIconButton(
                            height: 38.h,
                            width: 38.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  ColorResources.colorBlue600,
                                  ColorResources.colorBlue600,
                                ],
                              ),
                            ),
                            child: const Icon(
                              Icons.mic,
                              color: ColorResources.colorwhite,
                              size: 18,
                            ),
                          ),
                        )
                      : InkWell(
                          onTap: onTap,
                          child: CustomIconButton(
                            height: 38.h,
                            width: 38.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  ColorResources.colorBlue600,
                                  ColorResources.colorBlue600,
                                ],
                              ),
                            ),
                            child: const Icon(
                              Icons.send,
                              color: ColorResources.colorwhite,
                              size: 18,
                            ),
                          ),
                        ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ],
    ),
  );
}
