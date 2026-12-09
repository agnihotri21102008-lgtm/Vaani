/// Curated catalog of Piper VITS (int8) voices distributed via
/// `k2-fsa/sherpa-onnx` (`tts-models` release). Every entry carries its verified
/// byte size, SHA-256 checksum, espeak-ng voice tag, and open-source model
/// card licence.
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
  static const String defaultVoiceId = 'en_US-lessac-medium-int8';

  static const List<VoiceCatalogEntry> entries = [
    VoiceCatalogEntry(
      id: 'en_US-lessac-medium-int8',
      name: 'Lessac',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-lessac-medium-int8.tar.bz2',
      archiveSizeBytes: 20969179,
      sha256:
          'f1c6d0295cf16087b05f80fdca5b44daca5cd78e2c425d419a42ba34929805f9',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/lessac/medium',
      accentColorHex: 0xFF7B61FF,
      samplePhrase:
          'Hello! I am Lessac, your offline voice companion in Vaani.',
      isRecommendedDefault: true,
    ),
    VoiceCatalogEntry(
      id: 'en_US-amy-medium-int8',
      name: 'Amy',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-amy-medium-int8.tar.bz2',
      archiveSizeBytes: 21028122,
      sha256:
          'bd23c0aa629eb3719448582f45ede49e8fa6a679061fed5eab16a6a6fd8e7e82',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/amy/medium',
      accentColorHex: 0xFFEC4899,
      samplePhrase:
          'Clear, warm narration running completely offline on your device.',
    ),
    VoiceCatalogEntry(
      id: 'en_US-ryan-medium-int8',
      name: 'Ryan',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-ryan-medium-int8.tar.bz2',
      archiveSizeBytes: 21083446,
      sha256:
          '376eb489d42e98cb49f0e13a633e8d88580bd247ed8aacc298a733210404f771',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ryan/medium',
      accentColorHex: 0xFF0EA5E9,
      samplePhrase:
          'Hi there, this is Ryan. Ideal for articles, notes, and voiceovers.',
    ),
    VoiceCatalogEntry(
      id: 'en_US-hfc_female-medium-int8',
      name: 'HFC Female',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-hfc_female-medium-int8.tar.bz2',
      archiveSizeBytes: 21021379,
      sha256:
          '7c467d19054ddf84056a4887a8be75f5f3b2a5d426637b526953a5e488fec5ce',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/hfc_female/medium',
      accentColorHex: 0xFF14B8A6,
      samplePhrase:
          'Welcome to Vaani. Your text never leaves this device.',
    ),
    VoiceCatalogEntry(
      id: 'en_US-hfc_male-medium-int8',
      name: 'HFC Male',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-hfc_male-medium-int8.tar.bz2',
      archiveSizeBytes: 20984819,
      sha256:
          'a12daed3ba978ffb403dec4afa245d6f114668b370157a022fcc47fa6ca073d8',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/hfc_male/medium',
      accentColorHex: 0xFF3B82F6,
      samplePhrase:
          'Fast, natural speech generated locally with zero cloud fees.',
    ),
    VoiceCatalogEntry(
      id: 'en_GB-alba-medium-int8',
      name: 'Alba',
      languageCode: 'en-GB',
      languageLabel: 'English (UK)',
      espeakVoice: 'en-gb-scotland',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_GB-alba-medium-int8.tar.bz2',
      archiveSizeBytes: 21104326,
      sha256:
          'f7581d123ae977f64f3032bb247d4deeac8440e881d918d36fdd36d8f1030fb7',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_GB/alba/medium',
      accentColorHex: 0xFF8B5CF6,
      samplePhrase:
          'Hello from Alba, bringing crisp Scottish English narration.',
    ),
    VoiceCatalogEntry(
      id: 'en_GB-vctk-medium-int8',
      name: 'VCTK Multi-Speaker',
      languageCode: 'en-GB',
      languageLabel: 'English (UK)',
      espeakVoice: 'en-gb',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_GB-vctk-medium-int8.tar.bz2',
      archiveSizeBytes: 23366127,
      sha256:
          'a506a3798c69bd9116f07d6ee6d4a502dd9e35742349fd56bafa192acba93f95',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_GB/vctk/medium',
      accentColorHex: 0xFF6366F1,
      samplePhrase:
          'Choose from over one hundred British and regional speakers.',
      numSpeakers: 109,
    ),
    VoiceCatalogEntry(
      id: 'en_US-libritts_r-medium-int8',
      name: 'LibriTTS-R Multi-Speaker',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-libritts_r-medium-int8.tar.bz2',
      archiveSizeBytes: 23398348,
      sha256:
          '7e4552e239988f4896872822b56e99e0e9e00958164e3f6bdf5ee14391fbe829',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/libritts_r/medium',
      accentColorHex: 0xFF2563EB,
      samplePhrase:
          'Hundreds of distinct English voices packaged inside one model.',
      numSpeakers: 904,
    ),
    VoiceCatalogEntry(
      id: 'hi_IN-rohan-medium-int8',
      name: 'Rohan',
      languageCode: 'hi-IN',
      languageLabel: 'Hindi (India)',
      espeakVoice: 'hi',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-hi_IN-rohan-medium-int8.tar.bz2',
      archiveSizeBytes: 21064499,
      sha256:
          'b306822fe16516d3c882e070a7205d781524bd9e8f2d121c3da3e504afe20e05',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/hi/hi_IN/rohan/medium',
      accentColorHex: 0xFFF97316,
      samplePhrase: 'नमस्ते, मैं रोहन हूँ। वाणी के साथ आपका स्वागत है।',
    ),
    VoiceCatalogEntry(
      id: 'hi_IN-priyamvada-medium-int8',
      name: 'Priyamvada',
      languageCode: 'hi-IN',
      languageLabel: 'Hindi (India)',
      espeakVoice: 'hi',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-hi_IN-priyamvada-medium-int8.tar.bz2',
      archiveSizeBytes: 21097319,
      sha256:
          '2997c7bbc211e524af83dfdffe7712942f10bd76c079a526af2e09d1f36a92f2',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/hi/hi_IN/priyamvada/medium',
      accentColorHex: 0xFFE11D48,
      samplePhrase: 'नमस्ते, मैं प्रियंवदा हूँ। अब बिना इंटरनेट के हिंदी सुनें।',
    ),
    VoiceCatalogEntry(
      id: 'hi_IN-pratham-medium-int8',
      name: 'Pratham',
      languageCode: 'hi-IN',
      languageLabel: 'Hindi (India)',
      espeakVoice: 'hi',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-hi_IN-pratham-medium-int8.tar.bz2',
      archiveSizeBytes: 20987965,
      sha256:
          '20f568c56207c13b9a0d9478aec8b7d1449122e618aeebc7211f6abc942b58b7',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/hi/hi_IN/pratham/medium',
      accentColorHex: 0xFFD97706,
      samplePhrase: 'नमस्कार, यह प्रथम की आवाज़ है, पूरी तरह ऑफ़लाइन।',
    ),
    VoiceCatalogEntry(
      id: 'ml_IN-meera-medium-int8',
      name: 'Meera',
      languageCode: 'ml-IN',
      languageLabel: 'Malayalam (India)',
      espeakVoice: 'ml',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-ml_IN-meera-medium-int8.tar.bz2',
      archiveSizeBytes: 21112290,
      sha256:
          'e4e87086c39c477a538cf42e8a3337f6d6ebce8ef2b2e6dfa61bc28b129d341c',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/ml/ml_IN/meera/medium',
      accentColorHex: 0xFF10B981,
      samplePhrase: 'നമസ്കാരം, ഞാൻ മീരയാണ്. വാണിയിലേക്ക് സ്വാഗതം.',
    ),
    VoiceCatalogEntry(
      id: 'ml_IN-arjun-medium-int8',
      name: 'Arjun',
      languageCode: 'ml-IN',
      languageLabel: 'Malayalam (India)',
      espeakVoice: 'ml',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-ml_IN-arjun-medium-int8.tar.bz2',
      archiveSizeBytes: 20838242,
      sha256:
          '4d0b2a58157604b589cddc54884ffd2618b097d15155b254c34bd21830659832',
      license: 'CC0-1.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/ml/ml_IN/arjun/medium',
      accentColorHex: 0xFF059669,
      samplePhrase: 'നമസ്കാരം, ഇത് അർജുന്റെ ശബ്ദമാണ്.',
    ),
    VoiceCatalogEntry(
      id: 'ne_NP-chitwan-medium-int8',
      name: 'Chitwan',
      languageCode: 'ne-NP',
      languageLabel: 'Nepali (Nepal)',
      espeakVoice: 'ne',
      qualityTier: 'Medium',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-ne_NP-chitwan-medium-int8.tar.bz2',
      archiveSizeBytes: 21165758,
      sha256:
          'deb1592efb99c02d38ba34443215ae94bf67ed77ecafd2e3320acffb27ae3204',
      license: 'CC-BY-4.0',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/ne/ne_NP/chitwan/medium',
      accentColorHex: 0xFFDC2626,
      samplePhrase: 'नमस्ते, वाणीमा स्वागत छ।',
    ),
    VoiceCatalogEntry(
      id: 'en_US-lessac-high-int8',
      name: 'Lessac High',
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      espeakVoice: 'en-us',
      qualityTier: 'High',
      archiveUrl:
          'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-en_US-lessac-high-int8.tar.bz2',
      archiveSizeBytes: 35022847,
      sha256:
          'f06e85ae07ca11adae6d3b8cedff4b600fa1181a354f1f86779866b86b2fdb33',
      license: 'MIT',
      modelCardUrl:
          'https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/lessac/high',
      accentColorHex: 0xFF6D28D9,
      samplePhrase:
          'High fidelity studio voice synthesis running locally on your phone.',
    ),
  ];
}
