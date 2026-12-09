// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VoicesTableTable extends VoicesTable
    with TableInfo<$VoicesTableTable, VoicesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoicesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageLabelMeta = const VerificationMeta(
    'languageLabel',
  );
  @override
  late final GeneratedColumn<String> languageLabel = GeneratedColumn<String>(
    'language_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _espeakVoiceMeta = const VerificationMeta(
    'espeakVoice',
  );
  @override
  late final GeneratedColumn<String> espeakVoice = GeneratedColumn<String>(
    'espeak_voice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityTierMeta = const VerificationMeta(
    'qualityTier',
  );
  @override
  late final GeneratedColumn<String> qualityTier = GeneratedColumn<String>(
    'quality_tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archiveUrlMeta = const VerificationMeta(
    'archiveUrl',
  );
  @override
  late final GeneratedColumn<String> archiveUrl = GeneratedColumn<String>(
    'archive_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archiveSizeBytesMeta = const VerificationMeta(
    'archiveSizeBytes',
  );
  @override
  late final GeneratedColumn<int> archiveSizeBytes = GeneratedColumn<int>(
    'archive_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelCardUrlMeta = const VerificationMeta(
    'modelCardUrl',
  );
  @override
  late final GeneratedColumn<String> modelCardUrl = GeneratedColumn<String>(
    'model_card_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numSpeakersMeta = const VerificationMeta(
    'numSpeakers',
  );
  @override
  late final GeneratedColumn<int> numSpeakers = GeneratedColumn<int>(
    'num_speakers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _speakerNamesJsonMeta = const VerificationMeta(
    'speakerNamesJson',
  );
  @override
  late final GeneratedColumn<String> speakerNamesJson = GeneratedColumn<String>(
    'speaker_names_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _accentColorHexMeta = const VerificationMeta(
    'accentColorHex',
  );
  @override
  late final GeneratedColumn<int> accentColorHex = GeneratedColumn<int>(
    'accent_color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _samplePhraseMeta = const VerificationMeta(
    'samplePhrase',
  );
  @override
  late final GeneratedColumn<String> samplePhrase = GeneratedColumn<String>(
    'sample_phrase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadStateMeta = const VerificationMeta(
    'downloadState',
  );
  @override
  late final GeneratedColumn<String> downloadState = GeneratedColumn<String>(
    'download_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notDownloaded'),
  );
  static const VerificationMeta _downloadedBytesMeta = const VerificationMeta(
    'downloadedBytes',
  );
  @override
  late final GeneratedColumn<int> downloadedBytes = GeneratedColumn<int>(
    'downloaded_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _diskUsageBytesMeta = const VerificationMeta(
    'diskUsageBytes',
  );
  @override
  late final GeneratedColumn<int> diskUsageBytes = GeneratedColumn<int>(
    'disk_usage_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _installDirMeta = const VerificationMeta(
    'installDir',
  );
  @override
  late final GeneratedColumn<String> installDir = GeneratedColumn<String>(
    'install_dir',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelPathMeta = const VerificationMeta(
    'modelPath',
  );
  @override
  late final GeneratedColumn<String> modelPath = GeneratedColumn<String>(
    'model_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokensPathMeta = const VerificationMeta(
    'tokensPath',
  );
  @override
  late final GeneratedColumn<String> tokensPath = GeneratedColumn<String>(
    'tokens_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _espeakDataPathMeta = const VerificationMeta(
    'espeakDataPath',
  );
  @override
  late final GeneratedColumn<String> espeakDataPath = GeneratedColumn<String>(
    'espeak_data_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    languageCode,
    languageLabel,
    espeakVoice,
    qualityTier,
    archiveUrl,
    archiveSizeBytes,
    sha256,
    license,
    modelCardUrl,
    numSpeakers,
    speakerNamesJson,
    accentColorHex,
    samplePhrase,
    downloadState,
    downloadedBytes,
    diskUsageBytes,
    installDir,
    modelPath,
    tokensPath,
    espeakDataPath,
    errorMessage,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voices_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoicesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('language_label')) {
      context.handle(
        _languageLabelMeta,
        languageLabel.isAcceptableOrUnknown(
          data['language_label']!,
          _languageLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageLabelMeta);
    }
    if (data.containsKey('espeak_voice')) {
      context.handle(
        _espeakVoiceMeta,
        espeakVoice.isAcceptableOrUnknown(
          data['espeak_voice']!,
          _espeakVoiceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_espeakVoiceMeta);
    }
    if (data.containsKey('quality_tier')) {
      context.handle(
        _qualityTierMeta,
        qualityTier.isAcceptableOrUnknown(
          data['quality_tier']!,
          _qualityTierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qualityTierMeta);
    }
    if (data.containsKey('archive_url')) {
      context.handle(
        _archiveUrlMeta,
        archiveUrl.isAcceptableOrUnknown(data['archive_url']!, _archiveUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_archiveUrlMeta);
    }
    if (data.containsKey('archive_size_bytes')) {
      context.handle(
        _archiveSizeBytesMeta,
        archiveSizeBytes.isAcceptableOrUnknown(
          data['archive_size_bytes']!,
          _archiveSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_archiveSizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('model_card_url')) {
      context.handle(
        _modelCardUrlMeta,
        modelCardUrl.isAcceptableOrUnknown(
          data['model_card_url']!,
          _modelCardUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modelCardUrlMeta);
    }
    if (data.containsKey('num_speakers')) {
      context.handle(
        _numSpeakersMeta,
        numSpeakers.isAcceptableOrUnknown(
          data['num_speakers']!,
          _numSpeakersMeta,
        ),
      );
    }
    if (data.containsKey('speaker_names_json')) {
      context.handle(
        _speakerNamesJsonMeta,
        speakerNamesJson.isAcceptableOrUnknown(
          data['speaker_names_json']!,
          _speakerNamesJsonMeta,
        ),
      );
    }
    if (data.containsKey('accent_color_hex')) {
      context.handle(
        _accentColorHexMeta,
        accentColorHex.isAcceptableOrUnknown(
          data['accent_color_hex']!,
          _accentColorHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accentColorHexMeta);
    }
    if (data.containsKey('sample_phrase')) {
      context.handle(
        _samplePhraseMeta,
        samplePhrase.isAcceptableOrUnknown(
          data['sample_phrase']!,
          _samplePhraseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_samplePhraseMeta);
    }
    if (data.containsKey('download_state')) {
      context.handle(
        _downloadStateMeta,
        downloadState.isAcceptableOrUnknown(
          data['download_state']!,
          _downloadStateMeta,
        ),
      );
    }
    if (data.containsKey('downloaded_bytes')) {
      context.handle(
        _downloadedBytesMeta,
        downloadedBytes.isAcceptableOrUnknown(
          data['downloaded_bytes']!,
          _downloadedBytesMeta,
        ),
      );
    }
    if (data.containsKey('disk_usage_bytes')) {
      context.handle(
        _diskUsageBytesMeta,
        diskUsageBytes.isAcceptableOrUnknown(
          data['disk_usage_bytes']!,
          _diskUsageBytesMeta,
        ),
      );
    }
    if (data.containsKey('install_dir')) {
      context.handle(
        _installDirMeta,
        installDir.isAcceptableOrUnknown(data['install_dir']!, _installDirMeta),
      );
    }
    if (data.containsKey('model_path')) {
      context.handle(
        _modelPathMeta,
        modelPath.isAcceptableOrUnknown(data['model_path']!, _modelPathMeta),
      );
    }
    if (data.containsKey('tokens_path')) {
      context.handle(
        _tokensPathMeta,
        tokensPath.isAcceptableOrUnknown(data['tokens_path']!, _tokensPathMeta),
      );
    }
    if (data.containsKey('espeak_data_path')) {
      context.handle(
        _espeakDataPathMeta,
        espeakDataPath.isAcceptableOrUnknown(
          data['espeak_data_path']!,
          _espeakDataPathMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoicesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoicesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      languageLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_label'],
      )!,
      espeakVoice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}espeak_voice'],
      )!,
      qualityTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_tier'],
      )!,
      archiveUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archive_url'],
      )!,
      archiveSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archive_size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      modelCardUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_card_url'],
      )!,
      numSpeakers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}num_speakers'],
      )!,
      speakerNamesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}speaker_names_json'],
      )!,
      accentColorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accent_color_hex'],
      )!,
      samplePhrase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_phrase'],
      )!,
      downloadState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_state'],
      )!,
      downloadedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_bytes'],
      )!,
      diskUsageBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disk_usage_bytes'],
      )!,
      installDir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}install_dir'],
      ),
      modelPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_path'],
      ),
      tokensPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tokens_path'],
      ),
      espeakDataPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}espeak_data_path'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VoicesTableTable createAlias(String alias) {
    return $VoicesTableTable(attachedDatabase, alias);
  }
}

class VoicesTableData extends DataClass implements Insertable<VoicesTableData> {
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
  final int numSpeakers;
  final String speakerNamesJson;
  final int accentColorHex;
  final String samplePhrase;
  final String downloadState;
  final int downloadedBytes;
  final int diskUsageBytes;
  final String? installDir;
  final String? modelPath;
  final String? tokensPath;
  final String? espeakDataPath;
  final String? errorMessage;
  final DateTime updatedAt;
  const VoicesTableData({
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
    required this.numSpeakers,
    required this.speakerNamesJson,
    required this.accentColorHex,
    required this.samplePhrase,
    required this.downloadState,
    required this.downloadedBytes,
    required this.diskUsageBytes,
    this.installDir,
    this.modelPath,
    this.tokensPath,
    this.espeakDataPath,
    this.errorMessage,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['language_code'] = Variable<String>(languageCode);
    map['language_label'] = Variable<String>(languageLabel);
    map['espeak_voice'] = Variable<String>(espeakVoice);
    map['quality_tier'] = Variable<String>(qualityTier);
    map['archive_url'] = Variable<String>(archiveUrl);
    map['archive_size_bytes'] = Variable<int>(archiveSizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['license'] = Variable<String>(license);
    map['model_card_url'] = Variable<String>(modelCardUrl);
    map['num_speakers'] = Variable<int>(numSpeakers);
    map['speaker_names_json'] = Variable<String>(speakerNamesJson);
    map['accent_color_hex'] = Variable<int>(accentColorHex);
    map['sample_phrase'] = Variable<String>(samplePhrase);
    map['download_state'] = Variable<String>(downloadState);
    map['downloaded_bytes'] = Variable<int>(downloadedBytes);
    map['disk_usage_bytes'] = Variable<int>(diskUsageBytes);
    if (!nullToAbsent || installDir != null) {
      map['install_dir'] = Variable<String>(installDir);
    }
    if (!nullToAbsent || modelPath != null) {
      map['model_path'] = Variable<String>(modelPath);
    }
    if (!nullToAbsent || tokensPath != null) {
      map['tokens_path'] = Variable<String>(tokensPath);
    }
    if (!nullToAbsent || espeakDataPath != null) {
      map['espeak_data_path'] = Variable<String>(espeakDataPath);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VoicesTableCompanion toCompanion(bool nullToAbsent) {
    return VoicesTableCompanion(
      id: Value(id),
      name: Value(name),
      languageCode: Value(languageCode),
      languageLabel: Value(languageLabel),
      espeakVoice: Value(espeakVoice),
      qualityTier: Value(qualityTier),
      archiveUrl: Value(archiveUrl),
      archiveSizeBytes: Value(archiveSizeBytes),
      sha256: Value(sha256),
      license: Value(license),
      modelCardUrl: Value(modelCardUrl),
      numSpeakers: Value(numSpeakers),
      speakerNamesJson: Value(speakerNamesJson),
      accentColorHex: Value(accentColorHex),
      samplePhrase: Value(samplePhrase),
      downloadState: Value(downloadState),
      downloadedBytes: Value(downloadedBytes),
      diskUsageBytes: Value(diskUsageBytes),
      installDir: installDir == null && nullToAbsent
          ? const Value.absent()
          : Value(installDir),
      modelPath: modelPath == null && nullToAbsent
          ? const Value.absent()
          : Value(modelPath),
      tokensPath: tokensPath == null && nullToAbsent
          ? const Value.absent()
          : Value(tokensPath),
      espeakDataPath: espeakDataPath == null && nullToAbsent
          ? const Value.absent()
          : Value(espeakDataPath),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      updatedAt: Value(updatedAt),
    );
  }

  factory VoicesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoicesTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      languageLabel: serializer.fromJson<String>(json['languageLabel']),
      espeakVoice: serializer.fromJson<String>(json['espeakVoice']),
      qualityTier: serializer.fromJson<String>(json['qualityTier']),
      archiveUrl: serializer.fromJson<String>(json['archiveUrl']),
      archiveSizeBytes: serializer.fromJson<int>(json['archiveSizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      license: serializer.fromJson<String>(json['license']),
      modelCardUrl: serializer.fromJson<String>(json['modelCardUrl']),
      numSpeakers: serializer.fromJson<int>(json['numSpeakers']),
      speakerNamesJson: serializer.fromJson<String>(json['speakerNamesJson']),
      accentColorHex: serializer.fromJson<int>(json['accentColorHex']),
      samplePhrase: serializer.fromJson<String>(json['samplePhrase']),
      downloadState: serializer.fromJson<String>(json['downloadState']),
      downloadedBytes: serializer.fromJson<int>(json['downloadedBytes']),
      diskUsageBytes: serializer.fromJson<int>(json['diskUsageBytes']),
      installDir: serializer.fromJson<String?>(json['installDir']),
      modelPath: serializer.fromJson<String?>(json['modelPath']),
      tokensPath: serializer.fromJson<String?>(json['tokensPath']),
      espeakDataPath: serializer.fromJson<String?>(json['espeakDataPath']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'languageCode': serializer.toJson<String>(languageCode),
      'languageLabel': serializer.toJson<String>(languageLabel),
      'espeakVoice': serializer.toJson<String>(espeakVoice),
      'qualityTier': serializer.toJson<String>(qualityTier),
      'archiveUrl': serializer.toJson<String>(archiveUrl),
      'archiveSizeBytes': serializer.toJson<int>(archiveSizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'license': serializer.toJson<String>(license),
      'modelCardUrl': serializer.toJson<String>(modelCardUrl),
      'numSpeakers': serializer.toJson<int>(numSpeakers),
      'speakerNamesJson': serializer.toJson<String>(speakerNamesJson),
      'accentColorHex': serializer.toJson<int>(accentColorHex),
      'samplePhrase': serializer.toJson<String>(samplePhrase),
      'downloadState': serializer.toJson<String>(downloadState),
      'downloadedBytes': serializer.toJson<int>(downloadedBytes),
      'diskUsageBytes': serializer.toJson<int>(diskUsageBytes),
      'installDir': serializer.toJson<String?>(installDir),
      'modelPath': serializer.toJson<String?>(modelPath),
      'tokensPath': serializer.toJson<String?>(tokensPath),
      'espeakDataPath': serializer.toJson<String?>(espeakDataPath),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VoicesTableData copyWith({
    String? id,
    String? name,
    String? languageCode,
    String? languageLabel,
    String? espeakVoice,
    String? qualityTier,
    String? archiveUrl,
    int? archiveSizeBytes,
    String? sha256,
    String? license,
    String? modelCardUrl,
    int? numSpeakers,
    String? speakerNamesJson,
    int? accentColorHex,
    String? samplePhrase,
    String? downloadState,
    int? downloadedBytes,
    int? diskUsageBytes,
    Value<String?> installDir = const Value.absent(),
    Value<String?> modelPath = const Value.absent(),
    Value<String?> tokensPath = const Value.absent(),
    Value<String?> espeakDataPath = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    DateTime? updatedAt,
  }) => VoicesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    languageCode: languageCode ?? this.languageCode,
    languageLabel: languageLabel ?? this.languageLabel,
    espeakVoice: espeakVoice ?? this.espeakVoice,
    qualityTier: qualityTier ?? this.qualityTier,
    archiveUrl: archiveUrl ?? this.archiveUrl,
    archiveSizeBytes: archiveSizeBytes ?? this.archiveSizeBytes,
    sha256: sha256 ?? this.sha256,
    license: license ?? this.license,
    modelCardUrl: modelCardUrl ?? this.modelCardUrl,
    numSpeakers: numSpeakers ?? this.numSpeakers,
    speakerNamesJson: speakerNamesJson ?? this.speakerNamesJson,
    accentColorHex: accentColorHex ?? this.accentColorHex,
    samplePhrase: samplePhrase ?? this.samplePhrase,
    downloadState: downloadState ?? this.downloadState,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
    diskUsageBytes: diskUsageBytes ?? this.diskUsageBytes,
    installDir: installDir.present ? installDir.value : this.installDir,
    modelPath: modelPath.present ? modelPath.value : this.modelPath,
    tokensPath: tokensPath.present ? tokensPath.value : this.tokensPath,
    espeakDataPath: espeakDataPath.present
        ? espeakDataPath.value
        : this.espeakDataPath,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VoicesTableData copyWithCompanion(VoicesTableCompanion data) {
    return VoicesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      languageLabel: data.languageLabel.present
          ? data.languageLabel.value
          : this.languageLabel,
      espeakVoice: data.espeakVoice.present
          ? data.espeakVoice.value
          : this.espeakVoice,
      qualityTier: data.qualityTier.present
          ? data.qualityTier.value
          : this.qualityTier,
      archiveUrl: data.archiveUrl.present
          ? data.archiveUrl.value
          : this.archiveUrl,
      archiveSizeBytes: data.archiveSizeBytes.present
          ? data.archiveSizeBytes.value
          : this.archiveSizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      license: data.license.present ? data.license.value : this.license,
      modelCardUrl: data.modelCardUrl.present
          ? data.modelCardUrl.value
          : this.modelCardUrl,
      numSpeakers: data.numSpeakers.present
          ? data.numSpeakers.value
          : this.numSpeakers,
      speakerNamesJson: data.speakerNamesJson.present
          ? data.speakerNamesJson.value
          : this.speakerNamesJson,
      accentColorHex: data.accentColorHex.present
          ? data.accentColorHex.value
          : this.accentColorHex,
      samplePhrase: data.samplePhrase.present
          ? data.samplePhrase.value
          : this.samplePhrase,
      downloadState: data.downloadState.present
          ? data.downloadState.value
          : this.downloadState,
      downloadedBytes: data.downloadedBytes.present
          ? data.downloadedBytes.value
          : this.downloadedBytes,
      diskUsageBytes: data.diskUsageBytes.present
          ? data.diskUsageBytes.value
          : this.diskUsageBytes,
      installDir: data.installDir.present
          ? data.installDir.value
          : this.installDir,
      modelPath: data.modelPath.present ? data.modelPath.value : this.modelPath,
      tokensPath: data.tokensPath.present
          ? data.tokensPath.value
          : this.tokensPath,
      espeakDataPath: data.espeakDataPath.present
          ? data.espeakDataPath.value
          : this.espeakDataPath,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoicesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('languageCode: $languageCode, ')
          ..write('languageLabel: $languageLabel, ')
          ..write('espeakVoice: $espeakVoice, ')
          ..write('qualityTier: $qualityTier, ')
          ..write('archiveUrl: $archiveUrl, ')
          ..write('archiveSizeBytes: $archiveSizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('license: $license, ')
          ..write('modelCardUrl: $modelCardUrl, ')
          ..write('numSpeakers: $numSpeakers, ')
          ..write('speakerNamesJson: $speakerNamesJson, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('samplePhrase: $samplePhrase, ')
          ..write('downloadState: $downloadState, ')
          ..write('downloadedBytes: $downloadedBytes, ')
          ..write('diskUsageBytes: $diskUsageBytes, ')
          ..write('installDir: $installDir, ')
          ..write('modelPath: $modelPath, ')
          ..write('tokensPath: $tokensPath, ')
          ..write('espeakDataPath: $espeakDataPath, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    languageCode,
    languageLabel,
    espeakVoice,
    qualityTier,
    archiveUrl,
    archiveSizeBytes,
    sha256,
    license,
    modelCardUrl,
    numSpeakers,
    speakerNamesJson,
    accentColorHex,
    samplePhrase,
    downloadState,
    downloadedBytes,
    diskUsageBytes,
    installDir,
    modelPath,
    tokensPath,
    espeakDataPath,
    errorMessage,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoicesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.languageCode == this.languageCode &&
          other.languageLabel == this.languageLabel &&
          other.espeakVoice == this.espeakVoice &&
          other.qualityTier == this.qualityTier &&
          other.archiveUrl == this.archiveUrl &&
          other.archiveSizeBytes == this.archiveSizeBytes &&
          other.sha256 == this.sha256 &&
          other.license == this.license &&
          other.modelCardUrl == this.modelCardUrl &&
          other.numSpeakers == this.numSpeakers &&
          other.speakerNamesJson == this.speakerNamesJson &&
          other.accentColorHex == this.accentColorHex &&
          other.samplePhrase == this.samplePhrase &&
          other.downloadState == this.downloadState &&
          other.downloadedBytes == this.downloadedBytes &&
          other.diskUsageBytes == this.diskUsageBytes &&
          other.installDir == this.installDir &&
          other.modelPath == this.modelPath &&
          other.tokensPath == this.tokensPath &&
          other.espeakDataPath == this.espeakDataPath &&
          other.errorMessage == this.errorMessage &&
          other.updatedAt == this.updatedAt);
}

class VoicesTableCompanion extends UpdateCompanion<VoicesTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> languageCode;
  final Value<String> languageLabel;
  final Value<String> espeakVoice;
  final Value<String> qualityTier;
  final Value<String> archiveUrl;
  final Value<int> archiveSizeBytes;
  final Value<String> sha256;
  final Value<String> license;
  final Value<String> modelCardUrl;
  final Value<int> numSpeakers;
  final Value<String> speakerNamesJson;
  final Value<int> accentColorHex;
  final Value<String> samplePhrase;
  final Value<String> downloadState;
  final Value<int> downloadedBytes;
  final Value<int> diskUsageBytes;
  final Value<String?> installDir;
  final Value<String?> modelPath;
  final Value<String?> tokensPath;
  final Value<String?> espeakDataPath;
  final Value<String?> errorMessage;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const VoicesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.languageLabel = const Value.absent(),
    this.espeakVoice = const Value.absent(),
    this.qualityTier = const Value.absent(),
    this.archiveUrl = const Value.absent(),
    this.archiveSizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.license = const Value.absent(),
    this.modelCardUrl = const Value.absent(),
    this.numSpeakers = const Value.absent(),
    this.speakerNamesJson = const Value.absent(),
    this.accentColorHex = const Value.absent(),
    this.samplePhrase = const Value.absent(),
    this.downloadState = const Value.absent(),
    this.downloadedBytes = const Value.absent(),
    this.diskUsageBytes = const Value.absent(),
    this.installDir = const Value.absent(),
    this.modelPath = const Value.absent(),
    this.tokensPath = const Value.absent(),
    this.espeakDataPath = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoicesTableCompanion.insert({
    required String id,
    required String name,
    required String languageCode,
    required String languageLabel,
    required String espeakVoice,
    required String qualityTier,
    required String archiveUrl,
    required int archiveSizeBytes,
    required String sha256,
    required String license,
    required String modelCardUrl,
    this.numSpeakers = const Value.absent(),
    this.speakerNamesJson = const Value.absent(),
    required int accentColorHex,
    required String samplePhrase,
    this.downloadState = const Value.absent(),
    this.downloadedBytes = const Value.absent(),
    this.diskUsageBytes = const Value.absent(),
    this.installDir = const Value.absent(),
    this.modelPath = const Value.absent(),
    this.tokensPath = const Value.absent(),
    this.espeakDataPath = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       languageCode = Value(languageCode),
       languageLabel = Value(languageLabel),
       espeakVoice = Value(espeakVoice),
       qualityTier = Value(qualityTier),
       archiveUrl = Value(archiveUrl),
       archiveSizeBytes = Value(archiveSizeBytes),
       sha256 = Value(sha256),
       license = Value(license),
       modelCardUrl = Value(modelCardUrl),
       accentColorHex = Value(accentColorHex),
       samplePhrase = Value(samplePhrase);
  static Insertable<VoicesTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? languageCode,
    Expression<String>? languageLabel,
    Expression<String>? espeakVoice,
    Expression<String>? qualityTier,
    Expression<String>? archiveUrl,
    Expression<int>? archiveSizeBytes,
    Expression<String>? sha256,
    Expression<String>? license,
    Expression<String>? modelCardUrl,
    Expression<int>? numSpeakers,
    Expression<String>? speakerNamesJson,
    Expression<int>? accentColorHex,
    Expression<String>? samplePhrase,
    Expression<String>? downloadState,
    Expression<int>? downloadedBytes,
    Expression<int>? diskUsageBytes,
    Expression<String>? installDir,
    Expression<String>? modelPath,
    Expression<String>? tokensPath,
    Expression<String>? espeakDataPath,
    Expression<String>? errorMessage,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (languageCode != null) 'language_code': languageCode,
      if (languageLabel != null) 'language_label': languageLabel,
      if (espeakVoice != null) 'espeak_voice': espeakVoice,
      if (qualityTier != null) 'quality_tier': qualityTier,
      if (archiveUrl != null) 'archive_url': archiveUrl,
      if (archiveSizeBytes != null) 'archive_size_bytes': archiveSizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (license != null) 'license': license,
      if (modelCardUrl != null) 'model_card_url': modelCardUrl,
      if (numSpeakers != null) 'num_speakers': numSpeakers,
      if (speakerNamesJson != null) 'speaker_names_json': speakerNamesJson,
      if (accentColorHex != null) 'accent_color_hex': accentColorHex,
      if (samplePhrase != null) 'sample_phrase': samplePhrase,
      if (downloadState != null) 'download_state': downloadState,
      if (downloadedBytes != null) 'downloaded_bytes': downloadedBytes,
      if (diskUsageBytes != null) 'disk_usage_bytes': diskUsageBytes,
      if (installDir != null) 'install_dir': installDir,
      if (modelPath != null) 'model_path': modelPath,
      if (tokensPath != null) 'tokens_path': tokensPath,
      if (espeakDataPath != null) 'espeak_data_path': espeakDataPath,
      if (errorMessage != null) 'error_message': errorMessage,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoicesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? languageCode,
    Value<String>? languageLabel,
    Value<String>? espeakVoice,
    Value<String>? qualityTier,
    Value<String>? archiveUrl,
    Value<int>? archiveSizeBytes,
    Value<String>? sha256,
    Value<String>? license,
    Value<String>? modelCardUrl,
    Value<int>? numSpeakers,
    Value<String>? speakerNamesJson,
    Value<int>? accentColorHex,
    Value<String>? samplePhrase,
    Value<String>? downloadState,
    Value<int>? downloadedBytes,
    Value<int>? diskUsageBytes,
    Value<String?>? installDir,
    Value<String?>? modelPath,
    Value<String?>? tokensPath,
    Value<String?>? espeakDataPath,
    Value<String?>? errorMessage,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return VoicesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      languageCode: languageCode ?? this.languageCode,
      languageLabel: languageLabel ?? this.languageLabel,
      espeakVoice: espeakVoice ?? this.espeakVoice,
      qualityTier: qualityTier ?? this.qualityTier,
      archiveUrl: archiveUrl ?? this.archiveUrl,
      archiveSizeBytes: archiveSizeBytes ?? this.archiveSizeBytes,
      sha256: sha256 ?? this.sha256,
      license: license ?? this.license,
      modelCardUrl: modelCardUrl ?? this.modelCardUrl,
      numSpeakers: numSpeakers ?? this.numSpeakers,
      speakerNamesJson: speakerNamesJson ?? this.speakerNamesJson,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      samplePhrase: samplePhrase ?? this.samplePhrase,
      downloadState: downloadState ?? this.downloadState,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      diskUsageBytes: diskUsageBytes ?? this.diskUsageBytes,
      installDir: installDir ?? this.installDir,
      modelPath: modelPath ?? this.modelPath,
      tokensPath: tokensPath ?? this.tokensPath,
      espeakDataPath: espeakDataPath ?? this.espeakDataPath,
      errorMessage: errorMessage ?? this.errorMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (languageLabel.present) {
      map['language_label'] = Variable<String>(languageLabel.value);
    }
    if (espeakVoice.present) {
      map['espeak_voice'] = Variable<String>(espeakVoice.value);
    }
    if (qualityTier.present) {
      map['quality_tier'] = Variable<String>(qualityTier.value);
    }
    if (archiveUrl.present) {
      map['archive_url'] = Variable<String>(archiveUrl.value);
    }
    if (archiveSizeBytes.present) {
      map['archive_size_bytes'] = Variable<int>(archiveSizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (modelCardUrl.present) {
      map['model_card_url'] = Variable<String>(modelCardUrl.value);
    }
    if (numSpeakers.present) {
      map['num_speakers'] = Variable<int>(numSpeakers.value);
    }
    if (speakerNamesJson.present) {
      map['speaker_names_json'] = Variable<String>(speakerNamesJson.value);
    }
    if (accentColorHex.present) {
      map['accent_color_hex'] = Variable<int>(accentColorHex.value);
    }
    if (samplePhrase.present) {
      map['sample_phrase'] = Variable<String>(samplePhrase.value);
    }
    if (downloadState.present) {
      map['download_state'] = Variable<String>(downloadState.value);
    }
    if (downloadedBytes.present) {
      map['downloaded_bytes'] = Variable<int>(downloadedBytes.value);
    }
    if (diskUsageBytes.present) {
      map['disk_usage_bytes'] = Variable<int>(diskUsageBytes.value);
    }
    if (installDir.present) {
      map['install_dir'] = Variable<String>(installDir.value);
    }
    if (modelPath.present) {
      map['model_path'] = Variable<String>(modelPath.value);
    }
    if (tokensPath.present) {
      map['tokens_path'] = Variable<String>(tokensPath.value);
    }
    if (espeakDataPath.present) {
      map['espeak_data_path'] = Variable<String>(espeakDataPath.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoicesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('languageCode: $languageCode, ')
          ..write('languageLabel: $languageLabel, ')
          ..write('espeakVoice: $espeakVoice, ')
          ..write('qualityTier: $qualityTier, ')
          ..write('archiveUrl: $archiveUrl, ')
          ..write('archiveSizeBytes: $archiveSizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('license: $license, ')
          ..write('modelCardUrl: $modelCardUrl, ')
          ..write('numSpeakers: $numSpeakers, ')
          ..write('speakerNamesJson: $speakerNamesJson, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('samplePhrase: $samplePhrase, ')
          ..write('downloadState: $downloadState, ')
          ..write('downloadedBytes: $downloadedBytes, ')
          ..write('diskUsageBytes: $diskUsageBytes, ')
          ..write('installDir: $installDir, ')
          ..write('modelPath: $modelPath, ')
          ..write('tokensPath: $tokensPath, ')
          ..write('espeakDataPath: $espeakDataPath, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClipsTableTable extends ClipsTable
    with TableInfo<$ClipsTableTable, ClipsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClipsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textContentMeta = const VerificationMeta(
    'textContent',
  );
  @override
  late final GeneratedColumn<String> textContent = GeneratedColumn<String>(
    'text_content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceIdMeta = const VerificationMeta(
    'voiceId',
  );
  @override
  late final GeneratedColumn<String> voiceId = GeneratedColumn<String>(
    'voice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceNameMeta = const VerificationMeta(
    'voiceName',
  );
  @override
  late final GeneratedColumn<String> voiceName = GeneratedColumn<String>(
    'voice_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageLabelMeta = const VerificationMeta(
    'languageLabel',
  );
  @override
  late final GeneratedColumn<String> languageLabel = GeneratedColumn<String>(
    'language_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speakerIdMeta = const VerificationMeta(
    'speakerId',
  );
  @override
  late final GeneratedColumn<int> speakerId = GeneratedColumn<int>(
    'speaker_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<double> speed = GeneratedColumn<double>(
    'speed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waveformJsonMeta = const VerificationMeta(
    'waveformJson',
  );
  @override
  late final GeneratedColumn<String> waveformJson = GeneratedColumn<String>(
    'waveform_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _accentColorHexMeta = const VerificationMeta(
    'accentColorHex',
  );
  @override
  late final GeneratedColumn<int> accentColorHex = GeneratedColumn<int>(
    'accent_color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    textContent,
    voiceId,
    voiceName,
    languageLabel,
    speakerId,
    speed,
    durationMs,
    filePath,
    fileSizeBytes,
    waveformJson,
    accentColorHex,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clips_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClipsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('text_content')) {
      context.handle(
        _textContentMeta,
        textContent.isAcceptableOrUnknown(
          data['text_content']!,
          _textContentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textContentMeta);
    }
    if (data.containsKey('voice_id')) {
      context.handle(
        _voiceIdMeta,
        voiceId.isAcceptableOrUnknown(data['voice_id']!, _voiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_voiceIdMeta);
    }
    if (data.containsKey('voice_name')) {
      context.handle(
        _voiceNameMeta,
        voiceName.isAcceptableOrUnknown(data['voice_name']!, _voiceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_voiceNameMeta);
    }
    if (data.containsKey('language_label')) {
      context.handle(
        _languageLabelMeta,
        languageLabel.isAcceptableOrUnknown(
          data['language_label']!,
          _languageLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageLabelMeta);
    }
    if (data.containsKey('speaker_id')) {
      context.handle(
        _speakerIdMeta,
        speakerId.isAcceptableOrUnknown(data['speaker_id']!, _speakerIdMeta),
      );
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileSizeBytesMeta);
    }
    if (data.containsKey('waveform_json')) {
      context.handle(
        _waveformJsonMeta,
        waveformJson.isAcceptableOrUnknown(
          data['waveform_json']!,
          _waveformJsonMeta,
        ),
      );
    }
    if (data.containsKey('accent_color_hex')) {
      context.handle(
        _accentColorHexMeta,
        accentColorHex.isAcceptableOrUnknown(
          data['accent_color_hex']!,
          _accentColorHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accentColorHexMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClipsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClipsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      textContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_content'],
      )!,
      voiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_id'],
      )!,
      voiceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_name'],
      )!,
      languageLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_label'],
      )!,
      speakerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speaker_id'],
      )!,
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      waveformJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}waveform_json'],
      )!,
      accentColorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accent_color_hex'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ClipsTableTable createAlias(String alias) {
    return $ClipsTableTable(attachedDatabase, alias);
  }
}

class ClipsTableData extends DataClass implements Insertable<ClipsTableData> {
  final String id;
  final String title;
  final String textContent;
  final String voiceId;
  final String voiceName;
  final String languageLabel;
  final int speakerId;
  final double speed;
  final int durationMs;
  final String filePath;
  final int fileSizeBytes;
  final String waveformJson;
  final int accentColorHex;
  final DateTime createdAt;
  const ClipsTableData({
    required this.id,
    required this.title,
    required this.textContent,
    required this.voiceId,
    required this.voiceName,
    required this.languageLabel,
    required this.speakerId,
    required this.speed,
    required this.durationMs,
    required this.filePath,
    required this.fileSizeBytes,
    required this.waveformJson,
    required this.accentColorHex,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['text_content'] = Variable<String>(textContent);
    map['voice_id'] = Variable<String>(voiceId);
    map['voice_name'] = Variable<String>(voiceName);
    map['language_label'] = Variable<String>(languageLabel);
    map['speaker_id'] = Variable<int>(speakerId);
    map['speed'] = Variable<double>(speed);
    map['duration_ms'] = Variable<int>(durationMs);
    map['file_path'] = Variable<String>(filePath);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['waveform_json'] = Variable<String>(waveformJson);
    map['accent_color_hex'] = Variable<int>(accentColorHex);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ClipsTableCompanion toCompanion(bool nullToAbsent) {
    return ClipsTableCompanion(
      id: Value(id),
      title: Value(title),
      textContent: Value(textContent),
      voiceId: Value(voiceId),
      voiceName: Value(voiceName),
      languageLabel: Value(languageLabel),
      speakerId: Value(speakerId),
      speed: Value(speed),
      durationMs: Value(durationMs),
      filePath: Value(filePath),
      fileSizeBytes: Value(fileSizeBytes),
      waveformJson: Value(waveformJson),
      accentColorHex: Value(accentColorHex),
      createdAt: Value(createdAt),
    );
  }

  factory ClipsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClipsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      textContent: serializer.fromJson<String>(json['textContent']),
      voiceId: serializer.fromJson<String>(json['voiceId']),
      voiceName: serializer.fromJson<String>(json['voiceName']),
      languageLabel: serializer.fromJson<String>(json['languageLabel']),
      speakerId: serializer.fromJson<int>(json['speakerId']),
      speed: serializer.fromJson<double>(json['speed']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      waveformJson: serializer.fromJson<String>(json['waveformJson']),
      accentColorHex: serializer.fromJson<int>(json['accentColorHex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'textContent': serializer.toJson<String>(textContent),
      'voiceId': serializer.toJson<String>(voiceId),
      'voiceName': serializer.toJson<String>(voiceName),
      'languageLabel': serializer.toJson<String>(languageLabel),
      'speakerId': serializer.toJson<int>(speakerId),
      'speed': serializer.toJson<double>(speed),
      'durationMs': serializer.toJson<int>(durationMs),
      'filePath': serializer.toJson<String>(filePath),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'waveformJson': serializer.toJson<String>(waveformJson),
      'accentColorHex': serializer.toJson<int>(accentColorHex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ClipsTableData copyWith({
    String? id,
    String? title,
    String? textContent,
    String? voiceId,
    String? voiceName,
    String? languageLabel,
    int? speakerId,
    double? speed,
    int? durationMs,
    String? filePath,
    int? fileSizeBytes,
    String? waveformJson,
    int? accentColorHex,
    DateTime? createdAt,
  }) => ClipsTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    textContent: textContent ?? this.textContent,
    voiceId: voiceId ?? this.voiceId,
    voiceName: voiceName ?? this.voiceName,
    languageLabel: languageLabel ?? this.languageLabel,
    speakerId: speakerId ?? this.speakerId,
    speed: speed ?? this.speed,
    durationMs: durationMs ?? this.durationMs,
    filePath: filePath ?? this.filePath,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    waveformJson: waveformJson ?? this.waveformJson,
    accentColorHex: accentColorHex ?? this.accentColorHex,
    createdAt: createdAt ?? this.createdAt,
  );
  ClipsTableData copyWithCompanion(ClipsTableCompanion data) {
    return ClipsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      textContent: data.textContent.present
          ? data.textContent.value
          : this.textContent,
      voiceId: data.voiceId.present ? data.voiceId.value : this.voiceId,
      voiceName: data.voiceName.present ? data.voiceName.value : this.voiceName,
      languageLabel: data.languageLabel.present
          ? data.languageLabel.value
          : this.languageLabel,
      speakerId: data.speakerId.present ? data.speakerId.value : this.speakerId,
      speed: data.speed.present ? data.speed.value : this.speed,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      waveformJson: data.waveformJson.present
          ? data.waveformJson.value
          : this.waveformJson,
      accentColorHex: data.accentColorHex.present
          ? data.accentColorHex.value
          : this.accentColorHex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClipsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('textContent: $textContent, ')
          ..write('voiceId: $voiceId, ')
          ..write('voiceName: $voiceName, ')
          ..write('languageLabel: $languageLabel, ')
          ..write('speakerId: $speakerId, ')
          ..write('speed: $speed, ')
          ..write('durationMs: $durationMs, ')
          ..write('filePath: $filePath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('waveformJson: $waveformJson, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    textContent,
    voiceId,
    voiceName,
    languageLabel,
    speakerId,
    speed,
    durationMs,
    filePath,
    fileSizeBytes,
    waveformJson,
    accentColorHex,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClipsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.textContent == this.textContent &&
          other.voiceId == this.voiceId &&
          other.voiceName == this.voiceName &&
          other.languageLabel == this.languageLabel &&
          other.speakerId == this.speakerId &&
          other.speed == this.speed &&
          other.durationMs == this.durationMs &&
          other.filePath == this.filePath &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.waveformJson == this.waveformJson &&
          other.accentColorHex == this.accentColorHex &&
          other.createdAt == this.createdAt);
}

class ClipsTableCompanion extends UpdateCompanion<ClipsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> textContent;
  final Value<String> voiceId;
  final Value<String> voiceName;
  final Value<String> languageLabel;
  final Value<int> speakerId;
  final Value<double> speed;
  final Value<int> durationMs;
  final Value<String> filePath;
  final Value<int> fileSizeBytes;
  final Value<String> waveformJson;
  final Value<int> accentColorHex;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ClipsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.textContent = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.voiceName = const Value.absent(),
    this.languageLabel = const Value.absent(),
    this.speakerId = const Value.absent(),
    this.speed = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.waveformJson = const Value.absent(),
    this.accentColorHex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClipsTableCompanion.insert({
    required String id,
    required String title,
    required String textContent,
    required String voiceId,
    required String voiceName,
    required String languageLabel,
    this.speakerId = const Value.absent(),
    this.speed = const Value.absent(),
    required int durationMs,
    required String filePath,
    required int fileSizeBytes,
    this.waveformJson = const Value.absent(),
    required int accentColorHex,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       textContent = Value(textContent),
       voiceId = Value(voiceId),
       voiceName = Value(voiceName),
       languageLabel = Value(languageLabel),
       durationMs = Value(durationMs),
       filePath = Value(filePath),
       fileSizeBytes = Value(fileSizeBytes),
       accentColorHex = Value(accentColorHex);
  static Insertable<ClipsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? textContent,
    Expression<String>? voiceId,
    Expression<String>? voiceName,
    Expression<String>? languageLabel,
    Expression<int>? speakerId,
    Expression<double>? speed,
    Expression<int>? durationMs,
    Expression<String>? filePath,
    Expression<int>? fileSizeBytes,
    Expression<String>? waveformJson,
    Expression<int>? accentColorHex,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (textContent != null) 'text_content': textContent,
      if (voiceId != null) 'voice_id': voiceId,
      if (voiceName != null) 'voice_name': voiceName,
      if (languageLabel != null) 'language_label': languageLabel,
      if (speakerId != null) 'speaker_id': speakerId,
      if (speed != null) 'speed': speed,
      if (durationMs != null) 'duration_ms': durationMs,
      if (filePath != null) 'file_path': filePath,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (waveformJson != null) 'waveform_json': waveformJson,
      if (accentColorHex != null) 'accent_color_hex': accentColorHex,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClipsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? textContent,
    Value<String>? voiceId,
    Value<String>? voiceName,
    Value<String>? languageLabel,
    Value<int>? speakerId,
    Value<double>? speed,
    Value<int>? durationMs,
    Value<String>? filePath,
    Value<int>? fileSizeBytes,
    Value<String>? waveformJson,
    Value<int>? accentColorHex,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ClipsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      textContent: textContent ?? this.textContent,
      voiceId: voiceId ?? this.voiceId,
      voiceName: voiceName ?? this.voiceName,
      languageLabel: languageLabel ?? this.languageLabel,
      speakerId: speakerId ?? this.speakerId,
      speed: speed ?? this.speed,
      durationMs: durationMs ?? this.durationMs,
      filePath: filePath ?? this.filePath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      waveformJson: waveformJson ?? this.waveformJson,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (textContent.present) {
      map['text_content'] = Variable<String>(textContent.value);
    }
    if (voiceId.present) {
      map['voice_id'] = Variable<String>(voiceId.value);
    }
    if (voiceName.present) {
      map['voice_name'] = Variable<String>(voiceName.value);
    }
    if (languageLabel.present) {
      map['language_label'] = Variable<String>(languageLabel.value);
    }
    if (speakerId.present) {
      map['speaker_id'] = Variable<int>(speakerId.value);
    }
    if (speed.present) {
      map['speed'] = Variable<double>(speed.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (waveformJson.present) {
      map['waveform_json'] = Variable<String>(waveformJson.value);
    }
    if (accentColorHex.present) {
      map['accent_color_hex'] = Variable<int>(accentColorHex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClipsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('textContent: $textContent, ')
          ..write('voiceId: $voiceId, ')
          ..write('voiceName: $voiceName, ')
          ..write('languageLabel: $languageLabel, ')
          ..write('speakerId: $speakerId, ')
          ..write('speed: $speed, ')
          ..write('durationMs: $durationMs, ')
          ..write('filePath: $filePath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('waveformJson: $waveformJson, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTableTable extends PreferencesTable
    with TableInfo<$PreferencesTableTable, PreferencesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferencesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PreferencesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferencesTableData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $PreferencesTableTable createAlias(String alias) {
    return $PreferencesTableTable(attachedDatabase, alias);
  }
}

class PreferencesTableData extends DataClass
    implements Insertable<PreferencesTableData> {
  final String key;
  final String value;
  const PreferencesTableData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return PreferencesTableCompanion(key: Value(key), value: Value(value));
  }

  factory PreferencesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferencesTableData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  PreferencesTableData copyWith({String? key, String? value}) =>
      PreferencesTableData(key: key ?? this.key, value: value ?? this.value);
  PreferencesTableData copyWithCompanion(PreferencesTableCompanion data) {
    return PreferencesTableData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesTableData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferencesTableData &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesTableCompanion extends UpdateCompanion<PreferencesTableData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<PreferencesTableData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VoicesTableTable voicesTable = $VoicesTableTable(this);
  late final $ClipsTableTable clipsTable = $ClipsTableTable(this);
  late final $PreferencesTableTable preferencesTable = $PreferencesTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    voicesTable,
    clipsTable,
    preferencesTable,
  ];
}

typedef $$VoicesTableTableCreateCompanionBuilder =
    VoicesTableCompanion Function({
      required String id,
      required String name,
      required String languageCode,
      required String languageLabel,
      required String espeakVoice,
      required String qualityTier,
      required String archiveUrl,
      required int archiveSizeBytes,
      required String sha256,
      required String license,
      required String modelCardUrl,
      Value<int> numSpeakers,
      Value<String> speakerNamesJson,
      required int accentColorHex,
      required String samplePhrase,
      Value<String> downloadState,
      Value<int> downloadedBytes,
      Value<int> diskUsageBytes,
      Value<String?> installDir,
      Value<String?> modelPath,
      Value<String?> tokensPath,
      Value<String?> espeakDataPath,
      Value<String?> errorMessage,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$VoicesTableTableUpdateCompanionBuilder =
    VoicesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> languageCode,
      Value<String> languageLabel,
      Value<String> espeakVoice,
      Value<String> qualityTier,
      Value<String> archiveUrl,
      Value<int> archiveSizeBytes,
      Value<String> sha256,
      Value<String> license,
      Value<String> modelCardUrl,
      Value<int> numSpeakers,
      Value<String> speakerNamesJson,
      Value<int> accentColorHex,
      Value<String> samplePhrase,
      Value<String> downloadState,
      Value<int> downloadedBytes,
      Value<int> diskUsageBytes,
      Value<String?> installDir,
      Value<String?> modelPath,
      Value<String?> tokensPath,
      Value<String?> espeakDataPath,
      Value<String?> errorMessage,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$VoicesTableTableFilterComposer
    extends Composer<_$AppDatabase, $VoicesTableTable> {
  $$VoicesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageLabel => $composableBuilder(
    column: $table.languageLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get espeakVoice => $composableBuilder(
    column: $table.espeakVoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualityTier => $composableBuilder(
    column: $table.qualityTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archiveUrl => $composableBuilder(
    column: $table.archiveUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archiveSizeBytes => $composableBuilder(
    column: $table.archiveSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelCardUrl => $composableBuilder(
    column: $table.modelCardUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numSpeakers => $composableBuilder(
    column: $table.numSpeakers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speakerNamesJson => $composableBuilder(
    column: $table.speakerNamesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get samplePhrase => $composableBuilder(
    column: $table.samplePhrase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadState => $composableBuilder(
    column: $table.downloadState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diskUsageBytes => $composableBuilder(
    column: $table.diskUsageBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get installDir => $composableBuilder(
    column: $table.installDir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelPath => $composableBuilder(
    column: $table.modelPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokensPath => $composableBuilder(
    column: $table.tokensPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get espeakDataPath => $composableBuilder(
    column: $table.espeakDataPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VoicesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $VoicesTableTable> {
  $$VoicesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageLabel => $composableBuilder(
    column: $table.languageLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get espeakVoice => $composableBuilder(
    column: $table.espeakVoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualityTier => $composableBuilder(
    column: $table.qualityTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archiveUrl => $composableBuilder(
    column: $table.archiveUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archiveSizeBytes => $composableBuilder(
    column: $table.archiveSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelCardUrl => $composableBuilder(
    column: $table.modelCardUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numSpeakers => $composableBuilder(
    column: $table.numSpeakers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speakerNamesJson => $composableBuilder(
    column: $table.speakerNamesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get samplePhrase => $composableBuilder(
    column: $table.samplePhrase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadState => $composableBuilder(
    column: $table.downloadState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diskUsageBytes => $composableBuilder(
    column: $table.diskUsageBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installDir => $composableBuilder(
    column: $table.installDir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelPath => $composableBuilder(
    column: $table.modelPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokensPath => $composableBuilder(
    column: $table.tokensPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get espeakDataPath => $composableBuilder(
    column: $table.espeakDataPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoicesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoicesTableTable> {
  $$VoicesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageLabel => $composableBuilder(
    column: $table.languageLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get espeakVoice => $composableBuilder(
    column: $table.espeakVoice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualityTier => $composableBuilder(
    column: $table.qualityTier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archiveUrl => $composableBuilder(
    column: $table.archiveUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archiveSizeBytes => $composableBuilder(
    column: $table.archiveSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<String> get modelCardUrl => $composableBuilder(
    column: $table.modelCardUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get numSpeakers => $composableBuilder(
    column: $table.numSpeakers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get speakerNamesJson => $composableBuilder(
    column: $table.speakerNamesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get samplePhrase => $composableBuilder(
    column: $table.samplePhrase,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadState => $composableBuilder(
    column: $table.downloadState,
    builder: (column) => column,
  );

  GeneratedColumn<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diskUsageBytes => $composableBuilder(
    column: $table.diskUsageBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get installDir => $composableBuilder(
    column: $table.installDir,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelPath =>
      $composableBuilder(column: $table.modelPath, builder: (column) => column);

  GeneratedColumn<String> get tokensPath => $composableBuilder(
    column: $table.tokensPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get espeakDataPath => $composableBuilder(
    column: $table.espeakDataPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VoicesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoicesTableTable,
          VoicesTableData,
          $$VoicesTableTableFilterComposer,
          $$VoicesTableTableOrderingComposer,
          $$VoicesTableTableAnnotationComposer,
          $$VoicesTableTableCreateCompanionBuilder,
          $$VoicesTableTableUpdateCompanionBuilder,
          (
            VoicesTableData,
            BaseReferences<_$AppDatabase, $VoicesTableTable, VoicesTableData>,
          ),
          VoicesTableData,
          PrefetchHooks Function()
        > {
  $$VoicesTableTableTableManager(_$AppDatabase db, $VoicesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoicesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoicesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoicesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> languageLabel = const Value.absent(),
                Value<String> espeakVoice = const Value.absent(),
                Value<String> qualityTier = const Value.absent(),
                Value<String> archiveUrl = const Value.absent(),
                Value<int> archiveSizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> license = const Value.absent(),
                Value<String> modelCardUrl = const Value.absent(),
                Value<int> numSpeakers = const Value.absent(),
                Value<String> speakerNamesJson = const Value.absent(),
                Value<int> accentColorHex = const Value.absent(),
                Value<String> samplePhrase = const Value.absent(),
                Value<String> downloadState = const Value.absent(),
                Value<int> downloadedBytes = const Value.absent(),
                Value<int> diskUsageBytes = const Value.absent(),
                Value<String?> installDir = const Value.absent(),
                Value<String?> modelPath = const Value.absent(),
                Value<String?> tokensPath = const Value.absent(),
                Value<String?> espeakDataPath = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoicesTableCompanion(
                id: id,
                name: name,
                languageCode: languageCode,
                languageLabel: languageLabel,
                espeakVoice: espeakVoice,
                qualityTier: qualityTier,
                archiveUrl: archiveUrl,
                archiveSizeBytes: archiveSizeBytes,
                sha256: sha256,
                license: license,
                modelCardUrl: modelCardUrl,
                numSpeakers: numSpeakers,
                speakerNamesJson: speakerNamesJson,
                accentColorHex: accentColorHex,
                samplePhrase: samplePhrase,
                downloadState: downloadState,
                downloadedBytes: downloadedBytes,
                diskUsageBytes: diskUsageBytes,
                installDir: installDir,
                modelPath: modelPath,
                tokensPath: tokensPath,
                espeakDataPath: espeakDataPath,
                errorMessage: errorMessage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String languageCode,
                required String languageLabel,
                required String espeakVoice,
                required String qualityTier,
                required String archiveUrl,
                required int archiveSizeBytes,
                required String sha256,
                required String license,
                required String modelCardUrl,
                Value<int> numSpeakers = const Value.absent(),
                Value<String> speakerNamesJson = const Value.absent(),
                required int accentColorHex,
                required String samplePhrase,
                Value<String> downloadState = const Value.absent(),
                Value<int> downloadedBytes = const Value.absent(),
                Value<int> diskUsageBytes = const Value.absent(),
                Value<String?> installDir = const Value.absent(),
                Value<String?> modelPath = const Value.absent(),
                Value<String?> tokensPath = const Value.absent(),
                Value<String?> espeakDataPath = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoicesTableCompanion.insert(
                id: id,
                name: name,
                languageCode: languageCode,
                languageLabel: languageLabel,
                espeakVoice: espeakVoice,
                qualityTier: qualityTier,
                archiveUrl: archiveUrl,
                archiveSizeBytes: archiveSizeBytes,
                sha256: sha256,
                license: license,
                modelCardUrl: modelCardUrl,
                numSpeakers: numSpeakers,
                speakerNamesJson: speakerNamesJson,
                accentColorHex: accentColorHex,
                samplePhrase: samplePhrase,
                downloadState: downloadState,
                downloadedBytes: downloadedBytes,
                diskUsageBytes: diskUsageBytes,
                installDir: installDir,
                modelPath: modelPath,
                tokensPath: tokensPath,
                espeakDataPath: espeakDataPath,
                errorMessage: errorMessage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VoicesTableTable, VoicesTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VoicesTableTable,
                    VoicesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VoicesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoicesTableTable,
      VoicesTableData,
      $$VoicesTableTableFilterComposer,
      $$VoicesTableTableOrderingComposer,
      $$VoicesTableTableAnnotationComposer,
      $$VoicesTableTableCreateCompanionBuilder,
      $$VoicesTableTableUpdateCompanionBuilder,
      (
        VoicesTableData,
        BaseReferences<_$AppDatabase, $VoicesTableTable, VoicesTableData>,
      ),
      VoicesTableData,
      PrefetchHooks Function()
    >;
typedef $$ClipsTableTableCreateCompanionBuilder =
    ClipsTableCompanion Function({
      required String id,
      required String title,
      required String textContent,
      required String voiceId,
      required String voiceName,
      required String languageLabel,
      Value<int> speakerId,
      Value<double> speed,
      required int durationMs,
      required String filePath,
      required int fileSizeBytes,
      Value<String> waveformJson,
      required int accentColorHex,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ClipsTableTableUpdateCompanionBuilder =
    ClipsTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> textContent,
      Value<String> voiceId,
      Value<String> voiceName,
      Value<String> languageLabel,
      Value<int> speakerId,
      Value<double> speed,
      Value<int> durationMs,
      Value<String> filePath,
      Value<int> fileSizeBytes,
      Value<String> waveformJson,
      Value<int> accentColorHex,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ClipsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ClipsTableTable> {
  $$ClipsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceId => $composableBuilder(
    column: $table.voiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceName => $composableBuilder(
    column: $table.voiceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageLabel => $composableBuilder(
    column: $table.languageLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speakerId => $composableBuilder(
    column: $table.speakerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waveformJson => $composableBuilder(
    column: $table.waveformJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClipsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ClipsTableTable> {
  $$ClipsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceId => $composableBuilder(
    column: $table.voiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceName => $composableBuilder(
    column: $table.voiceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageLabel => $composableBuilder(
    column: $table.languageLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speakerId => $composableBuilder(
    column: $table.speakerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waveformJson => $composableBuilder(
    column: $table.waveformJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClipsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClipsTableTable> {
  $$ClipsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voiceId =>
      $composableBuilder(column: $table.voiceId, builder: (column) => column);

  GeneratedColumn<String> get voiceName =>
      $composableBuilder(column: $table.voiceName, builder: (column) => column);

  GeneratedColumn<String> get languageLabel => $composableBuilder(
    column: $table.languageLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get speakerId =>
      $composableBuilder(column: $table.speakerId, builder: (column) => column);

  GeneratedColumn<double> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waveformJson => $composableBuilder(
    column: $table.waveformJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ClipsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClipsTableTable,
          ClipsTableData,
          $$ClipsTableTableFilterComposer,
          $$ClipsTableTableOrderingComposer,
          $$ClipsTableTableAnnotationComposer,
          $$ClipsTableTableCreateCompanionBuilder,
          $$ClipsTableTableUpdateCompanionBuilder,
          (
            ClipsTableData,
            BaseReferences<_$AppDatabase, $ClipsTableTable, ClipsTableData>,
          ),
          ClipsTableData,
          PrefetchHooks Function()
        > {
  $$ClipsTableTableTableManager(_$AppDatabase db, $ClipsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClipsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClipsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClipsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> textContent = const Value.absent(),
                Value<String> voiceId = const Value.absent(),
                Value<String> voiceName = const Value.absent(),
                Value<String> languageLabel = const Value.absent(),
                Value<int> speakerId = const Value.absent(),
                Value<double> speed = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> waveformJson = const Value.absent(),
                Value<int> accentColorHex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClipsTableCompanion(
                id: id,
                title: title,
                textContent: textContent,
                voiceId: voiceId,
                voiceName: voiceName,
                languageLabel: languageLabel,
                speakerId: speakerId,
                speed: speed,
                durationMs: durationMs,
                filePath: filePath,
                fileSizeBytes: fileSizeBytes,
                waveformJson: waveformJson,
                accentColorHex: accentColorHex,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String textContent,
                required String voiceId,
                required String voiceName,
                required String languageLabel,
                Value<int> speakerId = const Value.absent(),
                Value<double> speed = const Value.absent(),
                required int durationMs,
                required String filePath,
                required int fileSizeBytes,
                Value<String> waveformJson = const Value.absent(),
                required int accentColorHex,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClipsTableCompanion.insert(
                id: id,
                title: title,
                textContent: textContent,
                voiceId: voiceId,
                voiceName: voiceName,
                languageLabel: languageLabel,
                speakerId: speakerId,
                speed: speed,
                durationMs: durationMs,
                filePath: filePath,
                fileSizeBytes: fileSizeBytes,
                waveformJson: waveformJson,
                accentColorHex: accentColorHex,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClipsTableTable, ClipsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClipsTableTable,
                    ClipsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClipsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClipsTableTable,
      ClipsTableData,
      $$ClipsTableTableFilterComposer,
      $$ClipsTableTableOrderingComposer,
      $$ClipsTableTableAnnotationComposer,
      $$ClipsTableTableCreateCompanionBuilder,
      $$ClipsTableTableUpdateCompanionBuilder,
      (
        ClipsTableData,
        BaseReferences<_$AppDatabase, $ClipsTableTable, ClipsTableData>,
      ),
      ClipsTableData,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableTableCreateCompanionBuilder =
    PreferencesTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableTableUpdateCompanionBuilder =
    PreferencesTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTableTable> {
  $$PreferencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTableTable> {
  $$PreferencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTableTable> {
  $$PreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$PreferencesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTableTable,
          PreferencesTableData,
          $$PreferencesTableTableFilterComposer,
          $$PreferencesTableTableOrderingComposer,
          $$PreferencesTableTableAnnotationComposer,
          $$PreferencesTableTableCreateCompanionBuilder,
          $$PreferencesTableTableUpdateCompanionBuilder,
          (
            PreferencesTableData,
            BaseReferences<
              _$AppDatabase,
              $PreferencesTableTable,
              PreferencesTableData
            >,
          ),
          PreferencesTableData,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableTableManager(
    _$AppDatabase db,
    $PreferencesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesTableCompanion(
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTableTable, PreferencesTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PreferencesTableTable,
                    PreferencesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTableTable,
      PreferencesTableData,
      $$PreferencesTableTableFilterComposer,
      $$PreferencesTableTableOrderingComposer,
      $$PreferencesTableTableAnnotationComposer,
      $$PreferencesTableTableCreateCompanionBuilder,
      $$PreferencesTableTableUpdateCompanionBuilder,
      (
        PreferencesTableData,
        BaseReferences<
          _$AppDatabase,
          $PreferencesTableTable,
          PreferencesTableData
        >,
      ),
      PreferencesTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VoicesTableTableTableManager get voicesTable =>
      $$VoicesTableTableTableManager(_db, _db.voicesTable);
  $$ClipsTableTableTableManager get clipsTable =>
      $$ClipsTableTableTableManager(_db, _db.clipsTable);
  $$PreferencesTableTableTableManager get preferencesTable =>
      $$PreferencesTableTableTableManager(_db, _db.preferencesTable);
}
