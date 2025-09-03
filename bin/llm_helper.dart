import 'package:ollama_dart/ollama_dart.dart';
import 'data/data_sources/requests/requests_exports.dart';

import 'data/data_sources/remote_data_sources/llm_remote_data_source.dart';
import 'data/data_sources/remote_data_sources/llm_remote_data_source_impl.dart';

class LLMHelper {
  final LLMRemoteDataSource _llmRemoteDataSource = LLMRemoteDataSourceImpl(
    client: OllamaClient(),
  );

  Future<String?> generateText({
    required String prompt,
    required String model,
  }) async {
    return await _llmRemoteDataSource.generateText(
      GenerateTextRequest(
        prompt: prompt,
        model: model,
      ),
    );
  }
}
