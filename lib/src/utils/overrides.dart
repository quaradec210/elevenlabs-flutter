// NOOBLI FIX: Patched prompt serialization and TTS null fields. Monitor
// https://github.com/elevenlabs/elevenlabs-flutter for upstream fix. When fixed,
// switch back to pub.dev package.

import '../models/conversation_config.dart';
import '../../version.dart';

Map<String, dynamic> _prune(Map<String, dynamic> map) {
  final out = <String, dynamic>{};
  for (final entry in map.entries) {
    final value = entry.value;
    if (value == null) continue;
    if (value is String && value.trim().isEmpty) continue;
    if (value is Map) {
      final nested = _prune(Map<String, dynamic>.from(value));
      if (nested.isNotEmpty) out[entry.key] = nested;
      continue;
    }
    out[entry.key] = value;
  }
  return out;
}

Map<String, dynamic>? _agentJson(AgentOverrides? agent) {
  if (agent == null) return null;
  final promptText = agent.prompt?.trim();
  final map = <String, dynamic>{
    if (agent.firstMessage?.trim().isNotEmpty == true)
      'first_message': agent.firstMessage!.trim(),
    if (agent.language?.trim().isNotEmpty == true)
      'language': agent.language!.trim(),
    if (promptText != null && promptText.isNotEmpty)
      'prompt': {
        'prompt': promptText,
        if (agent.llm?.trim().isNotEmpty == true) 'llm': agent.llm!.trim(),
      },
    if (agent.temperature != null) 'temperature': agent.temperature,
    if (agent.maxTokens != null) 'max_tokens': agent.maxTokens,
  };
  return map.isEmpty ? null : map;
}

Map<String, dynamic>? _ttsJson(TtsOverrides? tts) {
  if (tts == null) return null;
  final voiceId = tts.voiceId?.trim();
  final modelId = tts.modelId?.trim();
  final map = <String, dynamic>{
    if (voiceId != null && voiceId.isNotEmpty) 'voice_id': voiceId,
    if (modelId != null && modelId.isNotEmpty) 'model_id': modelId,
    if (tts.stability != null) 'stability': tts.stability,
    if (tts.similarityBoost != null) 'similarity_boost': tts.similarityBoost,
    if (tts.style != null) 'style': tts.style,
    if (tts.useSpeakerBoost != null) 'use_speaker_boost': tts.useSpeakerBoost,
  };
  return map.isEmpty ? null : map;
}

Map<String, dynamic> constructOverrides(ConversationConfig config) {
  final overrides = config.overrides;

  final conversationConfigOverride = _prune({
    if (_agentJson(overrides?.agent) case final agent?) 'agent': agent,
    if (_ttsJson(overrides?.tts) case final tts?) 'tts': tts,
    if (overrides?.conversation != null)
      'conversation': overrides!.conversation!.toJson(),
  });

  final overridesEvent = _prune({
    'conversation_config_override': conversationConfigOverride,
    'dynamic_variables': config.dynamicVariables ?? {},
    'source_info': {
      'source': 'flutter_sdk',
      'version': overrides?.client?.version ?? packageVersion,
    },
    'type': 'conversation_initiation_client_data',
    if (config.userId != null && config.userId!.trim().isNotEmpty)
      'user_id': config.userId!.trim(),
    if (config.customLlmExtraBody != null)
      'custom_llm_extra_body': config.customLlmExtraBody,
  });

  return overridesEvent;
}
