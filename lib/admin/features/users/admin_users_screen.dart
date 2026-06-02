import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/admin_users_provider.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 20,
              runSpacing: 20,
              children:[
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:[
                    Text(
                      "FOYDALANUVCHILAR VA MEHMONLAR",
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2),
                    ),
                    SizedBox(height: 8),
                    Text("Tizimdagi barcha ishtirokchilarni boshqarish", style: TextStyle(color: Color(0xFF00F0FF), fontSize: 16)),
                  ],
                ),
                SizedBox(
                  width: 300,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.toLowerCase();
                      });
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "ID YOKI EMAIL QIDIRISH...",
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF00F0FF)),
                      filled: true,
                      fillColor: const Color(0xFF111827).withOpacity(0.6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 1),
                      ),
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: const Color(0xFF00F0FF).withOpacity(0.3))),
              ),
              child: const TabBar(
                indicatorColor: Color(0xFF00F0FF),
                labelColor: Color(0xFF00F0FF),
                unselectedLabelColor: Color(0xFF94A3B8),
                tabs:[
                  Tab(text: "RO'YXATDAN O'TGANLAR", icon: Icon(Icons.how_to_reg_rounded)),
                  Tab(text: "MEHMON FOYDALANUVCHILAR", icon: Icon(Icons.person_outline_rounded)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: TabBarView(
                children:[
                  _UsersListView(searchQuery: _searchQuery),
                  _GuestsListView(searchQuery: _searchQuery),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsersListView extends ConsumerStatefulWidget {
  final String searchQuery;
  const _UsersListView({required this.searchQuery});

  @override
  ConsumerState<_UsersListView> createState() => _UsersListViewState();
}

class _UsersListViewState extends ConsumerState<_UsersListView> {
  int _currentPage = 0;
  final int _itemsPerPage = 30;

  void _showEnlargedImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 500),
          decoration: BoxDecoration(
            color: const Color(0xFF070B19),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF00F0FF), width: 2),
            boxShadow: const[
              BoxShadow(
                color: Color(0x6600F0FF),
                blurRadius: 40,
                spreadRadius: 5,
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              alignment: Alignment.center,
              children:[
                InteractiveViewer(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, color: Color(0xFFFF003C), size: 64),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.cancel_rounded, color: Color(0xFFFF003C), size: 36),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(String uid, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFFF003C)),
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("FOYDALANUVCHINI O'CHIRISH", style: TextStyle(color: Color(0xFFFF003C))),
        content: Text("Rostdan ham ushbu foydalanuvchini butunlay o'chirmoqchimisiz?\nIsmi: $name\nUID: $uid", style: const TextStyle(color: Colors.white)),
        actions:[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("BEKOR QILISH", style: TextStyle(color: Color(0xFF00F0FF))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF003C).withOpacity(0.2)),
            onPressed: () {
              ref.read(adminUsersProvider.notifier).deleteUser(uid);
              Navigator.pop(ctx);
            },
            child: const Text("O'CHIRISH", style: TextStyle(color: Color(0xFFFF003C))),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(int totalPages) {
    if (totalPages <= 1) return const SizedBox.shrink();

    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 20),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: totalPages,
        itemBuilder: (context, index) {
          final isSelected = _currentPage == index;
          return InkWell(
            onTap: () => setState(() => _currentPage = index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF00F0FF).withOpacity(0.2) : Colors.transparent,
                border: Border.all(color: isSelected ? const Color(0xFF00F0FF) : const Color(0xFF00F0FF).withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "${index + 1}",
                style: TextStyle(
                  color: isSelected ? const Color(0xFF00F0FF) : Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersState = ref.watch(adminUsersProvider);

    return usersState.when(
      data: (users) {
        final filteredUsers = users.where((u) {
          final email = (u['email'] ?? '').toString().toLowerCase();
          final uid = (u['uid'] ?? '').toString().toLowerCase();
          return email.contains(widget.searchQuery) || uid.contains(widget.searchQuery);
        }).toList();

        if (filteredUsers.isEmpty) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF111827).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
                ),
                child: const Center(child: Text("FOYDALANUVCHI TOPILMADI", style: TextStyle(color: Color(0xFF00F0FF)))),
              ),
            ),
          );
        }

        final totalPages = (filteredUsers.length / _itemsPerPage).ceil();
        if (_currentPage >= totalPages) _currentPage = 0;
        final startIndex = _currentPage * _itemsPerPage;
        final endIndex = (startIndex + _itemsPerPage > filteredUsers.length) ? filteredUsers.length : (startIndex + _itemsPerPage);
        final paginatedUsers = filteredUsers.sublist(startIndex, endIndex);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Text("Jami topildi: ${filteredUsers.length} ta", style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 16)),
            const SizedBox(height: 16),
            _buildPagination(totalPages),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827).withOpacity(0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
                    ),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: paginatedUsers.length,
                      separatorBuilder: (context, index) => Divider(color: const Color(0xFF00F0FF).withOpacity(0.1)),
                      itemBuilder: (context, index) {
                        final user = paginatedUsers[index];
                        final uid = user['uid'] as String;
                        final name = user['displayName'] ?? user['email'].toString().split('@').first;
                        final email = user['email'] ?? "NOMA'LUM";
                        final photoUrl = user['photoUrl'] as String?;
                        final isBlocked = user['isBlocked'] == true;

                        bool isPremium = false;
                        if (user['premiumExpiresAt'] != null) {
                          final expiry = (user['premiumExpiresAt'] as Timestamp).toDate();
                          if (expiry.isAfter(DateTime.now())) isPremium = true;
                        }

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children:[
                              SizedBox(
                                width: 40,
                                child: Text(
                                  "${startIndex + index + 1}.",
                                  style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (photoUrl != null && photoUrl.isNotEmpty) {
                                    _showEnlargedImage(photoUrl);
                                  }
                                },
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: isBlocked ? const Color(0xFFFF003C) : const Color(0xFF00F0FF)),
                                    color: const Color(0xFF070B19).withOpacity(0.8),
                                    image: photoUrl != null && photoUrl.isNotEmpty
                                        ? DecorationImage(image: NetworkImage(photoUrl), fit: BoxFit.cover)
                                        : null,
                                  ),
                                  child: photoUrl == null || photoUrl.isEmpty
                                      ? Center(
                                    child: Text(
                                      name.toString().substring(0, 1).toUpperCase(),
                                      style: TextStyle(color: isBlocked ? const Color(0xFFFF003C) : const Color(0xFF00F0FF), fontWeight: FontWeight.bold),
                                    ),
                                  )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:[
                                    Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    Text(uid, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontFamily: 'monospace')),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(email, style: const TextStyle(color: Color(0xFF94A3B8)), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isPremium ? const Color(0xFFFCEE0A).withOpacity(0.1) : Colors.transparent,
                                    border: Border.all(color: isPremium ? const Color(0xFFFCEE0A) : const Color(0xFF94A3B8)),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isPremium ? "PRO" : "ODDIY",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: isPremium ? const Color(0xFFFCEE0A) : const Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  isBlocked ? "BLOKLANGAN" : "FAOL",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: isBlocked ? const Color(0xFFFF003C) : const Color(0xFF39FF14), fontWeight: FontWeight.bold, letterSpacing: 1),
                                ),
                              ),
                              Row(
                                children:[
                                  Tooltip(
                                    message: isPremium ? "Premium huquqni olib tashlash" : "30 kunlik Premium berish",
                                    child: IconButton(
                                      icon: Icon(isPremium ? Icons.star : Icons.star_border, color: const Color(0xFFFCEE0A)),
                                      onPressed: () => ref.read(adminUsersProvider.notifier).togglePremium(uid, isPremium),
                                    ),
                                  ),
                                  Tooltip(
                                    message: isBlocked ? "Blokdan chiqarish" : "Foydalanuvchini bloklash",
                                    child: IconButton(
                                      icon: Icon(isBlocked ? Icons.lock : Icons.lock_open, color: isBlocked ? const Color(0xFFFF003C) : const Color(0xFF00F0FF)),
                                      onPressed: () => ref.read(adminUsersProvider.notifier).toggleBlock(uid, isBlocked),
                                    ),
                                  ),
                                  Tooltip(
                                    message: "Butunlay o'chirish",
                                    child: IconButton(
                                      icon: const Icon(Icons.delete_forever, color: Color(0xFFFF003C)),
                                      onPressed: () => _showDeleteDialog(uid, name),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
      error: (e, s) => Center(child: Text(e.toString(), style: const TextStyle(color: Color(0xFFFF003C)))),
    );
  }
}

class _GuestsListView extends ConsumerStatefulWidget {
  final String searchQuery;
  const _GuestsListView({required this.searchQuery});

  @override
  ConsumerState<_GuestsListView> createState() => _GuestsListViewState();
}

class _GuestsListViewState extends ConsumerState<_GuestsListView> {
  int _currentPage = 0;
  final int _itemsPerPage = 30;

  void _showDeleteDialog(String guestId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFFF003C)),
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("MEHMONNI O'CHIRISH", style: TextStyle(color: Color(0xFFFF003C))),
        content: Text("Rostdan ham ushbu mehmonni butunlay o'chirmoqchimisiz?\nID: $guestId", style: const TextStyle(color: Colors.white)),
        actions:[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("BEKOR QILISH", style: TextStyle(color: Color(0xFF00F0FF))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF003C).withOpacity(0.2)),
            onPressed: () {
              ref.read(adminGuestsProvider.notifier).deleteGuest(guestId);
              Navigator.pop(ctx);
            },
            child: const Text("O'CHIRISH", style: TextStyle(color: Color(0xFFFF003C))),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(int totalPages) {
    if (totalPages <= 1) return const SizedBox.shrink();

    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 20),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: totalPages,
        itemBuilder: (context, index) {
          final isSelected = _currentPage == index;
          return InkWell(
            onTap: () => setState(() => _currentPage = index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF00F0FF).withOpacity(0.2) : Colors.transparent,
                border: Border.all(color: isSelected ? const Color(0xFF00F0FF) : const Color(0xFF00F0FF).withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "${index + 1}",
                style: TextStyle(
                  color: isSelected ? const Color(0xFF00F0FF) : Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) return "Noma'lum";
    final date = timestamp.toDate();
    return "${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final guestsState = ref.watch(adminGuestsProvider);

    return guestsState.when(
      data: (guests) {
        final filteredGuests = guests.where((g) {
          final id = (g['guestId'] ?? '').toString().toLowerCase();
          return id.contains(widget.searchQuery);
        }).toList();

        if (filteredGuests.isEmpty) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF111827).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
                ),
                child: const Center(child: Text("MEHMON TOPILMADI", style: TextStyle(color: Color(0xFF00F0FF)))),
              ),
            ),
          );
        }

        final totalPages = (filteredGuests.length / _itemsPerPage).ceil();
        if (_currentPage >= totalPages) _currentPage = 0;
        final startIndex = _currentPage * _itemsPerPage;
        final endIndex = (startIndex + _itemsPerPage > filteredGuests.length) ? filteredGuests.length : (startIndex + _itemsPerPage);
        final paginatedGuests = filteredGuests.sublist(startIndex, endIndex);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Text("Jami topildi: ${filteredGuests.length} ta", style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 16)),
            const SizedBox(height: 16),
            _buildPagination(totalPages),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827).withOpacity(0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
                    ),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: paginatedGuests.length,
                      separatorBuilder: (context, index) => Divider(color: const Color(0xFF00F0FF).withOpacity(0.1)),
                      itemBuilder: (context, index) {
                        final guest = paginatedGuests[index];
                        final guestId = guest['guestId'] as String;
                        final platform = guest['platform'] ?? "Noma'lum";
                        final createdAt = _formatDate(guest['createdAt']);
                        final lastActive = _formatDate(guest['lastActive']);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children:[
                              SizedBox(
                                width: 40,
                                child: Text(
                                  "${startIndex + index + 1}.",
                                  style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFFCEE0A)),
                                  color: const Color(0xFF070B19).withOpacity(0.8),
                                ),
                                child: const Center(
                                  child: Icon(Icons.person_outline_rounded, color: Color(0xFFFCEE0A)),
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:[
                                    const Text("MEHMON FOYDALANUVCHI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    Text(guestId, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontFamily: 'monospace')),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:[
                                    const Text("Birinchi kirish:", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                                    Text(createdAt, style: const TextStyle(color: Colors.white, fontSize: 12)),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:[
                                    const Text("So'nggi faollik:", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                                    Text(lastActive, style: const TextStyle(color: Color(0xFF39FF14), fontSize: 12)),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00F0FF).withOpacity(0.1),
                                    border: Border.all(color: const Color(0xFF00F0FF)),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    platform.toString().toUpperCase(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              Row(
                                children:[
                                  Tooltip(
                                    message: "Butunlay o'chirish",
                                    child: IconButton(
                                      icon: const Icon(Icons.delete_forever, color: Color(0xFFFF003C)),
                                      onPressed: () => _showDeleteDialog(guestId),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
      error: (e, s) => Center(child: Text(e.toString(), style: const TextStyle(color: Color(0xFFFF003C)))),
    );
  }
}