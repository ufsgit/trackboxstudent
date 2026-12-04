import 'package:anandhu_s_application4/core/app_export.dart';
import 'package:anandhu_s_application4/core/colors_res.dart';
import 'package:anandhu_s_application4/presentation/chat_screen/controller/moderation_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  bool _isLoading = true;
  List<BlockedUserItem> _blockedUsers = [];
  final Set<int> _unblockingIds = {};

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  Future<void> _loadBlockedUsers() async {
    setState(() => _isLoading = true);
    final items = await ModerationService.fetchBlockedUsers();
    if (mounted) {
      setState(() {
        _blockedUsers = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _unblockUser(BlockedUserItem item) async {
    setState(() => _unblockingIds.add(item.teacherId));
    final result = await ModerationService.unblockUser(
      teacherId: item.teacherId,
    );
    if (!mounted) return;
    setState(() {
      _unblockingIds.remove(item.teacherId);
      if (result.success) {
        _blockedUsers.removeWhere((u) => u.teacherId == item.teacherId);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.message,
          style: GoogleFonts.plusJakartaSans(fontSize: 13),
        ),
        backgroundColor:
            result.success ? ColorResources.colorBlue500 : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDate(String iso) {
    if (iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          'Blocked Users',
          style: TextStyle(
            fontSize: 18.v,
            fontWeight: FontWeight.w700,
            color: const Color(0xff283B52),
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: ColorResources.colorBlue100,
              borderRadius: BorderRadius.circular(100),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Get.back(),
              icon: Icon(
                CupertinoIcons.back,
                color: ColorResources.colorBlack.withOpacity(.8),
                size: 25,
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _blockedUsers.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.block_outlined,
                          size: 52,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No blocked users',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ColorResources.colorgrey700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Users you block in chat will appear here.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: ColorResources.colorgrey500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBlockedUsers,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _blockedUsers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final user = _blockedUsers[index];
                      final isBusy = _unblockingIds.contains(user.teacherId);
                      final formattedDate = _formatDate(user.blockedAt);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: ColorResources.colorBlue100,
                              child: Text(
                                user.teacherName.isNotEmpty
                                    ? user.teacherName[0].toUpperCase()
                                    : 'U',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  color: ColorResources.colorBlue500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.teacherName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ColorResources.colorgrey700,
                                    ),
                                  ),
                                  if (formattedDate.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Blocked on $formattedDate',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: ColorResources.colorgrey500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: isBusy ? null : () => _unblockUser(user),
                              child: isBusy
                                  ? const SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : Text(
                                      'Unblock',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: ColorResources.colorBlue500,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
