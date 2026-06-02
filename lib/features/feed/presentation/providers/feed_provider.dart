import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/local_test_datasource.dart';
import '../../data/datasources/remote_firestore_datasource.dart';
import '../../data/repositories/feed_repository_impl.dart';
import '../../domain/entities/test_set_entity.dart';
import '../../domain/repositories/feed_repository.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

final localDataSourceProvider = Provider<LocalTestDataSource>((ref) {
  return LocalTestDataSourceImpl();
});

final remoteFirestoreDataSourceProvider = Provider<RemoteFirestoreDataSource>((ref) {
  return RemoteFirestoreDataSourceImpl(FirebaseFirestore.instance);
});

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepositoryImpl(
    localDataSource: ref.read(localDataSourceProvider),
    remoteDataSource: ref.read(remoteFirestoreDataSourceProvider),
  );
});

final feedCategoryFilterProvider = StateProvider<String>((ref) => 'Barchasi');
final feedTypeFilterProvider = StateProvider<String>((ref) => 'Barchasi');

final localSubjectsProvider = FutureProvider<Set<String>>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final list = prefs.getStringList('local_selected_subjects');
  if (list != null && list.isNotEmpty) return list.toSet();
  return {"Matematika", "Ona tili", "Tarix"};
});

final availableCategoriesProvider = FutureProvider<List<String>>((ref) async {
  final Set<String> categories = {
    "Matematika", "Fizika", "Kimyo", "Biologiya", "Ona tili", "Tarix", "Ingliz tili", "Geografiya", "Informatika"
  };

  final manifest = await ref.read(localDataSourceProvider).getIndexManifest();
  if (manifest.containsKey('asosiy')) {
    final localCategories = (manifest['asosiy'] as Map<String, dynamic>).keys.map((key) => key.replaceAll('_', ' ').split(' ').map((e) => e.substring(0, 1).toUpperCase() + e.substring(1)).join(' '));
    categories.addAll(localCategories);
  }

  final remoteCategories = await ref.read(remoteFirestoreDataSourceProvider).getAllPublicCategoryIds();
  categories.addAll(remoteCategories);

  final sortedList = categories.toList()..sort();
  return sortedList;
});

final rawFeedProvider = FutureProvider<List<TestSetEntity>>((ref) async {
  final user = ref.watch(authStateChangesProvider).value;
  Set<String>? subjects;

  if (user != null) {
    final userProfile = ref.watch(currentUserProvider).value;
    subjects = userProfile?.selectedSubjects;
  }

  if (subjects == null || subjects.isEmpty) {
    subjects = await ref.watch(localSubjectsProvider.future);
  }

  return ref.read(feedRepositoryProvider).getFeedSets(selectedSubjects: subjects);
});

final feedProvider = Provider<AsyncValue<List<TestSetEntity>>>((ref) {
  final rawFeed = ref.watch(rawFeedProvider);
  final categoryFilter = ref.watch(feedCategoryFilterProvider);
  final typeFilter = ref.watch(feedTypeFilterProvider);

  return rawFeed.whenData((sets) {
    List<TestSetEntity> filteredSets = List.from(sets);

    if (typeFilter == 'Asosiy') {
      filteredSets = filteredSets.where((set) => set.testType == 'Asosiy').toList();
    } else if (typeFilter == 'Majburiy') {
      filteredSets = filteredSets.where((set) => set.testType == 'Majburiy').toList();
    }

    if (categoryFilter != 'Barchasi') {
      filteredSets = filteredSets.where((set) {
        return set.categoryId.toLowerCase().replaceAll(' ', '_') == categoryFilter.toLowerCase().replaceAll(' ', '_');
      }).toList();
    }

    // Yangi yaratilgan UGC testlarni boshiga chiqarish
    filteredSets.sort((a, b) {
      bool aIsUgc = a.author != 'Dreamstudy';
      bool bIsUgc = b.author != 'Dreamstudy';
      if (aIsUgc && !bIsUgc) return -1;
      if (!aIsUgc && bIsUgc) return 1;
      return 0;
    });

    return filteredSets;
  });
});