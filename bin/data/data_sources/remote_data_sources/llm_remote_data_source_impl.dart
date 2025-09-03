import 'package:ollama_dart/ollama_dart.dart';

import 'remote_data_sources_exports.dart';
import '../requests/requests_exports.dart';

class LLMRemoteDataSourceImpl implements LLMRemoteDataSource {
  final OllamaClient client;

  LLMRemoteDataSourceImpl({required this.client});

  @override
  Future<String?> generateText(GenerateTextRequest request) async {
    final generated = await client.generateCompletion(
      request: GenerateCompletionRequest(
        model: 'mistral:latest',
        prompt: 'Why is the sky blue?',
      ),
    );
    return generated.response;
  }
}
