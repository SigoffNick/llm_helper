import '../requests/requests_exports.dart';

abstract class LLMRemoteDataSource {
  Future<String?> generateText(GenerateTextRequest request);
}
