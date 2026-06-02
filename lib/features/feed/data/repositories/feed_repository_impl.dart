import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/test_entity.dart';
import '../../domain/entities/test_set_entity.dart';
import '../../domain/repositories/feed_repository.dart';
import '../datasources/local_test_datasource.dart';
import '../datasources/remote_firestore_datasource.dart';
import '../models/test_set_model.dart';

class FeedRepositoryImpl implements FeedRepository {
  final LocalTestDataSource localDataSource;
  final RemoteFirestoreDataSource remoteDataSource;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FeedRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<TestSetEntity>> getFeedSets({Set<String>? selectedSubjects}) async {
    List<TestSetEntity> feedSets =[];

    try {
      final manifest = await localDataSource.getIndexManifest();

      if (manifest.containsKey('majburiy')) {
        final majburiyCategories = manifest['majburiy'] as Map<String, dynamic>;
        for (var category in majburiyCategories.keys) {
          final files = List<String>.from(majburiyCategories[category]['files']);
          for (var file in files) {
            final testSetModel = await localDataSource.getTestSetByCategory(category, file, isMajburiy: true);
            if (testSetModel != null) {
              feedSets.add(_shuffleTestSet(testSetModel));
            }
          }
        }
      }

      if (manifest.containsKey('asosiy')) {
        final asosiyCategories = manifest['asosiy'] as Map<String, dynamic>;
        List<String> validKeys = asosiyCategories.keys.toList();

        if (selectedSubjects != null && selectedSubjects.isNotEmpty) {
          final normalizedSubjects = selectedSubjects
              .map((s) => s.toLowerCase().replaceAll(' ', '_').replaceAll('\'', ''))
              .toSet();

          validKeys = asosiyCategories.keys.where((key) => normalizedSubjects.contains(key)).toList();
          if (validKeys.isEmpty) validKeys = asosiyCategories.keys.toList();
        }

        for (var category in validKeys) {
          final files = List<String>.from(asosiyCategories[category]['files']);
          for (var file in files) {
            final testSetModel = await localDataSource.getTestSetByCategory(category, file, isMajburiy: false);
            if (testSetModel != null) {
              feedSets.add(_shuffleTestSet(testSetModel));
            }
          }
        }
      }
    } catch (e) {
      print("FeedRepository Local Error: $e");
    }

    try {
      final ugcSnapshot = await _firestore
          .collection('tests')
          .where('is_public', isEqualTo: true)
          .orderBy('created_at', descending: true)
          .limit(15)
          .get();

      for (var doc in ugcSnapshot.docs) {
        final data = doc.data();
        data['id'] = doc.id;

        try {
          final testSetModel = TestSetModel.fromJson(data);
          feedSets.add(_shuffleTestSet(testSetModel));
        } catch(e) {
          print("UGC testni o'qishda xatolik: $e");
        }
      }
    } catch (e) {
      print("FeedRepository Remote Error: $e");
    }

    feedSets.shuffle();
    return feedSets;
  }

  TestSetEntity _shuffleTestSet(TestSetEntity originalSet) {
    List<TestEntity> shuffledQuestions = List.from(originalSet.questions);
    shuffledQuestions.shuffle();

    final processedQuestions = shuffledQuestions.map((question) {
      return _shuffleOptionsForQuestion(question);
    }).toList();

    return TestSetEntity(
      id: originalSet.id,
      categoryId: originalSet.categoryId,
      topicId: originalSet.topicId,
      testType: originalSet.testType,
      title: originalSet.title,
      description: originalSet.description,
      author: originalSet.author,
      questions: processedQuestions,
    );
  }

  TestEntity _shuffleOptionsForQuestion(TestEntity question) {
    if (question.options.isEmpty || question.correctIndex >= question.options.length) return question;

    final String correctAnswerText = question.options[question.correctIndex];
    List<String> shuffledOptions = List.from(question.options);
    shuffledOptions.shuffle();
    final int newCorrectIndex = shuffledOptions.indexOf(correctAnswerText);

    return TestEntity(
      id: question.id,
      categoryId: question.categoryId,
      question: question.question,
      options: shuffledOptions,
      correctIndex: newCorrectIndex,
      explanation: question.explanation,
      timeLimitSec: question.timeLimitSec,
      isUgc: question.isUgc,
    );
  }
}