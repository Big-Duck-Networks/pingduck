// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_storage.dart';

// ignore_for_file: type=lint
class $NetworksTable extends Networks with TableInfo<$NetworksTable, Network> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _cidrMeta = const VerificationMeta('cidr');
  @override
  late final GeneratedColumn<String> cidr = GeneratedColumn<String>(
    'cidr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gatewayMeta = const VerificationMeta(
    'gateway',
  );
  @override
  late final GeneratedColumn<String> gateway = GeneratedColumn<String>(
    'gateway',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastScanAtMeta = const VerificationMeta(
    'lastScanAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastScanAt = GeneratedColumn<DateTime>(
    'last_scan_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ssidMeta = const VerificationMeta('ssid');
  @override
  late final GeneratedColumn<String> ssid = GeneratedColumn<String>(
    'ssid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _securityCheckedAtMeta = const VerificationMeta(
    'securityCheckedAt',
  );
  @override
  late final GeneratedColumn<DateTime> securityCheckedAt =
      GeneratedColumn<DateTime>(
        'security_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _upnpEnabledMeta = const VerificationMeta(
    'upnpEnabled',
  );
  @override
  late final GeneratedColumn<bool> upnpEnabled = GeneratedColumn<bool>(
    'upnp_enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("upnp_enabled" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    key,
    cidr,
    gateway,
    lastScanAt,
    ssid,
    remoteId,
    securityCheckedAt,
    upnpEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'networks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Network> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('cidr')) {
      context.handle(
        _cidrMeta,
        cidr.isAcceptableOrUnknown(data['cidr']!, _cidrMeta),
      );
    } else if (isInserting) {
      context.missing(_cidrMeta);
    }
    if (data.containsKey('gateway')) {
      context.handle(
        _gatewayMeta,
        gateway.isAcceptableOrUnknown(data['gateway']!, _gatewayMeta),
      );
    }
    if (data.containsKey('last_scan_at')) {
      context.handle(
        _lastScanAtMeta,
        lastScanAt.isAcceptableOrUnknown(
          data['last_scan_at']!,
          _lastScanAtMeta,
        ),
      );
    }
    if (data.containsKey('ssid')) {
      context.handle(
        _ssidMeta,
        ssid.isAcceptableOrUnknown(data['ssid']!, _ssidMeta),
      );
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('security_checked_at')) {
      context.handle(
        _securityCheckedAtMeta,
        securityCheckedAt.isAcceptableOrUnknown(
          data['security_checked_at']!,
          _securityCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('upnp_enabled')) {
      context.handle(
        _upnpEnabledMeta,
        upnpEnabled.isAcceptableOrUnknown(
          data['upnp_enabled']!,
          _upnpEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Network map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Network(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      cidr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cidr'],
      )!,
      gateway: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gateway'],
      ),
      lastScanAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_scan_at'],
      ),
      ssid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ssid'],
      ),
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      securityCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}security_checked_at'],
      ),
      upnpEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}upnp_enabled'],
      ),
    );
  }

  @override
  $NetworksTable createAlias(String alias) {
    return $NetworksTable(attachedDatabase, alias);
  }
}

class Network extends DataClass implements Insertable<Network> {
  final int id;
  final String key;
  final String cidr;
  final String? gateway;
  final DateTime? lastScanAt;

  /// Last Wi-Fi name seen on this network, so it shows before a scan.
  final String? ssid;

  /// Supabase `networks.id`, set when the person adds a monitoring unit on
  /// this network. Nothing about a network leaves the phone before that.
  final String? remoteId;

  /// When the last complete network check started, and whether the router
  /// answered it as a UPnP gateway.
  final DateTime? securityCheckedAt;
  final bool? upnpEnabled;
  const Network({
    required this.id,
    required this.key,
    required this.cidr,
    this.gateway,
    this.lastScanAt,
    this.ssid,
    this.remoteId,
    this.securityCheckedAt,
    this.upnpEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['cidr'] = Variable<String>(cidr);
    if (!nullToAbsent || gateway != null) {
      map['gateway'] = Variable<String>(gateway);
    }
    if (!nullToAbsent || lastScanAt != null) {
      map['last_scan_at'] = Variable<DateTime>(lastScanAt);
    }
    if (!nullToAbsent || ssid != null) {
      map['ssid'] = Variable<String>(ssid);
    }
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    if (!nullToAbsent || securityCheckedAt != null) {
      map['security_checked_at'] = Variable<DateTime>(securityCheckedAt);
    }
    if (!nullToAbsent || upnpEnabled != null) {
      map['upnp_enabled'] = Variable<bool>(upnpEnabled);
    }
    return map;
  }

  NetworksCompanion toCompanion(bool nullToAbsent) {
    return NetworksCompanion(
      id: Value(id),
      key: Value(key),
      cidr: Value(cidr),
      gateway: gateway == null && nullToAbsent
          ? const Value.absent()
          : Value(gateway),
      lastScanAt: lastScanAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScanAt),
      ssid: ssid == null && nullToAbsent ? const Value.absent() : Value(ssid),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      securityCheckedAt: securityCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(securityCheckedAt),
      upnpEnabled: upnpEnabled == null && nullToAbsent
          ? const Value.absent()
          : Value(upnpEnabled),
    );
  }

  factory Network.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Network(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      cidr: serializer.fromJson<String>(json['cidr']),
      gateway: serializer.fromJson<String?>(json['gateway']),
      lastScanAt: serializer.fromJson<DateTime?>(json['lastScanAt']),
      ssid: serializer.fromJson<String?>(json['ssid']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      securityCheckedAt: serializer.fromJson<DateTime?>(
        json['securityCheckedAt'],
      ),
      upnpEnabled: serializer.fromJson<bool?>(json['upnpEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'cidr': serializer.toJson<String>(cidr),
      'gateway': serializer.toJson<String?>(gateway),
      'lastScanAt': serializer.toJson<DateTime?>(lastScanAt),
      'ssid': serializer.toJson<String?>(ssid),
      'remoteId': serializer.toJson<String?>(remoteId),
      'securityCheckedAt': serializer.toJson<DateTime?>(securityCheckedAt),
      'upnpEnabled': serializer.toJson<bool?>(upnpEnabled),
    };
  }

  Network copyWith({
    int? id,
    String? key,
    String? cidr,
    Value<String?> gateway = const Value.absent(),
    Value<DateTime?> lastScanAt = const Value.absent(),
    Value<String?> ssid = const Value.absent(),
    Value<String?> remoteId = const Value.absent(),
    Value<DateTime?> securityCheckedAt = const Value.absent(),
    Value<bool?> upnpEnabled = const Value.absent(),
  }) => Network(
    id: id ?? this.id,
    key: key ?? this.key,
    cidr: cidr ?? this.cidr,
    gateway: gateway.present ? gateway.value : this.gateway,
    lastScanAt: lastScanAt.present ? lastScanAt.value : this.lastScanAt,
    ssid: ssid.present ? ssid.value : this.ssid,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    securityCheckedAt: securityCheckedAt.present
        ? securityCheckedAt.value
        : this.securityCheckedAt,
    upnpEnabled: upnpEnabled.present ? upnpEnabled.value : this.upnpEnabled,
  );
  Network copyWithCompanion(NetworksCompanion data) {
    return Network(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      cidr: data.cidr.present ? data.cidr.value : this.cidr,
      gateway: data.gateway.present ? data.gateway.value : this.gateway,
      lastScanAt: data.lastScanAt.present
          ? data.lastScanAt.value
          : this.lastScanAt,
      ssid: data.ssid.present ? data.ssid.value : this.ssid,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      securityCheckedAt: data.securityCheckedAt.present
          ? data.securityCheckedAt.value
          : this.securityCheckedAt,
      upnpEnabled: data.upnpEnabled.present
          ? data.upnpEnabled.value
          : this.upnpEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Network(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('cidr: $cidr, ')
          ..write('gateway: $gateway, ')
          ..write('lastScanAt: $lastScanAt, ')
          ..write('ssid: $ssid, ')
          ..write('remoteId: $remoteId, ')
          ..write('securityCheckedAt: $securityCheckedAt, ')
          ..write('upnpEnabled: $upnpEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    key,
    cidr,
    gateway,
    lastScanAt,
    ssid,
    remoteId,
    securityCheckedAt,
    upnpEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Network &&
          other.id == this.id &&
          other.key == this.key &&
          other.cidr == this.cidr &&
          other.gateway == this.gateway &&
          other.lastScanAt == this.lastScanAt &&
          other.ssid == this.ssid &&
          other.remoteId == this.remoteId &&
          other.securityCheckedAt == this.securityCheckedAt &&
          other.upnpEnabled == this.upnpEnabled);
}

class NetworksCompanion extends UpdateCompanion<Network> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> cidr;
  final Value<String?> gateway;
  final Value<DateTime?> lastScanAt;
  final Value<String?> ssid;
  final Value<String?> remoteId;
  final Value<DateTime?> securityCheckedAt;
  final Value<bool?> upnpEnabled;
  const NetworksCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.cidr = const Value.absent(),
    this.gateway = const Value.absent(),
    this.lastScanAt = const Value.absent(),
    this.ssid = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.securityCheckedAt = const Value.absent(),
    this.upnpEnabled = const Value.absent(),
  });
  NetworksCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String cidr,
    this.gateway = const Value.absent(),
    this.lastScanAt = const Value.absent(),
    this.ssid = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.securityCheckedAt = const Value.absent(),
    this.upnpEnabled = const Value.absent(),
  }) : key = Value(key),
       cidr = Value(cidr);
  static Insertable<Network> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? cidr,
    Expression<String>? gateway,
    Expression<DateTime>? lastScanAt,
    Expression<String>? ssid,
    Expression<String>? remoteId,
    Expression<DateTime>? securityCheckedAt,
    Expression<bool>? upnpEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (cidr != null) 'cidr': cidr,
      if (gateway != null) 'gateway': gateway,
      if (lastScanAt != null) 'last_scan_at': lastScanAt,
      if (ssid != null) 'ssid': ssid,
      if (remoteId != null) 'remote_id': remoteId,
      if (securityCheckedAt != null) 'security_checked_at': securityCheckedAt,
      if (upnpEnabled != null) 'upnp_enabled': upnpEnabled,
    });
  }

  NetworksCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? cidr,
    Value<String?>? gateway,
    Value<DateTime?>? lastScanAt,
    Value<String?>? ssid,
    Value<String?>? remoteId,
    Value<DateTime?>? securityCheckedAt,
    Value<bool?>? upnpEnabled,
  }) {
    return NetworksCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      cidr: cidr ?? this.cidr,
      gateway: gateway ?? this.gateway,
      lastScanAt: lastScanAt ?? this.lastScanAt,
      ssid: ssid ?? this.ssid,
      remoteId: remoteId ?? this.remoteId,
      securityCheckedAt: securityCheckedAt ?? this.securityCheckedAt,
      upnpEnabled: upnpEnabled ?? this.upnpEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (cidr.present) {
      map['cidr'] = Variable<String>(cidr.value);
    }
    if (gateway.present) {
      map['gateway'] = Variable<String>(gateway.value);
    }
    if (lastScanAt.present) {
      map['last_scan_at'] = Variable<DateTime>(lastScanAt.value);
    }
    if (ssid.present) {
      map['ssid'] = Variable<String>(ssid.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (securityCheckedAt.present) {
      map['security_checked_at'] = Variable<DateTime>(securityCheckedAt.value);
    }
    if (upnpEnabled.present) {
      map['upnp_enabled'] = Variable<bool>(upnpEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetworksCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('cidr: $cidr, ')
          ..write('gateway: $gateway, ')
          ..write('lastScanAt: $lastScanAt, ')
          ..write('ssid: $ssid, ')
          ..write('remoteId: $remoteId, ')
          ..write('securityCheckedAt: $securityCheckedAt, ')
          ..write('upnpEnabled: $upnpEnabled')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, Device> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _networkIdMeta = const VerificationMeta(
    'networkId',
  );
  @override
  late final GeneratedColumn<int> networkId = GeneratedColumn<int>(
    'network_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES networks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ipMeta = const VerificationMeta('ip');
  @override
  late final GeneratedColumn<String> ip = GeneratedColumn<String>(
    'ip',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _macMeta = const VerificationMeta('mac');
  @override
  late final GeneratedColumn<String> mac = GeneratedColumn<String>(
    'mac',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hostnameMeta = const VerificationMeta(
    'hostname',
  );
  @override
  late final GeneratedColumn<String> hostname = GeneratedColumn<String>(
    'hostname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vendorMeta = const VerificationMeta('vendor');
  @override
  late final GeneratedColumn<String> vendor = GeneratedColumn<String>(
    'vendor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servicesMeta = const VerificationMeta(
    'services',
  );
  @override
  late final GeneratedColumn<String> services = GeneratedColumn<String>(
    'services',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourcesMeta = const VerificationMeta(
    'sources',
  );
  @override
  late final GeneratedColumn<int> sources = GeneratedColumn<int>(
    'sources',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstSeenMeta = const VerificationMeta(
    'firstSeen',
  );
  @override
  late final GeneratedColumn<DateTime> firstSeen = GeneratedColumn<DateTime>(
    'first_seen',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeen = GeneratedColumn<DateTime>(
    'last_seen',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastRttMsMeta = const VerificationMeta(
    'lastRttMs',
  );
  @override
  late final GeneratedColumn<int> lastRttMs = GeneratedColumn<int>(
    'last_rtt_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rttHistoryMeta = const VerificationMeta(
    'rttHistory',
  );
  @override
  late final GeneratedColumn<String> rttHistory = GeneratedColumn<String>(
    'rtt_history',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isKnownMeta = const VerificationMeta(
    'isKnown',
  );
  @override
  late final GeneratedColumn<bool> isKnown = GeneratedColumn<bool>(
    'is_known',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_known" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ttlMeta = const VerificationMeta('ttl');
  @override
  late final GeneratedColumn<int> ttl = GeneratedColumn<int>(
    'ttl',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverMeta = const VerificationMeta('server');
  @override
  late final GeneratedColumn<String> server = GeneratedColumn<String>(
    'server',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _netbiosMeta = const VerificationMeta(
    'netbios',
  );
  @override
  late final GeneratedColumn<String> netbios = GeneratedColumn<String>(
    'netbios',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _txtMeta = const VerificationMeta('txt');
  @override
  late final GeneratedColumn<String> txt = GeneratedColumn<String>(
    'txt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelBrandMeta = const VerificationMeta(
    'labelBrand',
  );
  @override
  late final GeneratedColumn<String> labelBrand = GeneratedColumn<String>(
    'label_brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelModelMeta = const VerificationMeta(
    'labelModel',
  );
  @override
  late final GeneratedColumn<String> labelModel = GeneratedColumn<String>(
    'label_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelOsMeta = const VerificationMeta(
    'labelOs',
  );
  @override
  late final GeneratedColumn<String> labelOs = GeneratedColumn<String>(
    'label_os',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openPortsMeta = const VerificationMeta(
    'openPorts',
  );
  @override
  late final GeneratedColumn<String> openPorts = GeneratedColumn<String>(
    'open_ports',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _httpProbesMeta = const VerificationMeta(
    'httpProbes',
  );
  @override
  late final GeneratedColumn<String> httpProbes = GeneratedColumn<String>(
    'http_probes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _portsScannedAtMeta = const VerificationMeta(
    'portsScannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> portsScannedAt =
      GeneratedColumn<DateTime>(
        'ports_scanned_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    networkId,
    ip,
    mac,
    hostname,
    vendor,
    model,
    services,
    sources,
    firstSeen,
    lastSeen,
    lastRttMs,
    rttHistory,
    customName,
    notes,
    isKnown,
    ttl,
    server,
    netbios,
    txt,
    location,
    labelBrand,
    labelModel,
    labelOs,
    openPorts,
    httpProbes,
    portsScannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Device> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('network_id')) {
      context.handle(
        _networkIdMeta,
        networkId.isAcceptableOrUnknown(data['network_id']!, _networkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_networkIdMeta);
    }
    if (data.containsKey('ip')) {
      context.handle(_ipMeta, ip.isAcceptableOrUnknown(data['ip']!, _ipMeta));
    } else if (isInserting) {
      context.missing(_ipMeta);
    }
    if (data.containsKey('mac')) {
      context.handle(
        _macMeta,
        mac.isAcceptableOrUnknown(data['mac']!, _macMeta),
      );
    }
    if (data.containsKey('hostname')) {
      context.handle(
        _hostnameMeta,
        hostname.isAcceptableOrUnknown(data['hostname']!, _hostnameMeta),
      );
    }
    if (data.containsKey('vendor')) {
      context.handle(
        _vendorMeta,
        vendor.isAcceptableOrUnknown(data['vendor']!, _vendorMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('services')) {
      context.handle(
        _servicesMeta,
        services.isAcceptableOrUnknown(data['services']!, _servicesMeta),
      );
    }
    if (data.containsKey('sources')) {
      context.handle(
        _sourcesMeta,
        sources.isAcceptableOrUnknown(data['sources']!, _sourcesMeta),
      );
    }
    if (data.containsKey('first_seen')) {
      context.handle(
        _firstSeenMeta,
        firstSeen.isAcceptableOrUnknown(data['first_seen']!, _firstSeenMeta),
      );
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    }
    if (data.containsKey('last_rtt_ms')) {
      context.handle(
        _lastRttMsMeta,
        lastRttMs.isAcceptableOrUnknown(data['last_rtt_ms']!, _lastRttMsMeta),
      );
    }
    if (data.containsKey('rtt_history')) {
      context.handle(
        _rttHistoryMeta,
        rttHistory.isAcceptableOrUnknown(data['rtt_history']!, _rttHistoryMeta),
      );
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_known')) {
      context.handle(
        _isKnownMeta,
        isKnown.isAcceptableOrUnknown(data['is_known']!, _isKnownMeta),
      );
    }
    if (data.containsKey('ttl')) {
      context.handle(
        _ttlMeta,
        ttl.isAcceptableOrUnknown(data['ttl']!, _ttlMeta),
      );
    }
    if (data.containsKey('server')) {
      context.handle(
        _serverMeta,
        server.isAcceptableOrUnknown(data['server']!, _serverMeta),
      );
    }
    if (data.containsKey('netbios')) {
      context.handle(
        _netbiosMeta,
        netbios.isAcceptableOrUnknown(data['netbios']!, _netbiosMeta),
      );
    }
    if (data.containsKey('txt')) {
      context.handle(
        _txtMeta,
        txt.isAcceptableOrUnknown(data['txt']!, _txtMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('label_brand')) {
      context.handle(
        _labelBrandMeta,
        labelBrand.isAcceptableOrUnknown(data['label_brand']!, _labelBrandMeta),
      );
    }
    if (data.containsKey('label_model')) {
      context.handle(
        _labelModelMeta,
        labelModel.isAcceptableOrUnknown(data['label_model']!, _labelModelMeta),
      );
    }
    if (data.containsKey('label_os')) {
      context.handle(
        _labelOsMeta,
        labelOs.isAcceptableOrUnknown(data['label_os']!, _labelOsMeta),
      );
    }
    if (data.containsKey('open_ports')) {
      context.handle(
        _openPortsMeta,
        openPorts.isAcceptableOrUnknown(data['open_ports']!, _openPortsMeta),
      );
    }
    if (data.containsKey('http_probes')) {
      context.handle(
        _httpProbesMeta,
        httpProbes.isAcceptableOrUnknown(data['http_probes']!, _httpProbesMeta),
      );
    }
    if (data.containsKey('ports_scanned_at')) {
      context.handle(
        _portsScannedAtMeta,
        portsScannedAt.isAcceptableOrUnknown(
          data['ports_scanned_at']!,
          _portsScannedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {networkId, ip};
  @override
  Device map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Device(
      networkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}network_id'],
      )!,
      ip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ip'],
      )!,
      mac: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mac'],
      ),
      hostname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hostname'],
      ),
      vendor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vendor'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      services: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}services'],
      )!,
      sources: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sources'],
      )!,
      firstSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_seen'],
      ),
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen'],
      ),
      lastRttMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_rtt_ms'],
      ),
      rttHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rtt_history'],
      )!,
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isKnown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_known'],
      )!,
      ttl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ttl'],
      ),
      server: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server'],
      ),
      netbios: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}netbios'],
      ),
      txt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}txt'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      labelBrand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_brand'],
      ),
      labelModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_model'],
      ),
      labelOs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_os'],
      ),
      openPorts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}open_ports'],
      ),
      httpProbes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}http_probes'],
      ),
      portsScannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ports_scanned_at'],
      ),
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class Device extends DataClass implements Insertable<Device> {
  final int networkId;
  final String ip;
  final String? mac;
  final String? hostname;
  final String? vendor;
  final String? model;
  final String services;
  final int sources;
  final DateTime? firstSeen;
  final DateTime? lastSeen;
  final int? lastRttMs;
  final String rttHistory;
  final String? customName;
  final String? notes;

  /// Mirrors Supabase `devices.is_known` for agent-monitored networks.
  final bool isKnown;

  /// Recognition signals: ping reply TTL and SSDP SERVER header.
  final int? ttl;
  final String? server;

  /// Recognition signals from core 0.3: NetBIOS "NAME/WORKGROUP", allow-listed
  /// mDNS TXT pairs as "key=value;key=value", and the UPnP description URL.
  final String? netbios;
  final String? txt;
  final String? location;

  /// What the user says the device is; overrides recognition per field.
  final String? labelBrand;
  final String? labelModel;
  final String? labelOs;

  /// The last network check: open ports as CSV, the web pages on them as
  /// JSON (HttpProbe), and when it ran.
  final String? openPorts;
  final String? httpProbes;
  final DateTime? portsScannedAt;
  const Device({
    required this.networkId,
    required this.ip,
    this.mac,
    this.hostname,
    this.vendor,
    this.model,
    required this.services,
    required this.sources,
    this.firstSeen,
    this.lastSeen,
    this.lastRttMs,
    required this.rttHistory,
    this.customName,
    this.notes,
    required this.isKnown,
    this.ttl,
    this.server,
    this.netbios,
    this.txt,
    this.location,
    this.labelBrand,
    this.labelModel,
    this.labelOs,
    this.openPorts,
    this.httpProbes,
    this.portsScannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['network_id'] = Variable<int>(networkId);
    map['ip'] = Variable<String>(ip);
    if (!nullToAbsent || mac != null) {
      map['mac'] = Variable<String>(mac);
    }
    if (!nullToAbsent || hostname != null) {
      map['hostname'] = Variable<String>(hostname);
    }
    if (!nullToAbsent || vendor != null) {
      map['vendor'] = Variable<String>(vendor);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    map['services'] = Variable<String>(services);
    map['sources'] = Variable<int>(sources);
    if (!nullToAbsent || firstSeen != null) {
      map['first_seen'] = Variable<DateTime>(firstSeen);
    }
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<DateTime>(lastSeen);
    }
    if (!nullToAbsent || lastRttMs != null) {
      map['last_rtt_ms'] = Variable<int>(lastRttMs);
    }
    map['rtt_history'] = Variable<String>(rttHistory);
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_known'] = Variable<bool>(isKnown);
    if (!nullToAbsent || ttl != null) {
      map['ttl'] = Variable<int>(ttl);
    }
    if (!nullToAbsent || server != null) {
      map['server'] = Variable<String>(server);
    }
    if (!nullToAbsent || netbios != null) {
      map['netbios'] = Variable<String>(netbios);
    }
    if (!nullToAbsent || txt != null) {
      map['txt'] = Variable<String>(txt);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || labelBrand != null) {
      map['label_brand'] = Variable<String>(labelBrand);
    }
    if (!nullToAbsent || labelModel != null) {
      map['label_model'] = Variable<String>(labelModel);
    }
    if (!nullToAbsent || labelOs != null) {
      map['label_os'] = Variable<String>(labelOs);
    }
    if (!nullToAbsent || openPorts != null) {
      map['open_ports'] = Variable<String>(openPorts);
    }
    if (!nullToAbsent || httpProbes != null) {
      map['http_probes'] = Variable<String>(httpProbes);
    }
    if (!nullToAbsent || portsScannedAt != null) {
      map['ports_scanned_at'] = Variable<DateTime>(portsScannedAt);
    }
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      networkId: Value(networkId),
      ip: Value(ip),
      mac: mac == null && nullToAbsent ? const Value.absent() : Value(mac),
      hostname: hostname == null && nullToAbsent
          ? const Value.absent()
          : Value(hostname),
      vendor: vendor == null && nullToAbsent
          ? const Value.absent()
          : Value(vendor),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      services: Value(services),
      sources: Value(sources),
      firstSeen: firstSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(firstSeen),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
      lastRttMs: lastRttMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRttMs),
      rttHistory: Value(rttHistory),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isKnown: Value(isKnown),
      ttl: ttl == null && nullToAbsent ? const Value.absent() : Value(ttl),
      server: server == null && nullToAbsent
          ? const Value.absent()
          : Value(server),
      netbios: netbios == null && nullToAbsent
          ? const Value.absent()
          : Value(netbios),
      txt: txt == null && nullToAbsent ? const Value.absent() : Value(txt),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      labelBrand: labelBrand == null && nullToAbsent
          ? const Value.absent()
          : Value(labelBrand),
      labelModel: labelModel == null && nullToAbsent
          ? const Value.absent()
          : Value(labelModel),
      labelOs: labelOs == null && nullToAbsent
          ? const Value.absent()
          : Value(labelOs),
      openPorts: openPorts == null && nullToAbsent
          ? const Value.absent()
          : Value(openPorts),
      httpProbes: httpProbes == null && nullToAbsent
          ? const Value.absent()
          : Value(httpProbes),
      portsScannedAt: portsScannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(portsScannedAt),
    );
  }

  factory Device.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Device(
      networkId: serializer.fromJson<int>(json['networkId']),
      ip: serializer.fromJson<String>(json['ip']),
      mac: serializer.fromJson<String?>(json['mac']),
      hostname: serializer.fromJson<String?>(json['hostname']),
      vendor: serializer.fromJson<String?>(json['vendor']),
      model: serializer.fromJson<String?>(json['model']),
      services: serializer.fromJson<String>(json['services']),
      sources: serializer.fromJson<int>(json['sources']),
      firstSeen: serializer.fromJson<DateTime?>(json['firstSeen']),
      lastSeen: serializer.fromJson<DateTime?>(json['lastSeen']),
      lastRttMs: serializer.fromJson<int?>(json['lastRttMs']),
      rttHistory: serializer.fromJson<String>(json['rttHistory']),
      customName: serializer.fromJson<String?>(json['customName']),
      notes: serializer.fromJson<String?>(json['notes']),
      isKnown: serializer.fromJson<bool>(json['isKnown']),
      ttl: serializer.fromJson<int?>(json['ttl']),
      server: serializer.fromJson<String?>(json['server']),
      netbios: serializer.fromJson<String?>(json['netbios']),
      txt: serializer.fromJson<String?>(json['txt']),
      location: serializer.fromJson<String?>(json['location']),
      labelBrand: serializer.fromJson<String?>(json['labelBrand']),
      labelModel: serializer.fromJson<String?>(json['labelModel']),
      labelOs: serializer.fromJson<String?>(json['labelOs']),
      openPorts: serializer.fromJson<String?>(json['openPorts']),
      httpProbes: serializer.fromJson<String?>(json['httpProbes']),
      portsScannedAt: serializer.fromJson<DateTime?>(json['portsScannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'networkId': serializer.toJson<int>(networkId),
      'ip': serializer.toJson<String>(ip),
      'mac': serializer.toJson<String?>(mac),
      'hostname': serializer.toJson<String?>(hostname),
      'vendor': serializer.toJson<String?>(vendor),
      'model': serializer.toJson<String?>(model),
      'services': serializer.toJson<String>(services),
      'sources': serializer.toJson<int>(sources),
      'firstSeen': serializer.toJson<DateTime?>(firstSeen),
      'lastSeen': serializer.toJson<DateTime?>(lastSeen),
      'lastRttMs': serializer.toJson<int?>(lastRttMs),
      'rttHistory': serializer.toJson<String>(rttHistory),
      'customName': serializer.toJson<String?>(customName),
      'notes': serializer.toJson<String?>(notes),
      'isKnown': serializer.toJson<bool>(isKnown),
      'ttl': serializer.toJson<int?>(ttl),
      'server': serializer.toJson<String?>(server),
      'netbios': serializer.toJson<String?>(netbios),
      'txt': serializer.toJson<String?>(txt),
      'location': serializer.toJson<String?>(location),
      'labelBrand': serializer.toJson<String?>(labelBrand),
      'labelModel': serializer.toJson<String?>(labelModel),
      'labelOs': serializer.toJson<String?>(labelOs),
      'openPorts': serializer.toJson<String?>(openPorts),
      'httpProbes': serializer.toJson<String?>(httpProbes),
      'portsScannedAt': serializer.toJson<DateTime?>(portsScannedAt),
    };
  }

  Device copyWith({
    int? networkId,
    String? ip,
    Value<String?> mac = const Value.absent(),
    Value<String?> hostname = const Value.absent(),
    Value<String?> vendor = const Value.absent(),
    Value<String?> model = const Value.absent(),
    String? services,
    int? sources,
    Value<DateTime?> firstSeen = const Value.absent(),
    Value<DateTime?> lastSeen = const Value.absent(),
    Value<int?> lastRttMs = const Value.absent(),
    String? rttHistory,
    Value<String?> customName = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isKnown,
    Value<int?> ttl = const Value.absent(),
    Value<String?> server = const Value.absent(),
    Value<String?> netbios = const Value.absent(),
    Value<String?> txt = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<String?> labelBrand = const Value.absent(),
    Value<String?> labelModel = const Value.absent(),
    Value<String?> labelOs = const Value.absent(),
    Value<String?> openPorts = const Value.absent(),
    Value<String?> httpProbes = const Value.absent(),
    Value<DateTime?> portsScannedAt = const Value.absent(),
  }) => Device(
    networkId: networkId ?? this.networkId,
    ip: ip ?? this.ip,
    mac: mac.present ? mac.value : this.mac,
    hostname: hostname.present ? hostname.value : this.hostname,
    vendor: vendor.present ? vendor.value : this.vendor,
    model: model.present ? model.value : this.model,
    services: services ?? this.services,
    sources: sources ?? this.sources,
    firstSeen: firstSeen.present ? firstSeen.value : this.firstSeen,
    lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
    lastRttMs: lastRttMs.present ? lastRttMs.value : this.lastRttMs,
    rttHistory: rttHistory ?? this.rttHistory,
    customName: customName.present ? customName.value : this.customName,
    notes: notes.present ? notes.value : this.notes,
    isKnown: isKnown ?? this.isKnown,
    ttl: ttl.present ? ttl.value : this.ttl,
    server: server.present ? server.value : this.server,
    netbios: netbios.present ? netbios.value : this.netbios,
    txt: txt.present ? txt.value : this.txt,
    location: location.present ? location.value : this.location,
    labelBrand: labelBrand.present ? labelBrand.value : this.labelBrand,
    labelModel: labelModel.present ? labelModel.value : this.labelModel,
    labelOs: labelOs.present ? labelOs.value : this.labelOs,
    openPorts: openPorts.present ? openPorts.value : this.openPorts,
    httpProbes: httpProbes.present ? httpProbes.value : this.httpProbes,
    portsScannedAt: portsScannedAt.present
        ? portsScannedAt.value
        : this.portsScannedAt,
  );
  Device copyWithCompanion(DevicesCompanion data) {
    return Device(
      networkId: data.networkId.present ? data.networkId.value : this.networkId,
      ip: data.ip.present ? data.ip.value : this.ip,
      mac: data.mac.present ? data.mac.value : this.mac,
      hostname: data.hostname.present ? data.hostname.value : this.hostname,
      vendor: data.vendor.present ? data.vendor.value : this.vendor,
      model: data.model.present ? data.model.value : this.model,
      services: data.services.present ? data.services.value : this.services,
      sources: data.sources.present ? data.sources.value : this.sources,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      lastRttMs: data.lastRttMs.present ? data.lastRttMs.value : this.lastRttMs,
      rttHistory: data.rttHistory.present
          ? data.rttHistory.value
          : this.rttHistory,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      notes: data.notes.present ? data.notes.value : this.notes,
      isKnown: data.isKnown.present ? data.isKnown.value : this.isKnown,
      ttl: data.ttl.present ? data.ttl.value : this.ttl,
      server: data.server.present ? data.server.value : this.server,
      netbios: data.netbios.present ? data.netbios.value : this.netbios,
      txt: data.txt.present ? data.txt.value : this.txt,
      location: data.location.present ? data.location.value : this.location,
      labelBrand: data.labelBrand.present
          ? data.labelBrand.value
          : this.labelBrand,
      labelModel: data.labelModel.present
          ? data.labelModel.value
          : this.labelModel,
      labelOs: data.labelOs.present ? data.labelOs.value : this.labelOs,
      openPorts: data.openPorts.present ? data.openPorts.value : this.openPorts,
      httpProbes: data.httpProbes.present
          ? data.httpProbes.value
          : this.httpProbes,
      portsScannedAt: data.portsScannedAt.present
          ? data.portsScannedAt.value
          : this.portsScannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Device(')
          ..write('networkId: $networkId, ')
          ..write('ip: $ip, ')
          ..write('mac: $mac, ')
          ..write('hostname: $hostname, ')
          ..write('vendor: $vendor, ')
          ..write('model: $model, ')
          ..write('services: $services, ')
          ..write('sources: $sources, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('lastRttMs: $lastRttMs, ')
          ..write('rttHistory: $rttHistory, ')
          ..write('customName: $customName, ')
          ..write('notes: $notes, ')
          ..write('isKnown: $isKnown, ')
          ..write('ttl: $ttl, ')
          ..write('server: $server, ')
          ..write('netbios: $netbios, ')
          ..write('txt: $txt, ')
          ..write('location: $location, ')
          ..write('labelBrand: $labelBrand, ')
          ..write('labelModel: $labelModel, ')
          ..write('labelOs: $labelOs, ')
          ..write('openPorts: $openPorts, ')
          ..write('httpProbes: $httpProbes, ')
          ..write('portsScannedAt: $portsScannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    networkId,
    ip,
    mac,
    hostname,
    vendor,
    model,
    services,
    sources,
    firstSeen,
    lastSeen,
    lastRttMs,
    rttHistory,
    customName,
    notes,
    isKnown,
    ttl,
    server,
    netbios,
    txt,
    location,
    labelBrand,
    labelModel,
    labelOs,
    openPorts,
    httpProbes,
    portsScannedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Device &&
          other.networkId == this.networkId &&
          other.ip == this.ip &&
          other.mac == this.mac &&
          other.hostname == this.hostname &&
          other.vendor == this.vendor &&
          other.model == this.model &&
          other.services == this.services &&
          other.sources == this.sources &&
          other.firstSeen == this.firstSeen &&
          other.lastSeen == this.lastSeen &&
          other.lastRttMs == this.lastRttMs &&
          other.rttHistory == this.rttHistory &&
          other.customName == this.customName &&
          other.notes == this.notes &&
          other.isKnown == this.isKnown &&
          other.ttl == this.ttl &&
          other.server == this.server &&
          other.netbios == this.netbios &&
          other.txt == this.txt &&
          other.location == this.location &&
          other.labelBrand == this.labelBrand &&
          other.labelModel == this.labelModel &&
          other.labelOs == this.labelOs &&
          other.openPorts == this.openPorts &&
          other.httpProbes == this.httpProbes &&
          other.portsScannedAt == this.portsScannedAt);
}

class DevicesCompanion extends UpdateCompanion<Device> {
  final Value<int> networkId;
  final Value<String> ip;
  final Value<String?> mac;
  final Value<String?> hostname;
  final Value<String?> vendor;
  final Value<String?> model;
  final Value<String> services;
  final Value<int> sources;
  final Value<DateTime?> firstSeen;
  final Value<DateTime?> lastSeen;
  final Value<int?> lastRttMs;
  final Value<String> rttHistory;
  final Value<String?> customName;
  final Value<String?> notes;
  final Value<bool> isKnown;
  final Value<int?> ttl;
  final Value<String?> server;
  final Value<String?> netbios;
  final Value<String?> txt;
  final Value<String?> location;
  final Value<String?> labelBrand;
  final Value<String?> labelModel;
  final Value<String?> labelOs;
  final Value<String?> openPorts;
  final Value<String?> httpProbes;
  final Value<DateTime?> portsScannedAt;
  final Value<int> rowid;
  const DevicesCompanion({
    this.networkId = const Value.absent(),
    this.ip = const Value.absent(),
    this.mac = const Value.absent(),
    this.hostname = const Value.absent(),
    this.vendor = const Value.absent(),
    this.model = const Value.absent(),
    this.services = const Value.absent(),
    this.sources = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.lastRttMs = const Value.absent(),
    this.rttHistory = const Value.absent(),
    this.customName = const Value.absent(),
    this.notes = const Value.absent(),
    this.isKnown = const Value.absent(),
    this.ttl = const Value.absent(),
    this.server = const Value.absent(),
    this.netbios = const Value.absent(),
    this.txt = const Value.absent(),
    this.location = const Value.absent(),
    this.labelBrand = const Value.absent(),
    this.labelModel = const Value.absent(),
    this.labelOs = const Value.absent(),
    this.openPorts = const Value.absent(),
    this.httpProbes = const Value.absent(),
    this.portsScannedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required int networkId,
    required String ip,
    this.mac = const Value.absent(),
    this.hostname = const Value.absent(),
    this.vendor = const Value.absent(),
    this.model = const Value.absent(),
    this.services = const Value.absent(),
    this.sources = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.lastRttMs = const Value.absent(),
    this.rttHistory = const Value.absent(),
    this.customName = const Value.absent(),
    this.notes = const Value.absent(),
    this.isKnown = const Value.absent(),
    this.ttl = const Value.absent(),
    this.server = const Value.absent(),
    this.netbios = const Value.absent(),
    this.txt = const Value.absent(),
    this.location = const Value.absent(),
    this.labelBrand = const Value.absent(),
    this.labelModel = const Value.absent(),
    this.labelOs = const Value.absent(),
    this.openPorts = const Value.absent(),
    this.httpProbes = const Value.absent(),
    this.portsScannedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : networkId = Value(networkId),
       ip = Value(ip);
  static Insertable<Device> custom({
    Expression<int>? networkId,
    Expression<String>? ip,
    Expression<String>? mac,
    Expression<String>? hostname,
    Expression<String>? vendor,
    Expression<String>? model,
    Expression<String>? services,
    Expression<int>? sources,
    Expression<DateTime>? firstSeen,
    Expression<DateTime>? lastSeen,
    Expression<int>? lastRttMs,
    Expression<String>? rttHistory,
    Expression<String>? customName,
    Expression<String>? notes,
    Expression<bool>? isKnown,
    Expression<int>? ttl,
    Expression<String>? server,
    Expression<String>? netbios,
    Expression<String>? txt,
    Expression<String>? location,
    Expression<String>? labelBrand,
    Expression<String>? labelModel,
    Expression<String>? labelOs,
    Expression<String>? openPorts,
    Expression<String>? httpProbes,
    Expression<DateTime>? portsScannedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (networkId != null) 'network_id': networkId,
      if (ip != null) 'ip': ip,
      if (mac != null) 'mac': mac,
      if (hostname != null) 'hostname': hostname,
      if (vendor != null) 'vendor': vendor,
      if (model != null) 'model': model,
      if (services != null) 'services': services,
      if (sources != null) 'sources': sources,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (lastRttMs != null) 'last_rtt_ms': lastRttMs,
      if (rttHistory != null) 'rtt_history': rttHistory,
      if (customName != null) 'custom_name': customName,
      if (notes != null) 'notes': notes,
      if (isKnown != null) 'is_known': isKnown,
      if (ttl != null) 'ttl': ttl,
      if (server != null) 'server': server,
      if (netbios != null) 'netbios': netbios,
      if (txt != null) 'txt': txt,
      if (location != null) 'location': location,
      if (labelBrand != null) 'label_brand': labelBrand,
      if (labelModel != null) 'label_model': labelModel,
      if (labelOs != null) 'label_os': labelOs,
      if (openPorts != null) 'open_ports': openPorts,
      if (httpProbes != null) 'http_probes': httpProbes,
      if (portsScannedAt != null) 'ports_scanned_at': portsScannedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<int>? networkId,
    Value<String>? ip,
    Value<String?>? mac,
    Value<String?>? hostname,
    Value<String?>? vendor,
    Value<String?>? model,
    Value<String>? services,
    Value<int>? sources,
    Value<DateTime?>? firstSeen,
    Value<DateTime?>? lastSeen,
    Value<int?>? lastRttMs,
    Value<String>? rttHistory,
    Value<String?>? customName,
    Value<String?>? notes,
    Value<bool>? isKnown,
    Value<int?>? ttl,
    Value<String?>? server,
    Value<String?>? netbios,
    Value<String?>? txt,
    Value<String?>? location,
    Value<String?>? labelBrand,
    Value<String?>? labelModel,
    Value<String?>? labelOs,
    Value<String?>? openPorts,
    Value<String?>? httpProbes,
    Value<DateTime?>? portsScannedAt,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      networkId: networkId ?? this.networkId,
      ip: ip ?? this.ip,
      mac: mac ?? this.mac,
      hostname: hostname ?? this.hostname,
      vendor: vendor ?? this.vendor,
      model: model ?? this.model,
      services: services ?? this.services,
      sources: sources ?? this.sources,
      firstSeen: firstSeen ?? this.firstSeen,
      lastSeen: lastSeen ?? this.lastSeen,
      lastRttMs: lastRttMs ?? this.lastRttMs,
      rttHistory: rttHistory ?? this.rttHistory,
      customName: customName ?? this.customName,
      notes: notes ?? this.notes,
      isKnown: isKnown ?? this.isKnown,
      ttl: ttl ?? this.ttl,
      server: server ?? this.server,
      netbios: netbios ?? this.netbios,
      txt: txt ?? this.txt,
      location: location ?? this.location,
      labelBrand: labelBrand ?? this.labelBrand,
      labelModel: labelModel ?? this.labelModel,
      labelOs: labelOs ?? this.labelOs,
      openPorts: openPorts ?? this.openPorts,
      httpProbes: httpProbes ?? this.httpProbes,
      portsScannedAt: portsScannedAt ?? this.portsScannedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (networkId.present) {
      map['network_id'] = Variable<int>(networkId.value);
    }
    if (ip.present) {
      map['ip'] = Variable<String>(ip.value);
    }
    if (mac.present) {
      map['mac'] = Variable<String>(mac.value);
    }
    if (hostname.present) {
      map['hostname'] = Variable<String>(hostname.value);
    }
    if (vendor.present) {
      map['vendor'] = Variable<String>(vendor.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (services.present) {
      map['services'] = Variable<String>(services.value);
    }
    if (sources.present) {
      map['sources'] = Variable<int>(sources.value);
    }
    if (firstSeen.present) {
      map['first_seen'] = Variable<DateTime>(firstSeen.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<DateTime>(lastSeen.value);
    }
    if (lastRttMs.present) {
      map['last_rtt_ms'] = Variable<int>(lastRttMs.value);
    }
    if (rttHistory.present) {
      map['rtt_history'] = Variable<String>(rttHistory.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isKnown.present) {
      map['is_known'] = Variable<bool>(isKnown.value);
    }
    if (ttl.present) {
      map['ttl'] = Variable<int>(ttl.value);
    }
    if (server.present) {
      map['server'] = Variable<String>(server.value);
    }
    if (netbios.present) {
      map['netbios'] = Variable<String>(netbios.value);
    }
    if (txt.present) {
      map['txt'] = Variable<String>(txt.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (labelBrand.present) {
      map['label_brand'] = Variable<String>(labelBrand.value);
    }
    if (labelModel.present) {
      map['label_model'] = Variable<String>(labelModel.value);
    }
    if (labelOs.present) {
      map['label_os'] = Variable<String>(labelOs.value);
    }
    if (openPorts.present) {
      map['open_ports'] = Variable<String>(openPorts.value);
    }
    if (httpProbes.present) {
      map['http_probes'] = Variable<String>(httpProbes.value);
    }
    if (portsScannedAt.present) {
      map['ports_scanned_at'] = Variable<DateTime>(portsScannedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('networkId: $networkId, ')
          ..write('ip: $ip, ')
          ..write('mac: $mac, ')
          ..write('hostname: $hostname, ')
          ..write('vendor: $vendor, ')
          ..write('model: $model, ')
          ..write('services: $services, ')
          ..write('sources: $sources, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('lastRttMs: $lastRttMs, ')
          ..write('rttHistory: $rttHistory, ')
          ..write('customName: $customName, ')
          ..write('notes: $notes, ')
          ..write('isKnown: $isKnown, ')
          ..write('ttl: $ttl, ')
          ..write('server: $server, ')
          ..write('netbios: $netbios, ')
          ..write('txt: $txt, ')
          ..write('location: $location, ')
          ..write('labelBrand: $labelBrand, ')
          ..write('labelModel: $labelModel, ')
          ..write('labelOs: $labelOs, ')
          ..write('openPorts: $openPorts, ')
          ..write('httpProbes: $httpProbes, ')
          ..write('portsScannedAt: $portsScannedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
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
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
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

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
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
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnedLabelsTable extends LearnedLabels
    with TableInfo<$LearnedLabelsTable, LearnedLabel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnedLabelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _osMeta = const VerificationMeta('os');
  @override
  late final GeneratedColumn<String> os = GeneratedColumn<String>(
    'os',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _learnedAtMeta = const VerificationMeta(
    'learnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> learnedAt = GeneratedColumn<DateTime>(
    'learned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fingerprint,
    brand,
    model,
    os,
    learnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learned_labels';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnedLabel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('os')) {
      context.handle(_osMeta, os.isAcceptableOrUnknown(data['os']!, _osMeta));
    }
    if (data.containsKey('learned_at')) {
      context.handle(
        _learnedAtMeta,
        learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_learnedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fingerprint};
  @override
  LearnedLabel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnedLabel(
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      os: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}os'],
      ),
      learnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}learned_at'],
      )!,
    );
  }

  @override
  $LearnedLabelsTable createAlias(String alias) {
    return $LearnedLabelsTable(attachedDatabase, alias);
  }
}

class LearnedLabel extends DataClass implements Insertable<LearnedLabel> {
  final String fingerprint;
  final String? brand;
  final String? model;
  final String? os;
  final DateTime learnedAt;
  const LearnedLabel({
    required this.fingerprint,
    this.brand,
    this.model,
    this.os,
    required this.learnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['fingerprint'] = Variable<String>(fingerprint);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || os != null) {
      map['os'] = Variable<String>(os);
    }
    map['learned_at'] = Variable<DateTime>(learnedAt);
    return map;
  }

  LearnedLabelsCompanion toCompanion(bool nullToAbsent) {
    return LearnedLabelsCompanion(
      fingerprint: Value(fingerprint),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      os: os == null && nullToAbsent ? const Value.absent() : Value(os),
      learnedAt: Value(learnedAt),
    );
  }

  factory LearnedLabel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnedLabel(
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      brand: serializer.fromJson<String?>(json['brand']),
      model: serializer.fromJson<String?>(json['model']),
      os: serializer.fromJson<String?>(json['os']),
      learnedAt: serializer.fromJson<DateTime>(json['learnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fingerprint': serializer.toJson<String>(fingerprint),
      'brand': serializer.toJson<String?>(brand),
      'model': serializer.toJson<String?>(model),
      'os': serializer.toJson<String?>(os),
      'learnedAt': serializer.toJson<DateTime>(learnedAt),
    };
  }

  LearnedLabel copyWith({
    String? fingerprint,
    Value<String?> brand = const Value.absent(),
    Value<String?> model = const Value.absent(),
    Value<String?> os = const Value.absent(),
    DateTime? learnedAt,
  }) => LearnedLabel(
    fingerprint: fingerprint ?? this.fingerprint,
    brand: brand.present ? brand.value : this.brand,
    model: model.present ? model.value : this.model,
    os: os.present ? os.value : this.os,
    learnedAt: learnedAt ?? this.learnedAt,
  );
  LearnedLabel copyWithCompanion(LearnedLabelsCompanion data) {
    return LearnedLabel(
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      os: data.os.present ? data.os.value : this.os,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnedLabel(')
          ..write('fingerprint: $fingerprint, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('os: $os, ')
          ..write('learnedAt: $learnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(fingerprint, brand, model, os, learnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnedLabel &&
          other.fingerprint == this.fingerprint &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.os == this.os &&
          other.learnedAt == this.learnedAt);
}

class LearnedLabelsCompanion extends UpdateCompanion<LearnedLabel> {
  final Value<String> fingerprint;
  final Value<String?> brand;
  final Value<String?> model;
  final Value<String?> os;
  final Value<DateTime> learnedAt;
  final Value<int> rowid;
  const LearnedLabelsCompanion({
    this.fingerprint = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.os = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnedLabelsCompanion.insert({
    required String fingerprint,
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.os = const Value.absent(),
    required DateTime learnedAt,
    this.rowid = const Value.absent(),
  }) : fingerprint = Value(fingerprint),
       learnedAt = Value(learnedAt);
  static Insertable<LearnedLabel> custom({
    Expression<String>? fingerprint,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<String>? os,
    Expression<DateTime>? learnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (os != null) 'os': os,
      if (learnedAt != null) 'learned_at': learnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnedLabelsCompanion copyWith({
    Value<String>? fingerprint,
    Value<String?>? brand,
    Value<String?>? model,
    Value<String?>? os,
    Value<DateTime>? learnedAt,
    Value<int>? rowid,
  }) {
    return LearnedLabelsCompanion(
      fingerprint: fingerprint ?? this.fingerprint,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      os: os ?? this.os,
      learnedAt: learnedAt ?? this.learnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (os.present) {
      map['os'] = Variable<String>(os.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<DateTime>(learnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnedLabelsCompanion(')
          ..write('fingerprint: $fingerprint, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('os: $os, ')
          ..write('learnedAt: $learnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommunityLabelsTable extends CommunityLabels
    with TableInfo<$CommunityLabelsTable, CommunityLabel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommunityLabelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _osMeta = const VerificationMeta('os');
  @override
  late final GeneratedColumn<String> os = GeneratedColumn<String>(
    'os',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fingerprint,
    brand,
    model,
    os,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'community_labels';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommunityLabel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('os')) {
      context.handle(_osMeta, os.isAcceptableOrUnknown(data['os']!, _osMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fingerprint};
  @override
  CommunityLabel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommunityLabel(
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      os: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}os'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CommunityLabelsTable createAlias(String alias) {
    return $CommunityLabelsTable(attachedDatabase, alias);
  }
}

class CommunityLabel extends DataClass implements Insertable<CommunityLabel> {
  final String fingerprint;
  final String? brand;
  final String? model;
  final String? os;
  final DateTime fetchedAt;
  const CommunityLabel({
    required this.fingerprint,
    this.brand,
    this.model,
    this.os,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['fingerprint'] = Variable<String>(fingerprint);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || os != null) {
      map['os'] = Variable<String>(os);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CommunityLabelsCompanion toCompanion(bool nullToAbsent) {
    return CommunityLabelsCompanion(
      fingerprint: Value(fingerprint),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      os: os == null && nullToAbsent ? const Value.absent() : Value(os),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CommunityLabel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommunityLabel(
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      brand: serializer.fromJson<String?>(json['brand']),
      model: serializer.fromJson<String?>(json['model']),
      os: serializer.fromJson<String?>(json['os']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fingerprint': serializer.toJson<String>(fingerprint),
      'brand': serializer.toJson<String?>(brand),
      'model': serializer.toJson<String?>(model),
      'os': serializer.toJson<String?>(os),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CommunityLabel copyWith({
    String? fingerprint,
    Value<String?> brand = const Value.absent(),
    Value<String?> model = const Value.absent(),
    Value<String?> os = const Value.absent(),
    DateTime? fetchedAt,
  }) => CommunityLabel(
    fingerprint: fingerprint ?? this.fingerprint,
    brand: brand.present ? brand.value : this.brand,
    model: model.present ? model.value : this.model,
    os: os.present ? os.value : this.os,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CommunityLabel copyWithCompanion(CommunityLabelsCompanion data) {
    return CommunityLabel(
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      os: data.os.present ? data.os.value : this.os,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommunityLabel(')
          ..write('fingerprint: $fingerprint, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('os: $os, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(fingerprint, brand, model, os, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommunityLabel &&
          other.fingerprint == this.fingerprint &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.os == this.os &&
          other.fetchedAt == this.fetchedAt);
}

class CommunityLabelsCompanion extends UpdateCompanion<CommunityLabel> {
  final Value<String> fingerprint;
  final Value<String?> brand;
  final Value<String?> model;
  final Value<String?> os;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CommunityLabelsCompanion({
    this.fingerprint = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.os = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommunityLabelsCompanion.insert({
    required String fingerprint,
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.os = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : fingerprint = Value(fingerprint),
       fetchedAt = Value(fetchedAt);
  static Insertable<CommunityLabel> custom({
    Expression<String>? fingerprint,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<String>? os,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (os != null) 'os': os,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommunityLabelsCompanion copyWith({
    Value<String>? fingerprint,
    Value<String?>? brand,
    Value<String?>? model,
    Value<String?>? os,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CommunityLabelsCompanion(
      fingerprint: fingerprint ?? this.fingerprint,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      os: os ?? this.os,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (os.present) {
      map['os'] = Variable<String>(os.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommunityLabelsCompanion(')
          ..write('fingerprint: $fingerprint, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('os: $os, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UpnpMappingsTable extends UpnpMappings
    with TableInfo<$UpnpMappingsTable, UpnpMapping> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UpnpMappingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _networkIdMeta = const VerificationMeta(
    'networkId',
  );
  @override
  late final GeneratedColumn<int> networkId = GeneratedColumn<int>(
    'network_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES networks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalPortMeta = const VerificationMeta(
    'externalPort',
  );
  @override
  late final GeneratedColumn<int> externalPort = GeneratedColumn<int>(
    'external_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _internalClientMeta = const VerificationMeta(
    'internalClient',
  );
  @override
  late final GeneratedColumn<String> internalClient = GeneratedColumn<String>(
    'internal_client',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _internalPortMeta = const VerificationMeta(
    'internalPort',
  );
  @override
  late final GeneratedColumn<int> internalPort = GeneratedColumn<int>(
    'internal_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _leaseDurationMeta = const VerificationMeta(
    'leaseDuration',
  );
  @override
  late final GeneratedColumn<int> leaseDuration = GeneratedColumn<int>(
    'lease_duration',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    networkId,
    protocol,
    externalPort,
    internalClient,
    internalPort,
    description,
    enabled,
    leaseDuration,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'upnp_mappings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UpnpMapping> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('network_id')) {
      context.handle(
        _networkIdMeta,
        networkId.isAcceptableOrUnknown(data['network_id']!, _networkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_networkIdMeta);
    }
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    } else if (isInserting) {
      context.missing(_protocolMeta);
    }
    if (data.containsKey('external_port')) {
      context.handle(
        _externalPortMeta,
        externalPort.isAcceptableOrUnknown(
          data['external_port']!,
          _externalPortMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_externalPortMeta);
    }
    if (data.containsKey('internal_client')) {
      context.handle(
        _internalClientMeta,
        internalClient.isAcceptableOrUnknown(
          data['internal_client']!,
          _internalClientMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_internalClientMeta);
    }
    if (data.containsKey('internal_port')) {
      context.handle(
        _internalPortMeta,
        internalPort.isAcceptableOrUnknown(
          data['internal_port']!,
          _internalPortMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_internalPortMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('lease_duration')) {
      context.handle(
        _leaseDurationMeta,
        leaseDuration.isAcceptableOrUnknown(
          data['lease_duration']!,
          _leaseDurationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_leaseDurationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {networkId, protocol, externalPort};
  @override
  UpnpMapping map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UpnpMapping(
      networkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}network_id'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      )!,
      externalPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}external_port'],
      )!,
      internalClient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}internal_client'],
      )!,
      internalPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}internal_port'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      leaseDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lease_duration'],
      )!,
    );
  }

  @override
  $UpnpMappingsTable createAlias(String alias) {
    return $UpnpMappingsTable(attachedDatabase, alias);
  }
}

class UpnpMapping extends DataClass implements Insertable<UpnpMapping> {
  final int networkId;
  final String protocol;
  final int externalPort;
  final String internalClient;
  final int internalPort;
  final String description;
  final bool enabled;
  final int leaseDuration;
  const UpnpMapping({
    required this.networkId,
    required this.protocol,
    required this.externalPort,
    required this.internalClient,
    required this.internalPort,
    required this.description,
    required this.enabled,
    required this.leaseDuration,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['network_id'] = Variable<int>(networkId);
    map['protocol'] = Variable<String>(protocol);
    map['external_port'] = Variable<int>(externalPort);
    map['internal_client'] = Variable<String>(internalClient);
    map['internal_port'] = Variable<int>(internalPort);
    map['description'] = Variable<String>(description);
    map['enabled'] = Variable<bool>(enabled);
    map['lease_duration'] = Variable<int>(leaseDuration);
    return map;
  }

  UpnpMappingsCompanion toCompanion(bool nullToAbsent) {
    return UpnpMappingsCompanion(
      networkId: Value(networkId),
      protocol: Value(protocol),
      externalPort: Value(externalPort),
      internalClient: Value(internalClient),
      internalPort: Value(internalPort),
      description: Value(description),
      enabled: Value(enabled),
      leaseDuration: Value(leaseDuration),
    );
  }

  factory UpnpMapping.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UpnpMapping(
      networkId: serializer.fromJson<int>(json['networkId']),
      protocol: serializer.fromJson<String>(json['protocol']),
      externalPort: serializer.fromJson<int>(json['externalPort']),
      internalClient: serializer.fromJson<String>(json['internalClient']),
      internalPort: serializer.fromJson<int>(json['internalPort']),
      description: serializer.fromJson<String>(json['description']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      leaseDuration: serializer.fromJson<int>(json['leaseDuration']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'networkId': serializer.toJson<int>(networkId),
      'protocol': serializer.toJson<String>(protocol),
      'externalPort': serializer.toJson<int>(externalPort),
      'internalClient': serializer.toJson<String>(internalClient),
      'internalPort': serializer.toJson<int>(internalPort),
      'description': serializer.toJson<String>(description),
      'enabled': serializer.toJson<bool>(enabled),
      'leaseDuration': serializer.toJson<int>(leaseDuration),
    };
  }

  UpnpMapping copyWith({
    int? networkId,
    String? protocol,
    int? externalPort,
    String? internalClient,
    int? internalPort,
    String? description,
    bool? enabled,
    int? leaseDuration,
  }) => UpnpMapping(
    networkId: networkId ?? this.networkId,
    protocol: protocol ?? this.protocol,
    externalPort: externalPort ?? this.externalPort,
    internalClient: internalClient ?? this.internalClient,
    internalPort: internalPort ?? this.internalPort,
    description: description ?? this.description,
    enabled: enabled ?? this.enabled,
    leaseDuration: leaseDuration ?? this.leaseDuration,
  );
  UpnpMapping copyWithCompanion(UpnpMappingsCompanion data) {
    return UpnpMapping(
      networkId: data.networkId.present ? data.networkId.value : this.networkId,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      externalPort: data.externalPort.present
          ? data.externalPort.value
          : this.externalPort,
      internalClient: data.internalClient.present
          ? data.internalClient.value
          : this.internalClient,
      internalPort: data.internalPort.present
          ? data.internalPort.value
          : this.internalPort,
      description: data.description.present
          ? data.description.value
          : this.description,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      leaseDuration: data.leaseDuration.present
          ? data.leaseDuration.value
          : this.leaseDuration,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UpnpMapping(')
          ..write('networkId: $networkId, ')
          ..write('protocol: $protocol, ')
          ..write('externalPort: $externalPort, ')
          ..write('internalClient: $internalClient, ')
          ..write('internalPort: $internalPort, ')
          ..write('description: $description, ')
          ..write('enabled: $enabled, ')
          ..write('leaseDuration: $leaseDuration')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    networkId,
    protocol,
    externalPort,
    internalClient,
    internalPort,
    description,
    enabled,
    leaseDuration,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpnpMapping &&
          other.networkId == this.networkId &&
          other.protocol == this.protocol &&
          other.externalPort == this.externalPort &&
          other.internalClient == this.internalClient &&
          other.internalPort == this.internalPort &&
          other.description == this.description &&
          other.enabled == this.enabled &&
          other.leaseDuration == this.leaseDuration);
}

class UpnpMappingsCompanion extends UpdateCompanion<UpnpMapping> {
  final Value<int> networkId;
  final Value<String> protocol;
  final Value<int> externalPort;
  final Value<String> internalClient;
  final Value<int> internalPort;
  final Value<String> description;
  final Value<bool> enabled;
  final Value<int> leaseDuration;
  final Value<int> rowid;
  const UpnpMappingsCompanion({
    this.networkId = const Value.absent(),
    this.protocol = const Value.absent(),
    this.externalPort = const Value.absent(),
    this.internalClient = const Value.absent(),
    this.internalPort = const Value.absent(),
    this.description = const Value.absent(),
    this.enabled = const Value.absent(),
    this.leaseDuration = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UpnpMappingsCompanion.insert({
    required int networkId,
    required String protocol,
    required int externalPort,
    required String internalClient,
    required int internalPort,
    required String description,
    required bool enabled,
    required int leaseDuration,
    this.rowid = const Value.absent(),
  }) : networkId = Value(networkId),
       protocol = Value(protocol),
       externalPort = Value(externalPort),
       internalClient = Value(internalClient),
       internalPort = Value(internalPort),
       description = Value(description),
       enabled = Value(enabled),
       leaseDuration = Value(leaseDuration);
  static Insertable<UpnpMapping> custom({
    Expression<int>? networkId,
    Expression<String>? protocol,
    Expression<int>? externalPort,
    Expression<String>? internalClient,
    Expression<int>? internalPort,
    Expression<String>? description,
    Expression<bool>? enabled,
    Expression<int>? leaseDuration,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (networkId != null) 'network_id': networkId,
      if (protocol != null) 'protocol': protocol,
      if (externalPort != null) 'external_port': externalPort,
      if (internalClient != null) 'internal_client': internalClient,
      if (internalPort != null) 'internal_port': internalPort,
      if (description != null) 'description': description,
      if (enabled != null) 'enabled': enabled,
      if (leaseDuration != null) 'lease_duration': leaseDuration,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UpnpMappingsCompanion copyWith({
    Value<int>? networkId,
    Value<String>? protocol,
    Value<int>? externalPort,
    Value<String>? internalClient,
    Value<int>? internalPort,
    Value<String>? description,
    Value<bool>? enabled,
    Value<int>? leaseDuration,
    Value<int>? rowid,
  }) {
    return UpnpMappingsCompanion(
      networkId: networkId ?? this.networkId,
      protocol: protocol ?? this.protocol,
      externalPort: externalPort ?? this.externalPort,
      internalClient: internalClient ?? this.internalClient,
      internalPort: internalPort ?? this.internalPort,
      description: description ?? this.description,
      enabled: enabled ?? this.enabled,
      leaseDuration: leaseDuration ?? this.leaseDuration,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (networkId.present) {
      map['network_id'] = Variable<int>(networkId.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (externalPort.present) {
      map['external_port'] = Variable<int>(externalPort.value);
    }
    if (internalClient.present) {
      map['internal_client'] = Variable<String>(internalClient.value);
    }
    if (internalPort.present) {
      map['internal_port'] = Variable<int>(internalPort.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (leaseDuration.present) {
      map['lease_duration'] = Variable<int>(leaseDuration.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UpnpMappingsCompanion(')
          ..write('networkId: $networkId, ')
          ..write('protocol: $protocol, ')
          ..write('externalPort: $externalPort, ')
          ..write('internalClient: $internalClient, ')
          ..write('internalPort: $internalPort, ')
          ..write('description: $description, ')
          ..write('enabled: $enabled, ')
          ..write('leaseDuration: $leaseDuration, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DismissedFindingsTable extends DismissedFindings
    with TableInfo<$DismissedFindingsTable, DismissedFinding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DismissedFindingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _networkIdMeta = const VerificationMeta(
    'networkId',
  );
  @override
  late final GeneratedColumn<int> networkId = GeneratedColumn<int>(
    'network_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES networks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _findingKeyMeta = const VerificationMeta(
    'findingKey',
  );
  @override
  late final GeneratedColumn<String> findingKey = GeneratedColumn<String>(
    'finding_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _factsMeta = const VerificationMeta('facts');
  @override
  late final GeneratedColumn<String> facts = GeneratedColumn<String>(
    'facts',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dismissedAtMeta = const VerificationMeta(
    'dismissedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dismissedAt = GeneratedColumn<DateTime>(
    'dismissed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    networkId,
    findingKey,
    facts,
    dismissedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dismissed_findings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DismissedFinding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('network_id')) {
      context.handle(
        _networkIdMeta,
        networkId.isAcceptableOrUnknown(data['network_id']!, _networkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_networkIdMeta);
    }
    if (data.containsKey('finding_key')) {
      context.handle(
        _findingKeyMeta,
        findingKey.isAcceptableOrUnknown(data['finding_key']!, _findingKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_findingKeyMeta);
    }
    if (data.containsKey('facts')) {
      context.handle(
        _factsMeta,
        facts.isAcceptableOrUnknown(data['facts']!, _factsMeta),
      );
    } else if (isInserting) {
      context.missing(_factsMeta);
    }
    if (data.containsKey('dismissed_at')) {
      context.handle(
        _dismissedAtMeta,
        dismissedAt.isAcceptableOrUnknown(
          data['dismissed_at']!,
          _dismissedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dismissedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {networkId, findingKey};
  @override
  DismissedFinding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DismissedFinding(
      networkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}network_id'],
      )!,
      findingKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finding_key'],
      )!,
      facts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}facts'],
      )!,
      dismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dismissed_at'],
      )!,
    );
  }

  @override
  $DismissedFindingsTable createAlias(String alias) {
    return $DismissedFindingsTable(attachedDatabase, alias);
  }
}

class DismissedFinding extends DataClass
    implements Insertable<DismissedFinding> {
  final int networkId;
  final String findingKey;
  final String facts;
  final DateTime dismissedAt;
  const DismissedFinding({
    required this.networkId,
    required this.findingKey,
    required this.facts,
    required this.dismissedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['network_id'] = Variable<int>(networkId);
    map['finding_key'] = Variable<String>(findingKey);
    map['facts'] = Variable<String>(facts);
    map['dismissed_at'] = Variable<DateTime>(dismissedAt);
    return map;
  }

  DismissedFindingsCompanion toCompanion(bool nullToAbsent) {
    return DismissedFindingsCompanion(
      networkId: Value(networkId),
      findingKey: Value(findingKey),
      facts: Value(facts),
      dismissedAt: Value(dismissedAt),
    );
  }

  factory DismissedFinding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DismissedFinding(
      networkId: serializer.fromJson<int>(json['networkId']),
      findingKey: serializer.fromJson<String>(json['findingKey']),
      facts: serializer.fromJson<String>(json['facts']),
      dismissedAt: serializer.fromJson<DateTime>(json['dismissedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'networkId': serializer.toJson<int>(networkId),
      'findingKey': serializer.toJson<String>(findingKey),
      'facts': serializer.toJson<String>(facts),
      'dismissedAt': serializer.toJson<DateTime>(dismissedAt),
    };
  }

  DismissedFinding copyWith({
    int? networkId,
    String? findingKey,
    String? facts,
    DateTime? dismissedAt,
  }) => DismissedFinding(
    networkId: networkId ?? this.networkId,
    findingKey: findingKey ?? this.findingKey,
    facts: facts ?? this.facts,
    dismissedAt: dismissedAt ?? this.dismissedAt,
  );
  DismissedFinding copyWithCompanion(DismissedFindingsCompanion data) {
    return DismissedFinding(
      networkId: data.networkId.present ? data.networkId.value : this.networkId,
      findingKey: data.findingKey.present
          ? data.findingKey.value
          : this.findingKey,
      facts: data.facts.present ? data.facts.value : this.facts,
      dismissedAt: data.dismissedAt.present
          ? data.dismissedAt.value
          : this.dismissedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DismissedFinding(')
          ..write('networkId: $networkId, ')
          ..write('findingKey: $findingKey, ')
          ..write('facts: $facts, ')
          ..write('dismissedAt: $dismissedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(networkId, findingKey, facts, dismissedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DismissedFinding &&
          other.networkId == this.networkId &&
          other.findingKey == this.findingKey &&
          other.facts == this.facts &&
          other.dismissedAt == this.dismissedAt);
}

class DismissedFindingsCompanion extends UpdateCompanion<DismissedFinding> {
  final Value<int> networkId;
  final Value<String> findingKey;
  final Value<String> facts;
  final Value<DateTime> dismissedAt;
  final Value<int> rowid;
  const DismissedFindingsCompanion({
    this.networkId = const Value.absent(),
    this.findingKey = const Value.absent(),
    this.facts = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DismissedFindingsCompanion.insert({
    required int networkId,
    required String findingKey,
    required String facts,
    required DateTime dismissedAt,
    this.rowid = const Value.absent(),
  }) : networkId = Value(networkId),
       findingKey = Value(findingKey),
       facts = Value(facts),
       dismissedAt = Value(dismissedAt);
  static Insertable<DismissedFinding> custom({
    Expression<int>? networkId,
    Expression<String>? findingKey,
    Expression<String>? facts,
    Expression<DateTime>? dismissedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (networkId != null) 'network_id': networkId,
      if (findingKey != null) 'finding_key': findingKey,
      if (facts != null) 'facts': facts,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DismissedFindingsCompanion copyWith({
    Value<int>? networkId,
    Value<String>? findingKey,
    Value<String>? facts,
    Value<DateTime>? dismissedAt,
    Value<int>? rowid,
  }) {
    return DismissedFindingsCompanion(
      networkId: networkId ?? this.networkId,
      findingKey: findingKey ?? this.findingKey,
      facts: facts ?? this.facts,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (networkId.present) {
      map['network_id'] = Variable<int>(networkId.value);
    }
    if (findingKey.present) {
      map['finding_key'] = Variable<String>(findingKey.value);
    }
    if (facts.present) {
      map['facts'] = Variable<String>(facts.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DismissedFindingsCompanion(')
          ..write('networkId: $networkId, ')
          ..write('findingKey: $findingKey, ')
          ..write('facts: $facts, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalStore extends GeneratedDatabase {
  _$LocalStore(QueryExecutor e) : super(e);
  $LocalStoreManager get managers => $LocalStoreManager(this);
  late final $NetworksTable networks = $NetworksTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $LearnedLabelsTable learnedLabels = $LearnedLabelsTable(this);
  late final $CommunityLabelsTable communityLabels = $CommunityLabelsTable(
    this,
  );
  late final $UpnpMappingsTable upnpMappings = $UpnpMappingsTable(this);
  late final $DismissedFindingsTable dismissedFindings =
      $DismissedFindingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    networks,
    devices,
    settings,
    learnedLabels,
    communityLabels,
    upnpMappings,
    dismissedFindings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'networks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('devices', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'networks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('upnp_mappings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'networks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dismissed_findings', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$NetworksTableCreateCompanionBuilder =
    NetworksCompanion Function({
      Value<int> id,
      required String key,
      required String cidr,
      Value<String?> gateway,
      Value<DateTime?> lastScanAt,
      Value<String?> ssid,
      Value<String?> remoteId,
      Value<DateTime?> securityCheckedAt,
      Value<bool?> upnpEnabled,
    });
typedef $$NetworksTableUpdateCompanionBuilder =
    NetworksCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> cidr,
      Value<String?> gateway,
      Value<DateTime?> lastScanAt,
      Value<String?> ssid,
      Value<String?> remoteId,
      Value<DateTime?> securityCheckedAt,
      Value<bool?> upnpEnabled,
    });

final class $$NetworksTableReferences
    extends BaseReferences<_$LocalStore, $NetworksTable, Network> {
  $$NetworksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DevicesTable, List<Device>> _devicesRefsTable(
    _$LocalStore db,
  ) => MultiTypedResultKey.fromTable(
    db.devices,
    aliasName: 'networks__id__devices__network_id',
  );

  $$DevicesTableProcessedTableManager get devicesRefs {
    final manager = $$DevicesTableTableManager(
      $_db,
      $_db.devices,
    ).filter((f) => f.networkId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_devicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UpnpMappingsTable, List<UpnpMapping>>
  _upnpMappingsRefsTable(_$LocalStore db) => MultiTypedResultKey.fromTable(
    db.upnpMappings,
    aliasName: 'networks__id__upnp_mappings__network_id',
  );

  $$UpnpMappingsTableProcessedTableManager get upnpMappingsRefs {
    final manager = $$UpnpMappingsTableTableManager(
      $_db,
      $_db.upnpMappings,
    ).filter((f) => f.networkId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_upnpMappingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DismissedFindingsTable, List<DismissedFinding>>
  _dismissedFindingsRefsTable(_$LocalStore db) => MultiTypedResultKey.fromTable(
    db.dismissedFindings,
    aliasName: 'networks__id__dismissed_findings__network_id',
  );

  $$DismissedFindingsTableProcessedTableManager get dismissedFindingsRefs {
    final manager = $$DismissedFindingsTableTableManager(
      $_db,
      $_db.dismissedFindings,
    ).filter((f) => f.networkId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _dismissedFindingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NetworksTableFilterComposer
    extends Composer<_$LocalStore, $NetworksTable> {
  $$NetworksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cidr => $composableBuilder(
    column: $table.cidr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gateway => $composableBuilder(
    column: $table.gateway,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastScanAt => $composableBuilder(
    column: $table.lastScanAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ssid => $composableBuilder(
    column: $table.ssid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get securityCheckedAt => $composableBuilder(
    column: $table.securityCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get upnpEnabled => $composableBuilder(
    column: $table.upnpEnabled,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> devicesRefs(
    Expression<bool> Function($$DevicesTableFilterComposer f) f,
  ) {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.networkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableFilterComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> upnpMappingsRefs(
    Expression<bool> Function($$UpnpMappingsTableFilterComposer f) f,
  ) {
    final $$UpnpMappingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.upnpMappings,
      getReferencedColumn: (t) => t.networkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UpnpMappingsTableFilterComposer(
            $db: $db,
            $table: $db.upnpMappings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dismissedFindingsRefs(
    Expression<bool> Function($$DismissedFindingsTableFilterComposer f) f,
  ) {
    final $$DismissedFindingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dismissedFindings,
      getReferencedColumn: (t) => t.networkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DismissedFindingsTableFilterComposer(
            $db: $db,
            $table: $db.dismissedFindings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NetworksTableOrderingComposer
    extends Composer<_$LocalStore, $NetworksTable> {
  $$NetworksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cidr => $composableBuilder(
    column: $table.cidr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gateway => $composableBuilder(
    column: $table.gateway,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastScanAt => $composableBuilder(
    column: $table.lastScanAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ssid => $composableBuilder(
    column: $table.ssid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get securityCheckedAt => $composableBuilder(
    column: $table.securityCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get upnpEnabled => $composableBuilder(
    column: $table.upnpEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NetworksTableAnnotationComposer
    extends Composer<_$LocalStore, $NetworksTable> {
  $$NetworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get cidr =>
      $composableBuilder(column: $table.cidr, builder: (column) => column);

  GeneratedColumn<String> get gateway =>
      $composableBuilder(column: $table.gateway, builder: (column) => column);

  GeneratedColumn<DateTime> get lastScanAt => $composableBuilder(
    column: $table.lastScanAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ssid =>
      $composableBuilder(column: $table.ssid, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<DateTime> get securityCheckedAt => $composableBuilder(
    column: $table.securityCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get upnpEnabled => $composableBuilder(
    column: $table.upnpEnabled,
    builder: (column) => column,
  );

  Expression<T> devicesRefs<T extends Object>(
    Expression<T> Function($$DevicesTableAnnotationComposer a) f,
  ) {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.networkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableAnnotationComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> upnpMappingsRefs<T extends Object>(
    Expression<T> Function($$UpnpMappingsTableAnnotationComposer a) f,
  ) {
    final $$UpnpMappingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.upnpMappings,
      getReferencedColumn: (t) => t.networkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UpnpMappingsTableAnnotationComposer(
            $db: $db,
            $table: $db.upnpMappings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dismissedFindingsRefs<T extends Object>(
    Expression<T> Function($$DismissedFindingsTableAnnotationComposer a) f,
  ) {
    final $$DismissedFindingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.dismissedFindings,
          getReferencedColumn: (t) => t.networkId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DismissedFindingsTableAnnotationComposer(
                $db: $db,
                $table: $db.dismissedFindings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$NetworksTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $NetworksTable,
          Network,
          $$NetworksTableFilterComposer,
          $$NetworksTableOrderingComposer,
          $$NetworksTableAnnotationComposer,
          $$NetworksTableCreateCompanionBuilder,
          $$NetworksTableUpdateCompanionBuilder,
          (Network, $$NetworksTableReferences),
          Network,
          PrefetchHooks Function({
            bool devicesRefs,
            bool upnpMappingsRefs,
            bool dismissedFindingsRefs,
          })
        > {
  $$NetworksTableTableManager(_$LocalStore db, $NetworksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NetworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NetworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NetworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> cidr = const Value.absent(),
                Value<String?> gateway = const Value.absent(),
                Value<DateTime?> lastScanAt = const Value.absent(),
                Value<String?> ssid = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<DateTime?> securityCheckedAt = const Value.absent(),
                Value<bool?> upnpEnabled = const Value.absent(),
              }) => NetworksCompanion(
                id: id,
                key: key,
                cidr: cidr,
                gateway: gateway,
                lastScanAt: lastScanAt,
                ssid: ssid,
                remoteId: remoteId,
                securityCheckedAt: securityCheckedAt,
                upnpEnabled: upnpEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                required String cidr,
                Value<String?> gateway = const Value.absent(),
                Value<DateTime?> lastScanAt = const Value.absent(),
                Value<String?> ssid = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<DateTime?> securityCheckedAt = const Value.absent(),
                Value<bool?> upnpEnabled = const Value.absent(),
              }) => NetworksCompanion.insert(
                id: id,
                key: key,
                cidr: cidr,
                gateway: gateway,
                lastScanAt: lastScanAt,
                ssid: ssid,
                remoteId: remoteId,
                securityCheckedAt: securityCheckedAt,
                upnpEnabled: upnpEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NetworksTable, Network>(table),
                  $$NetworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                devicesRefs = false,
                upnpMappingsRefs = false,
                dismissedFindingsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (devicesRefs) db.devices,
                    if (upnpMappingsRefs) db.upnpMappings,
                    if (dismissedFindingsRefs) db.dismissedFindings,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (devicesRefs)
                        await $_getPrefetchedData<
                          Network,
                          $NetworksTable,
                          Device
                        >(
                          currentTable: table,
                          referencedTable: $$NetworksTableReferences
                              ._devicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NetworksTableReferences(
                                db,
                                table,
                                p0,
                              ).devicesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.networkId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (upnpMappingsRefs)
                        await $_getPrefetchedData<
                          Network,
                          $NetworksTable,
                          UpnpMapping
                        >(
                          currentTable: table,
                          referencedTable: $$NetworksTableReferences
                              ._upnpMappingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NetworksTableReferences(
                                db,
                                table,
                                p0,
                              ).upnpMappingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.networkId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (dismissedFindingsRefs)
                        await $_getPrefetchedData<
                          Network,
                          $NetworksTable,
                          DismissedFinding
                        >(
                          currentTable: table,
                          referencedTable: $$NetworksTableReferences
                              ._dismissedFindingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NetworksTableReferences(
                                db,
                                table,
                                p0,
                              ).dismissedFindingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.networkId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NetworksTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $NetworksTable,
      Network,
      $$NetworksTableFilterComposer,
      $$NetworksTableOrderingComposer,
      $$NetworksTableAnnotationComposer,
      $$NetworksTableCreateCompanionBuilder,
      $$NetworksTableUpdateCompanionBuilder,
      (Network, $$NetworksTableReferences),
      Network,
      PrefetchHooks Function({
        bool devicesRefs,
        bool upnpMappingsRefs,
        bool dismissedFindingsRefs,
      })
    >;
typedef $$DevicesTableCreateCompanionBuilder =
    DevicesCompanion Function({
      required int networkId,
      required String ip,
      Value<String?> mac,
      Value<String?> hostname,
      Value<String?> vendor,
      Value<String?> model,
      Value<String> services,
      Value<int> sources,
      Value<DateTime?> firstSeen,
      Value<DateTime?> lastSeen,
      Value<int?> lastRttMs,
      Value<String> rttHistory,
      Value<String?> customName,
      Value<String?> notes,
      Value<bool> isKnown,
      Value<int?> ttl,
      Value<String?> server,
      Value<String?> netbios,
      Value<String?> txt,
      Value<String?> location,
      Value<String?> labelBrand,
      Value<String?> labelModel,
      Value<String?> labelOs,
      Value<String?> openPorts,
      Value<String?> httpProbes,
      Value<DateTime?> portsScannedAt,
      Value<int> rowid,
    });
typedef $$DevicesTableUpdateCompanionBuilder =
    DevicesCompanion Function({
      Value<int> networkId,
      Value<String> ip,
      Value<String?> mac,
      Value<String?> hostname,
      Value<String?> vendor,
      Value<String?> model,
      Value<String> services,
      Value<int> sources,
      Value<DateTime?> firstSeen,
      Value<DateTime?> lastSeen,
      Value<int?> lastRttMs,
      Value<String> rttHistory,
      Value<String?> customName,
      Value<String?> notes,
      Value<bool> isKnown,
      Value<int?> ttl,
      Value<String?> server,
      Value<String?> netbios,
      Value<String?> txt,
      Value<String?> location,
      Value<String?> labelBrand,
      Value<String?> labelModel,
      Value<String?> labelOs,
      Value<String?> openPorts,
      Value<String?> httpProbes,
      Value<DateTime?> portsScannedAt,
      Value<int> rowid,
    });

final class $$DevicesTableReferences
    extends BaseReferences<_$LocalStore, $DevicesTable, Device> {
  $$DevicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NetworksTable _networkIdTable(_$LocalStore db) =>
      db.networks.createAlias('devices__network_id__networks__id');

  $$NetworksTableProcessedTableManager get networkId {
    final $_column = $_itemColumn<int>('network_id')!;

    final manager = $$NetworksTableTableManager(
      $_db,
      $_db.networks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_networkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DevicesTableFilterComposer
    extends Composer<_$LocalStore, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ip => $composableBuilder(
    column: $table.ip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mac => $composableBuilder(
    column: $table.mac,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hostname => $composableBuilder(
    column: $table.hostname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get services => $composableBuilder(
    column: $table.services,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sources => $composableBuilder(
    column: $table.sources,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastRttMs => $composableBuilder(
    column: $table.lastRttMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rttHistory => $composableBuilder(
    column: $table.rttHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isKnown => $composableBuilder(
    column: $table.isKnown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ttl => $composableBuilder(
    column: $table.ttl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get netbios => $composableBuilder(
    column: $table.netbios,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get txt => $composableBuilder(
    column: $table.txt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelBrand => $composableBuilder(
    column: $table.labelBrand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelModel => $composableBuilder(
    column: $table.labelModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelOs => $composableBuilder(
    column: $table.labelOs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openPorts => $composableBuilder(
    column: $table.openPorts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get httpProbes => $composableBuilder(
    column: $table.httpProbes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get portsScannedAt => $composableBuilder(
    column: $table.portsScannedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NetworksTableFilterComposer get networkId {
    final $$NetworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableFilterComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicesTableOrderingComposer
    extends Composer<_$LocalStore, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ip => $composableBuilder(
    column: $table.ip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mac => $composableBuilder(
    column: $table.mac,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hostname => $composableBuilder(
    column: $table.hostname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get services => $composableBuilder(
    column: $table.services,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sources => $composableBuilder(
    column: $table.sources,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastRttMs => $composableBuilder(
    column: $table.lastRttMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rttHistory => $composableBuilder(
    column: $table.rttHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isKnown => $composableBuilder(
    column: $table.isKnown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ttl => $composableBuilder(
    column: $table.ttl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get netbios => $composableBuilder(
    column: $table.netbios,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get txt => $composableBuilder(
    column: $table.txt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelBrand => $composableBuilder(
    column: $table.labelBrand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelModel => $composableBuilder(
    column: $table.labelModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelOs => $composableBuilder(
    column: $table.labelOs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openPorts => $composableBuilder(
    column: $table.openPorts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get httpProbes => $composableBuilder(
    column: $table.httpProbes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get portsScannedAt => $composableBuilder(
    column: $table.portsScannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NetworksTableOrderingComposer get networkId {
    final $$NetworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableOrderingComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$LocalStore, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ip =>
      $composableBuilder(column: $table.ip, builder: (column) => column);

  GeneratedColumn<String> get mac =>
      $composableBuilder(column: $table.mac, builder: (column) => column);

  GeneratedColumn<String> get hostname =>
      $composableBuilder(column: $table.hostname, builder: (column) => column);

  GeneratedColumn<String> get vendor =>
      $composableBuilder(column: $table.vendor, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get services =>
      $composableBuilder(column: $table.services, builder: (column) => column);

  GeneratedColumn<int> get sources =>
      $composableBuilder(column: $table.sources, builder: (column) => column);

  GeneratedColumn<DateTime> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<int> get lastRttMs =>
      $composableBuilder(column: $table.lastRttMs, builder: (column) => column);

  GeneratedColumn<String> get rttHistory => $composableBuilder(
    column: $table.rttHistory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isKnown =>
      $composableBuilder(column: $table.isKnown, builder: (column) => column);

  GeneratedColumn<int> get ttl =>
      $composableBuilder(column: $table.ttl, builder: (column) => column);

  GeneratedColumn<String> get server =>
      $composableBuilder(column: $table.server, builder: (column) => column);

  GeneratedColumn<String> get netbios =>
      $composableBuilder(column: $table.netbios, builder: (column) => column);

  GeneratedColumn<String> get txt =>
      $composableBuilder(column: $table.txt, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get labelBrand => $composableBuilder(
    column: $table.labelBrand,
    builder: (column) => column,
  );

  GeneratedColumn<String> get labelModel => $composableBuilder(
    column: $table.labelModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get labelOs =>
      $composableBuilder(column: $table.labelOs, builder: (column) => column);

  GeneratedColumn<String> get openPorts =>
      $composableBuilder(column: $table.openPorts, builder: (column) => column);

  GeneratedColumn<String> get httpProbes => $composableBuilder(
    column: $table.httpProbes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get portsScannedAt => $composableBuilder(
    column: $table.portsScannedAt,
    builder: (column) => column,
  );

  $$NetworksTableAnnotationComposer get networkId {
    final $$NetworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableAnnotationComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $DevicesTable,
          Device,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (Device, $$DevicesTableReferences),
          Device,
          PrefetchHooks Function({bool networkId})
        > {
  $$DevicesTableTableManager(_$LocalStore db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> networkId = const Value.absent(),
                Value<String> ip = const Value.absent(),
                Value<String?> mac = const Value.absent(),
                Value<String?> hostname = const Value.absent(),
                Value<String?> vendor = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String> services = const Value.absent(),
                Value<int> sources = const Value.absent(),
                Value<DateTime?> firstSeen = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<int?> lastRttMs = const Value.absent(),
                Value<String> rttHistory = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isKnown = const Value.absent(),
                Value<int?> ttl = const Value.absent(),
                Value<String?> server = const Value.absent(),
                Value<String?> netbios = const Value.absent(),
                Value<String?> txt = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> labelBrand = const Value.absent(),
                Value<String?> labelModel = const Value.absent(),
                Value<String?> labelOs = const Value.absent(),
                Value<String?> openPorts = const Value.absent(),
                Value<String?> httpProbes = const Value.absent(),
                Value<DateTime?> portsScannedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion(
                networkId: networkId,
                ip: ip,
                mac: mac,
                hostname: hostname,
                vendor: vendor,
                model: model,
                services: services,
                sources: sources,
                firstSeen: firstSeen,
                lastSeen: lastSeen,
                lastRttMs: lastRttMs,
                rttHistory: rttHistory,
                customName: customName,
                notes: notes,
                isKnown: isKnown,
                ttl: ttl,
                server: server,
                netbios: netbios,
                txt: txt,
                location: location,
                labelBrand: labelBrand,
                labelModel: labelModel,
                labelOs: labelOs,
                openPorts: openPorts,
                httpProbes: httpProbes,
                portsScannedAt: portsScannedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int networkId,
                required String ip,
                Value<String?> mac = const Value.absent(),
                Value<String?> hostname = const Value.absent(),
                Value<String?> vendor = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String> services = const Value.absent(),
                Value<int> sources = const Value.absent(),
                Value<DateTime?> firstSeen = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<int?> lastRttMs = const Value.absent(),
                Value<String> rttHistory = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isKnown = const Value.absent(),
                Value<int?> ttl = const Value.absent(),
                Value<String?> server = const Value.absent(),
                Value<String?> netbios = const Value.absent(),
                Value<String?> txt = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> labelBrand = const Value.absent(),
                Value<String?> labelModel = const Value.absent(),
                Value<String?> labelOs = const Value.absent(),
                Value<String?> openPorts = const Value.absent(),
                Value<String?> httpProbes = const Value.absent(),
                Value<DateTime?> portsScannedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion.insert(
                networkId: networkId,
                ip: ip,
                mac: mac,
                hostname: hostname,
                vendor: vendor,
                model: model,
                services: services,
                sources: sources,
                firstSeen: firstSeen,
                lastSeen: lastSeen,
                lastRttMs: lastRttMs,
                rttHistory: rttHistory,
                customName: customName,
                notes: notes,
                isKnown: isKnown,
                ttl: ttl,
                server: server,
                netbios: netbios,
                txt: txt,
                location: location,
                labelBrand: labelBrand,
                labelModel: labelModel,
                labelOs: labelOs,
                openPorts: openPorts,
                httpProbes: httpProbes,
                portsScannedAt: portsScannedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DevicesTable, Device>(table),
                  $$DevicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({networkId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (networkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.networkId,
                                referencedTable: $$DevicesTableReferences
                                    ._networkIdTable(db),
                                referencedColumn: $$DevicesTableReferences
                                    ._networkIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $DevicesTable,
      Device,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (Device, $$DevicesTableReferences),
      Device,
      PrefetchHooks Function({bool networkId})
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$LocalStore, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

class $$SettingsTableOrderingComposer
    extends Composer<_$LocalStore, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

class $$SettingsTableAnnotationComposer
    extends Composer<_$LocalStore, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$LocalStore, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$LocalStore db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$LocalStore, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$LocalStore, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$LearnedLabelsTableCreateCompanionBuilder =
    LearnedLabelsCompanion Function({
      required String fingerprint,
      Value<String?> brand,
      Value<String?> model,
      Value<String?> os,
      required DateTime learnedAt,
      Value<int> rowid,
    });
typedef $$LearnedLabelsTableUpdateCompanionBuilder =
    LearnedLabelsCompanion Function({
      Value<String> fingerprint,
      Value<String?> brand,
      Value<String?> model,
      Value<String?> os,
      Value<DateTime> learnedAt,
      Value<int> rowid,
    });

class $$LearnedLabelsTableFilterComposer
    extends Composer<_$LocalStore, $LearnedLabelsTable> {
  $$LearnedLabelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get os => $composableBuilder(
    column: $table.os,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnedLabelsTableOrderingComposer
    extends Composer<_$LocalStore, $LearnedLabelsTable> {
  $$LearnedLabelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get os => $composableBuilder(
    column: $table.os,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnedLabelsTableAnnotationComposer
    extends Composer<_$LocalStore, $LearnedLabelsTable> {
  $$LearnedLabelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get os =>
      $composableBuilder(column: $table.os, builder: (column) => column);

  GeneratedColumn<DateTime> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);
}

class $$LearnedLabelsTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $LearnedLabelsTable,
          LearnedLabel,
          $$LearnedLabelsTableFilterComposer,
          $$LearnedLabelsTableOrderingComposer,
          $$LearnedLabelsTableAnnotationComposer,
          $$LearnedLabelsTableCreateCompanionBuilder,
          $$LearnedLabelsTableUpdateCompanionBuilder,
          (
            LearnedLabel,
            BaseReferences<_$LocalStore, $LearnedLabelsTable, LearnedLabel>,
          ),
          LearnedLabel,
          PrefetchHooks Function()
        > {
  $$LearnedLabelsTableTableManager(_$LocalStore db, $LearnedLabelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnedLabelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnedLabelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnedLabelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fingerprint = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> os = const Value.absent(),
                Value<DateTime> learnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnedLabelsCompanion(
                fingerprint: fingerprint,
                brand: brand,
                model: model,
                os: os,
                learnedAt: learnedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fingerprint,
                Value<String?> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> os = const Value.absent(),
                required DateTime learnedAt,
                Value<int> rowid = const Value.absent(),
              }) => LearnedLabelsCompanion.insert(
                fingerprint: fingerprint,
                brand: brand,
                model: model,
                os: os,
                learnedAt: learnedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnedLabelsTable, LearnedLabel>(table),
                  BaseReferences<
                    _$LocalStore,
                    $LearnedLabelsTable,
                    LearnedLabel
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnedLabelsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $LearnedLabelsTable,
      LearnedLabel,
      $$LearnedLabelsTableFilterComposer,
      $$LearnedLabelsTableOrderingComposer,
      $$LearnedLabelsTableAnnotationComposer,
      $$LearnedLabelsTableCreateCompanionBuilder,
      $$LearnedLabelsTableUpdateCompanionBuilder,
      (
        LearnedLabel,
        BaseReferences<_$LocalStore, $LearnedLabelsTable, LearnedLabel>,
      ),
      LearnedLabel,
      PrefetchHooks Function()
    >;
typedef $$CommunityLabelsTableCreateCompanionBuilder =
    CommunityLabelsCompanion Function({
      required String fingerprint,
      Value<String?> brand,
      Value<String?> model,
      Value<String?> os,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CommunityLabelsTableUpdateCompanionBuilder =
    CommunityLabelsCompanion Function({
      Value<String> fingerprint,
      Value<String?> brand,
      Value<String?> model,
      Value<String?> os,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CommunityLabelsTableFilterComposer
    extends Composer<_$LocalStore, $CommunityLabelsTable> {
  $$CommunityLabelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get os => $composableBuilder(
    column: $table.os,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommunityLabelsTableOrderingComposer
    extends Composer<_$LocalStore, $CommunityLabelsTable> {
  $$CommunityLabelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get os => $composableBuilder(
    column: $table.os,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommunityLabelsTableAnnotationComposer
    extends Composer<_$LocalStore, $CommunityLabelsTable> {
  $$CommunityLabelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get os =>
      $composableBuilder(column: $table.os, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CommunityLabelsTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $CommunityLabelsTable,
          CommunityLabel,
          $$CommunityLabelsTableFilterComposer,
          $$CommunityLabelsTableOrderingComposer,
          $$CommunityLabelsTableAnnotationComposer,
          $$CommunityLabelsTableCreateCompanionBuilder,
          $$CommunityLabelsTableUpdateCompanionBuilder,
          (
            CommunityLabel,
            BaseReferences<_$LocalStore, $CommunityLabelsTable, CommunityLabel>,
          ),
          CommunityLabel,
          PrefetchHooks Function()
        > {
  $$CommunityLabelsTableTableManager(
    _$LocalStore db,
    $CommunityLabelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommunityLabelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommunityLabelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommunityLabelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fingerprint = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> os = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommunityLabelsCompanion(
                fingerprint: fingerprint,
                brand: brand,
                model: model,
                os: os,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fingerprint,
                Value<String?> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> os = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CommunityLabelsCompanion.insert(
                fingerprint: fingerprint,
                brand: brand,
                model: model,
                os: os,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommunityLabelsTable, CommunityLabel>(table),
                  BaseReferences<
                    _$LocalStore,
                    $CommunityLabelsTable,
                    CommunityLabel
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommunityLabelsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $CommunityLabelsTable,
      CommunityLabel,
      $$CommunityLabelsTableFilterComposer,
      $$CommunityLabelsTableOrderingComposer,
      $$CommunityLabelsTableAnnotationComposer,
      $$CommunityLabelsTableCreateCompanionBuilder,
      $$CommunityLabelsTableUpdateCompanionBuilder,
      (
        CommunityLabel,
        BaseReferences<_$LocalStore, $CommunityLabelsTable, CommunityLabel>,
      ),
      CommunityLabel,
      PrefetchHooks Function()
    >;
typedef $$UpnpMappingsTableCreateCompanionBuilder =
    UpnpMappingsCompanion Function({
      required int networkId,
      required String protocol,
      required int externalPort,
      required String internalClient,
      required int internalPort,
      required String description,
      required bool enabled,
      required int leaseDuration,
      Value<int> rowid,
    });
typedef $$UpnpMappingsTableUpdateCompanionBuilder =
    UpnpMappingsCompanion Function({
      Value<int> networkId,
      Value<String> protocol,
      Value<int> externalPort,
      Value<String> internalClient,
      Value<int> internalPort,
      Value<String> description,
      Value<bool> enabled,
      Value<int> leaseDuration,
      Value<int> rowid,
    });

final class $$UpnpMappingsTableReferences
    extends BaseReferences<_$LocalStore, $UpnpMappingsTable, UpnpMapping> {
  $$UpnpMappingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NetworksTable _networkIdTable(_$LocalStore db) =>
      db.networks.createAlias('upnp_mappings__network_id__networks__id');

  $$NetworksTableProcessedTableManager get networkId {
    final $_column = $_itemColumn<int>('network_id')!;

    final manager = $$NetworksTableTableManager(
      $_db,
      $_db.networks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_networkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UpnpMappingsTableFilterComposer
    extends Composer<_$LocalStore, $UpnpMappingsTable> {
  $$UpnpMappingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get externalPort => $composableBuilder(
    column: $table.externalPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get internalClient => $composableBuilder(
    column: $table.internalClient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get internalPort => $composableBuilder(
    column: $table.internalPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leaseDuration => $composableBuilder(
    column: $table.leaseDuration,
    builder: (column) => ColumnFilters(column),
  );

  $$NetworksTableFilterComposer get networkId {
    final $$NetworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableFilterComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UpnpMappingsTableOrderingComposer
    extends Composer<_$LocalStore, $UpnpMappingsTable> {
  $$UpnpMappingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get externalPort => $composableBuilder(
    column: $table.externalPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get internalClient => $composableBuilder(
    column: $table.internalClient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get internalPort => $composableBuilder(
    column: $table.internalPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leaseDuration => $composableBuilder(
    column: $table.leaseDuration,
    builder: (column) => ColumnOrderings(column),
  );

  $$NetworksTableOrderingComposer get networkId {
    final $$NetworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableOrderingComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UpnpMappingsTableAnnotationComposer
    extends Composer<_$LocalStore, $UpnpMappingsTable> {
  $$UpnpMappingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<int> get externalPort => $composableBuilder(
    column: $table.externalPort,
    builder: (column) => column,
  );

  GeneratedColumn<String> get internalClient => $composableBuilder(
    column: $table.internalClient,
    builder: (column) => column,
  );

  GeneratedColumn<int> get internalPort => $composableBuilder(
    column: $table.internalPort,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get leaseDuration => $composableBuilder(
    column: $table.leaseDuration,
    builder: (column) => column,
  );

  $$NetworksTableAnnotationComposer get networkId {
    final $$NetworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableAnnotationComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UpnpMappingsTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $UpnpMappingsTable,
          UpnpMapping,
          $$UpnpMappingsTableFilterComposer,
          $$UpnpMappingsTableOrderingComposer,
          $$UpnpMappingsTableAnnotationComposer,
          $$UpnpMappingsTableCreateCompanionBuilder,
          $$UpnpMappingsTableUpdateCompanionBuilder,
          (UpnpMapping, $$UpnpMappingsTableReferences),
          UpnpMapping,
          PrefetchHooks Function({bool networkId})
        > {
  $$UpnpMappingsTableTableManager(_$LocalStore db, $UpnpMappingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UpnpMappingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UpnpMappingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UpnpMappingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> networkId = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<int> externalPort = const Value.absent(),
                Value<String> internalClient = const Value.absent(),
                Value<int> internalPort = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> leaseDuration = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UpnpMappingsCompanion(
                networkId: networkId,
                protocol: protocol,
                externalPort: externalPort,
                internalClient: internalClient,
                internalPort: internalPort,
                description: description,
                enabled: enabled,
                leaseDuration: leaseDuration,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int networkId,
                required String protocol,
                required int externalPort,
                required String internalClient,
                required int internalPort,
                required String description,
                required bool enabled,
                required int leaseDuration,
                Value<int> rowid = const Value.absent(),
              }) => UpnpMappingsCompanion.insert(
                networkId: networkId,
                protocol: protocol,
                externalPort: externalPort,
                internalClient: internalClient,
                internalPort: internalPort,
                description: description,
                enabled: enabled,
                leaseDuration: leaseDuration,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UpnpMappingsTable, UpnpMapping>(table),
                  $$UpnpMappingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({networkId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (networkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.networkId,
                                referencedTable: $$UpnpMappingsTableReferences
                                    ._networkIdTable(db),
                                referencedColumn: $$UpnpMappingsTableReferences
                                    ._networkIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UpnpMappingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $UpnpMappingsTable,
      UpnpMapping,
      $$UpnpMappingsTableFilterComposer,
      $$UpnpMappingsTableOrderingComposer,
      $$UpnpMappingsTableAnnotationComposer,
      $$UpnpMappingsTableCreateCompanionBuilder,
      $$UpnpMappingsTableUpdateCompanionBuilder,
      (UpnpMapping, $$UpnpMappingsTableReferences),
      UpnpMapping,
      PrefetchHooks Function({bool networkId})
    >;
typedef $$DismissedFindingsTableCreateCompanionBuilder =
    DismissedFindingsCompanion Function({
      required int networkId,
      required String findingKey,
      required String facts,
      required DateTime dismissedAt,
      Value<int> rowid,
    });
typedef $$DismissedFindingsTableUpdateCompanionBuilder =
    DismissedFindingsCompanion Function({
      Value<int> networkId,
      Value<String> findingKey,
      Value<String> facts,
      Value<DateTime> dismissedAt,
      Value<int> rowid,
    });

final class $$DismissedFindingsTableReferences
    extends
        BaseReferences<
          _$LocalStore,
          $DismissedFindingsTable,
          DismissedFinding
        > {
  $$DismissedFindingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NetworksTable _networkIdTable(_$LocalStore db) =>
      db.networks.createAlias('dismissed_findings__network_id__networks__id');

  $$NetworksTableProcessedTableManager get networkId {
    final $_column = $_itemColumn<int>('network_id')!;

    final manager = $$NetworksTableTableManager(
      $_db,
      $_db.networks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_networkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DismissedFindingsTableFilterComposer
    extends Composer<_$LocalStore, $DismissedFindingsTable> {
  $$DismissedFindingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get findingKey => $composableBuilder(
    column: $table.findingKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get facts => $composableBuilder(
    column: $table.facts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NetworksTableFilterComposer get networkId {
    final $$NetworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableFilterComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DismissedFindingsTableOrderingComposer
    extends Composer<_$LocalStore, $DismissedFindingsTable> {
  $$DismissedFindingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get findingKey => $composableBuilder(
    column: $table.findingKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get facts => $composableBuilder(
    column: $table.facts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NetworksTableOrderingComposer get networkId {
    final $$NetworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableOrderingComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DismissedFindingsTableAnnotationComposer
    extends Composer<_$LocalStore, $DismissedFindingsTable> {
  $$DismissedFindingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get findingKey => $composableBuilder(
    column: $table.findingKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get facts =>
      $composableBuilder(column: $table.facts, builder: (column) => column);

  GeneratedColumn<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => column,
  );

  $$NetworksTableAnnotationComposer get networkId {
    final $$NetworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.networkId,
      referencedTable: $db.networks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NetworksTableAnnotationComposer(
            $db: $db,
            $table: $db.networks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DismissedFindingsTableTableManager
    extends
        RootTableManager<
          _$LocalStore,
          $DismissedFindingsTable,
          DismissedFinding,
          $$DismissedFindingsTableFilterComposer,
          $$DismissedFindingsTableOrderingComposer,
          $$DismissedFindingsTableAnnotationComposer,
          $$DismissedFindingsTableCreateCompanionBuilder,
          $$DismissedFindingsTableUpdateCompanionBuilder,
          (DismissedFinding, $$DismissedFindingsTableReferences),
          DismissedFinding,
          PrefetchHooks Function({bool networkId})
        > {
  $$DismissedFindingsTableTableManager(
    _$LocalStore db,
    $DismissedFindingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DismissedFindingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DismissedFindingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DismissedFindingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> networkId = const Value.absent(),
                Value<String> findingKey = const Value.absent(),
                Value<String> facts = const Value.absent(),
                Value<DateTime> dismissedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DismissedFindingsCompanion(
                networkId: networkId,
                findingKey: findingKey,
                facts: facts,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int networkId,
                required String findingKey,
                required String facts,
                required DateTime dismissedAt,
                Value<int> rowid = const Value.absent(),
              }) => DismissedFindingsCompanion.insert(
                networkId: networkId,
                findingKey: findingKey,
                facts: facts,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DismissedFindingsTable, DismissedFinding>(table),
                  $$DismissedFindingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({networkId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (networkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.networkId,
                                referencedTable:
                                    $$DismissedFindingsTableReferences
                                        ._networkIdTable(db),
                                referencedColumn:
                                    $$DismissedFindingsTableReferences
                                        ._networkIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DismissedFindingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalStore,
      $DismissedFindingsTable,
      DismissedFinding,
      $$DismissedFindingsTableFilterComposer,
      $$DismissedFindingsTableOrderingComposer,
      $$DismissedFindingsTableAnnotationComposer,
      $$DismissedFindingsTableCreateCompanionBuilder,
      $$DismissedFindingsTableUpdateCompanionBuilder,
      (DismissedFinding, $$DismissedFindingsTableReferences),
      DismissedFinding,
      PrefetchHooks Function({bool networkId})
    >;

class $LocalStoreManager {
  final _$LocalStore _db;
  $LocalStoreManager(this._db);
  $$NetworksTableTableManager get networks =>
      $$NetworksTableTableManager(_db, _db.networks);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$LearnedLabelsTableTableManager get learnedLabels =>
      $$LearnedLabelsTableTableManager(_db, _db.learnedLabels);
  $$CommunityLabelsTableTableManager get communityLabels =>
      $$CommunityLabelsTableTableManager(_db, _db.communityLabels);
  $$UpnpMappingsTableTableManager get upnpMappings =>
      $$UpnpMappingsTableTableManager(_db, _db.upnpMappings);
  $$DismissedFindingsTableTableManager get dismissedFindings =>
      $$DismissedFindingsTableTableManager(_db, _db.dismissedFindings);
}
