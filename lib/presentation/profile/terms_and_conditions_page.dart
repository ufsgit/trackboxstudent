import 'package:anandhu_s_application4/core/app_export.dart';
import 'package:anandhu_s_application4/core/colors_res.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(16.0),
          child: InkWell(
            onTap: () {
              Get.back();
            },
            child: CircleAvatar(
              radius: 15,
              backgroundColor: ColorResources.colorBlue100,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.arrow_back_ios,
                  size: 14,
                  color: ColorResources.colorBlack.withOpacity(.8),
                ),
              ),
            ),
          ),
        ),
        titleSpacing: 0,
        title: Text(
          'Terms and Conditions',
          style: GoogleFonts.plusJakartaSans(
            color: ColorResources.colorgrey700,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: const TermsAndConditionsContent(),
    );
  }
}

class TermsAndConditionsContent extends StatelessWidget {
  const TermsAndConditionsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.0),
            // ── Terms of Service ────────────────────────────────────────
            Container(
              width: Get.width,
              decoration: BoxDecoration(color: ColorResources.colorgrey100),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Effective Date: January 30, 2026\n\n'
                  'Welcome to the Happy English Academy application. By using our services, you agree to the following terms and conditions. Please read them carefully.\n\n'
                  '1. General Terms\n'
                  'By using our app, you agree to comply with all applicable laws and regulations. You must be at least 18 years old or have parental consent to use our services.\n\n'
                  '2. Chats\n'
                  'You may use our chat features for communication with mentors and other users. Any abusive or inappropriate behaviour will not be tolerated and may result in suspension or termination of your account.\n\n'
                  '3. Intellectual Property\n'
                  'All content provided through our application, including course materials and mentor content, is protected by intellectual property laws. You may not reproduce or distribute any content without our explicit permission.\n\n'
                  '4. Limitation of Liability\n'
                  'We are not liable for any damages resulting from the use or inability to use our services. This includes but is not limited to direct, indirect, incidental, or consequential damages.\n\n'
                  '5. Changes to Terms\n'
                  'We may update these terms and conditions from time to time. Any changes will be posted on this page, and it is your responsibility to review them periodically.\n\n'
                  '6. Contact Us\n'
                  'If you have any questions or concerns about these terms and conditions, please contact us at www.Trackbox.com',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Plus Jakarta Sans',
                    color: ColorResources.colorgrey700,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.0),
            // ── Community Guidelines ─────────────────────────────────────
            Container(
              width: Get.width,
              decoration: BoxDecoration(
                color: ColorResources.colorBlue100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.policy_outlined,
                            color: ColorResources.colorBlue500, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Community Guidelines',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ColorResources.colorgrey700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'To ensure a safe and productive learning environment, all users must follow these Community Guidelines when using the chat and content features of the app:\n\n'
                      '• Be Respectful: Treat every member with dignity. Harassment, bullying, or intimidation of any kind is strictly prohibited.\n\n'
                      '• No Inappropriate Content: Do not share offensive, sexually explicit, hateful, violent, or otherwise harmful content. All content must be suitable for an educational setting.\n\n'
                      '• No Spam: Avoid sending repetitive, irrelevant, or promotional messages. Keep conversations relevant to learning.\n\n'
                      '• Protect Privacy: Do not share personal information of other users without their consent.\n\n'
                      '• Follow the Law: Do not share copyrighted material or engage in any illegal activity.\n\n'
                      '• Report Violations: If you encounter content or behaviour that violates these guidelines, use the in-app "Report" function to notify us. Long-press any message to report it, or tap the menu icon (⋮) in a chat to report a user.\n\n'
                      '• Consequences: Violations may result in a warning, content removal, account suspension, or permanent ban depending on severity. We reserve the right to take action without prior notice.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Plus Jakarta Sans',
                        color: ColorResources.colorgrey700,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 32.0),
          ],
        ),
      ),
    );
  }
}
