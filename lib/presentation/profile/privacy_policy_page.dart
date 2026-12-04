import 'package:anandhu_s_application4/core/app_export.dart';
import 'package:anandhu_s_application4/core/colors_res.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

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
                padding: EdgeInsets.only(left: 4),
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
          'Privacy Policy',
          style: GoogleFonts.plusJakartaSans(
            color: ColorResources.colorgrey700,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: const PrivacyPolicyContent(),
    );
  }
}

class PrivacyPolicyContent extends StatelessWidget {
  const PrivacyPolicyContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: ColorResources.colorgrey100,
                borderRadius: BorderRadius.circular(12),
              ),
              width: Get.width,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Effective Date: January 30, 2026\n\n'
                  'Welcome to Happy English. Your privacy is of the utmost importance to us. This Privacy Policy outlines how we collect, use, disclose, and protect your personal information when you use the Happy English mobile application.\n\n'
                  '1. Information We Collect\n'
                  'We collect information necessary to provide and enhance our educational services:\n'
                  '• Account Information: Name, email address, phone number, and student profile details.\n'
                  '• Educational & Activity Data: Course progress, attendance records, study assignments, test scores, and feedback.\n'
                  '• User Content: Profile photos, speech practice audio recordings, assignment submissions, and in-app chat communications with mentors and study groups.\n'
                  '• Device Information: Device model, operating system version, and app performance logs for error troubleshooting.\n\n'
                  '2. How We Use Your Information\n'
                  'We use the information collected to:\n'
                  '• Deliver live courses, recorded materials, assignments, and educational assessments.\n'
                  '• Facilitate mentor-student chat and educational discussions.\n'
                  '• Track student progress, attendance, and generate academic performance reports.\n'
                  '• Provide customer support and resolve technical issues.\n'
                  '• Ensure community safety, moderate abusive behaviour, and prevent fraud.\n\n'
                  '3. Data Sharing & Disclosures\n'
                  'We do not sell your personal data. We only share information with trusted service providers who assist in operating the app (e.g., cloud storage and authentication services) under strict confidentiality agreements.\n'
                  'We may also disclose information if required by applicable law or to protect user safety.\n\n'
                  '4. Data Security & Storage\n'
                  'We implement industry-standard administrative, technical, and physical security measures to protect your personal data against unauthorized access, loss, alteration, or disclosure.\n\n'
                  '5. Account Deletion & Data Retention\n'
                  'In compliance with Apple App Store policies and privacy laws:\n'
                  '• You can delete your account at any time directly inside the app by going to Profile > Account & Security > Delete My Account.\n'
                  '• Upon account deletion, all associated personal data, course progress, and profile information are permanently removed from our active databases.\n'
                  '• If you need assistance with data deletion, you can contact our support team at info@happyenglish.app.\n\n'
                  '6. Children\'s Privacy\n'
                  'We do not knowingly collect personal data from children under the age of 13 without verifiable parental or institutional consent.\n\n'
                  '7. Changes to This Privacy Policy\n'
                  'We may update this Privacy Policy periodically. Continued use of the app after changes constitutes your agreement to the revised policy.\n\n'
                  '8. Contact Support\n'
                  'For questions or requests concerning your privacy and personal data, please contact us:\n'
                  'Email: info@happyenglish.app\n'
                  'Website: https://happyenglish.app',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Plus Jakarta Sans',
                    color: ColorResources.colorgrey700,
                    height: 1.6,
                  ),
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
