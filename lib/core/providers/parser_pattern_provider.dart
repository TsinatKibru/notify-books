import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/parser_pattern_model.dart';
import '../db/parser_pattern_repository.dart';

// Repository provider
final parserPatternRepositoryProvider = Provider<ParserPatternRepository>((ref) {
  return ParserPatternRepository();
});

// All patterns provider
final allPatternsProvider = FutureProvider<List<ParserPatternModel>>((ref) async {
  final repository = ref.watch(parserPatternRepositoryProvider);
  return repository.getAll();
});

// Active patterns provider
final activePatternsProvider = FutureProvider<List<ParserPatternModel>>((ref) async {
  final repository = ref.watch(parserPatternRepositoryProvider);
  return repository.getActivePatterns();
});
