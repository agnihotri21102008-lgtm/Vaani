/// Curated catalog of Piper VITS voices distributed via `k2-fsa/sherpa-onnx`
/// (`tts-models` release). Every entry carries its verified byte size,
/// SHA-256 checksum, espeak-ng voice tag, and open-source model card licence.
class VoiceCatalogEntry {
  const VoiceCatalogEntry({
    required this.id,
    required this.name,
    required this.languageCode,
    required this.languageLabel,
    required this.espeakVoice,
    required this.qualityTier,
    required this.archiveUrl,
    required this.archiveSizeBytes,
    required this.sha256,
    required this.license,
    required this.modelCardUrl,
    required this.accentColorHex,
    required this.samplePhrase,
    this.numSpeakers = 1,
    this.isRecommendedDefault = false,
  });

  final String id;
  final String name;
  final String languageCode;
  final String languageLabel;
  final String espeakVoice;
  final String qualityTier;
  final String archiveUrl;
  final int archiveSizeBytes;
  final String sha256;
  final String license;
  final String modelCardUrl;
  final int accentColorHex;
  final String samplePhrase;
  final int numSpeakers;
  final bool isRecommendedDefault;

  String get filterGroup {
    if (languageCode.startsWith('en')) return 'English';
    if (languageCode.startsWith('hi')) return 'Hindi';
    return 'More';
  }
}

abstract final class VoiceCatalog {
  static const String defaultVoiceId = 'en_US-lessac-medium-fp16';

  static const List<VoiceCatalogEntry> entries = [
    VoiceCatalogEntry(
      id: 'en_US-lessac-medium-fp16',
      name: 'Lessac',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-lessac-medium-fp16.tar.bz2',
      archiveSizeBytes: 35955459,
      sha256:
          'b49fb8387258902fa1bc9dfa226bcc11dd5d06b0ffedb1d2130beae9f6c3f6a7',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/lessac/medium',
      accentColorHex: 0xFF7B61FF,
      samplePhrase:
          'Hello! I am Lessac, your offline voice companion in Vaani.',
      isRecommendedDefault: true,
    ),
    VoiceCatalogEntry(
      id: 'en_US-amy-medium-fp16',
      name: 'Amy',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-amy-medium-fp16.tar.bz2',
      archiveSizeBytes: 35923746,
      sha256:
          'a8bbdbacc181feeb8d12ca9ea2c931f1bec5bdca87aedde4b3f21ec86e05e84a',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/amy/medium',
      accentColorHex: 0xFFEC4899,
      samplePhrase:
          'Clear, warm narration running completely offline on your device.',
    ),
    VoiceCatalogEntry(
      id: 'en_US-ryan-medium-fp16',
      name: 'Ryan',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-ryan-medium-fp16.tar.bz2',
      archiveSizeBytes: 35928701,
      sha256:
          'c95202f5e77b5dae1d7a793d9c1751fc44ca18b8774d3028b012e52de959b1cb',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ryan/medium',
      accentColorHex: 0xFF0EA5E9,
      samplePhrase:
          'Hi there, this is Ryan. Ideal for articles, notes, and voiceovers.',
    ),
    VoiceCatalogEntry(
      id: 'en_US-hfc_female-medium-fp16',
      name: 'HFC Female',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-hfc_female-medium-fp16.tar.bz2',
      archiveSizeBytes: 35950347,
      sha256:
          'd214421c09092e1ae3ea5f8b5bd0af2233e4a0f245edcc5da8e4406078cc3789',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/hfc_female/medium',
      accentColorHex: 0xFF14B8A6,
      samplePhrase:
          'Welcome to Vaani. Your text never leaves this device.',
    ),
    VoiceCatalogEntry(
      id: 'en_US-hfc_male-medium-fp16',
      name: 'HFC Male',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-hfc_male-medium-fp16.tar.bz2',
      archiveSizeBytes: 35924983,
      sha256:
          '758473186e78cf69b3beeed41fda362c630c2002d0ac0543355d60c3c324a5ad',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/hfc_male/medium',
      accentColorHex: 0xFF3B82F6,
      samplePhrase:
          'Fast, natural speech generated locally with zero cloud fees.',
    ),
    VoiceCatalogEntry(
      id: 'en_GB-alba-medium-fp16',
      name: 'Alba',
      languageCode: 'en-GB',
      languageLabel: 'English (UK)',
      espeakVoice: 'en-gb-scotland',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_GB-alba-medium-fp16.tar.bz2',
      archiveSizeBytes: 35917308,
      sha256:
          '9e15cd62613c5c9da8305034c6e430282f20c1f93be009857edee368d4b978c0',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_GB/alba/medium',
      accentColorHex: 0xFF8B5CF6,
      samplePhrase:
          'Hello from Alba, bringing crisp Scottish English narration.',
    ),
    VoiceCatalogEntry(
      id: 'en_GB-vctk-medium-fp16',
      name: 'VCTK Multi-Speaker',
      languageCode: 'en-GB',
      languageLabel: 'English (UK)',
      espeakVoice: 'en-gb',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_GB-vctk-medium-fp16.tar.bz2',
      archiveSizeBytes: 42270701,
      sha256:
          'babb15d4c9703baea11b8681195edb28f4717c3dbc180b317bcbd0e99424eac7',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_GB/vctk/medium',
      accentColorHex: 0xFF6366F1,
      samplePhrase:
          'Choose from over one hundred British and regional speakers.',
      numSpeakers: 109,
    ),
    VoiceCatalogEntry(
      id: 'en_US-libritts_r-medium-fp16',
      name: 'LibriTTS-R Multi-Speaker',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-libritts_r-medium-fp16.tar.bz2',
      archiveSizeBytes: 43071574,
      sha256:
          '74d5ccdd16c727a1312d2cdb5c645a7b782d72dcfa3049aeba2709e88d40db0c',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/libritts_r/medium',
      accentColorHex: 0xFF2563EB,
      samplePhrase:
          'Hundreds of distinct English voices packaged inside one model.',
      numSpeakers: 904,
    ),
    VoiceCatalogEntry(
      id: 'hi_IN-rohan-medium-fp16',
      name: 'Rohan',
      languageCode: 'hi-IN',
      languageLabel: 'Hindi (India)',
      espeakVoice: 'hi',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-hi_IN-rohan-medium-fp16.tar.bz2',
      archiveSizeBytes: 35926710,
      sha256:
          'b313549eca6c20b52c4a58d2773b3e79f27d347d2f020338b903ff1bb8e45b44',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/hi/hi_IN/rohan/medium',
      accentColorHex: 0xFFF97316,
      samplePhrase: 'नमस्ते, मैं रोहन हूँ। वाणी के साथ आपका स्वागत है।',
    ),
    VoiceCatalogEntry(
      id: 'hi_IN-priyamvada-medium-fp16',
      name: 'Priyamvada',
      languageCode: 'hi-IN',
      languageLabel: 'Hindi (India)',
      espeakVoice: 'hi',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-hi_IN-priyamvada-medium-fp16.tar.bz2',
      archiveSizeBytes: 35957591,
      sha256:
          '82719438b007afd85065c41f5de8b50f04912ea215b32c2dacc62108f4af953b',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/hi/hi_IN/priyamvada/medium',
      accentColorHex: 0xFFE11D48,
      samplePhrase: 'नमस्ते, मैं प्रियंवदा हूँ। अब बिना इंटरनेट के हिंदी सुनें।',
    ),
    VoiceCatalogEntry(
      id: 'hi_IN-pratham-medium-fp16',
      name: 'Pratham',
      languageCode: 'hi-IN',
      languageLabel: 'Hindi (India)',
      espeakVoice: 'hi',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-hi_IN-pratham-medium-fp16.tar.bz2',
      archiveSizeBytes: 35955273,
      sha256:
          '76b8f4404825e1c6a588bc3cee4b2e8eef1cfe1f785950f4a1b0cdf8d1050c97',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/hi/hi_IN/pratham/medium',
      accentColorHex: 0xFFD97706,
      samplePhrase: 'नमस्कार, यह प्रथम की आवाज़ है, पूरी तरह ऑफ़लाइन।',
    ),
    VoiceCatalogEntry(
      id: 'ml_IN-meera-medium-fp16',
      name: 'Meera',
      languageCode: 'ml-IN',
      languageLabel: 'Malayalam (India)',
      espeakVoice: 'ml',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-ml_IN-meera-medium-fp16.tar.bz2',
      archiveSizeBytes: 35894598,
      sha256:
          'f4736a2a19752ddeb8e89568c8175ce2d2bfe324fe084d967cc14f60bbdc73f0',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/ml/ml_IN/meera/medium',
      accentColorHex: 0xFF10B981,
      samplePhrase: 'നമസ്കാരം, ഞാൻ മീരയാണ്. വാണിയിലേക്ക് സ്വാഗതം.',
    ),
    VoiceCatalogEntry(
      id: 'ml_IN-arjun-medium-fp16',
      name: 'Arjun',
      languageCode: 'ml-IN',
      languageLabel: 'Malayalam (India)',
      espeakVoice: 'ml',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-ml_IN-arjun-medium-fp16.tar.bz2',
      archiveSizeBytes: 35929831,
      sha256:
          '1f9019afa6a9dc8821bb7a396606cef308f279c4f6f56cab51de9a5871e84634',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/ml/ml_IN/arjun/medium',
      accentColorHex: 0xFF059669,
      samplePhrase: 'നമസ്കാരം, ഇത് അർജുന്റെ ശബ്ദമാണ്.',
    ),
    VoiceCatalogEntry(
      id: 'ne_NP-chitwan-medium-fp16',
      name: 'Chitwan',
      languageCode: 'ne-NP',
      languageLabel: 'Nepali (Nepal)',
      espeakVoice: 'ne',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-ne_NP-chitwan-medium-fp16.tar.bz2',
      archiveSizeBytes: 35898569,
      sha256:
          '6f3ea8504521d8545e1eb67ceb432cb55b241b347adeaa3faea83a6012dea16b',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/ne/ne_NP/chitwan/medium',
      accentColorHex: 0xFFDC2626,
      samplePhrase: 'नमस्ते, वाणीमा स्वागत छ।',
    ),
    VoiceCatalogEntry(
      id: 'en_US-lessac-high-fp16',
      name: 'Lessac High',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'High',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-lessac-high-fp16.tar.bz2',
      archiveSizeBytes: 58440833,
      sha256:
          'c8b25ff6f0454a905a2f843fa2a688fd194ca00d6eec30d5015a289869d50ae8',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/lessac/high',
      accentColorHex: 0xFF6D28D9,
      samplePhrase:
          'High fidelity studio voice synthesis running locally on your phone.',
    ),
  ];
}
