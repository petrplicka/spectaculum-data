// Převod odpovědi Launch Library 2 (verze API 2.3.0, mode=detailed)
// do vlastního formátu aplikace (start.dart), včetně češtiny.
// Později to bude dělat naplánovaná úloha na GitHubu a aplikace si
// stáhne hotový launches.json.

import 'start.dart';

typedef _Json = Map<String, dynamic>;

_Json? _mapa(Object? o) => o is Map<String, dynamic> ? o : null;
List<dynamic> _seznam(Object? o) => o is List ? o : const [];

/// Převede celou odpověď /launches/upcoming/ na seznam startů.
SeznamStartu prevedLl2(_Json odpoved, DateTime stazeno) {
  final starty = <Start>[];
  for (final l in _seznam(odpoved['results'])) {
    final s = _prevedStart(l as _Json);
    if (s != null) starty.add(s);
  }
  starty.sort((a, b) => a.cas.compareTo(b.cas));
  return SeznamStartu(stazeno, starty);
}

Start? _prevedStart(_Json l) {
  final net = l['net'] as String?;
  if (net == null) return null;
  final konfigurace = _mapa(_mapa(l['rocket'])?['configuration']);
  final mise = _mapa(l['mission']);
  final pad = _mapa(l['pad']);
  final lokace = _mapa(pad?['location']);
  final nazev = l['name'] as String? ?? '';
  final nazevMise = (mise?['name'] as String?) ?? (nazev.contains(' | ') ? nazev.split(' | ').last : nazev);
  final miseCesky = nazevMise == 'Unknown Payload' ? 'neznámý náklad' : nazevMise;
  final raketa = konfigurace?['name'] as String? ?? nazev.split(' | ').first;

  DateTime? cas(String k) => l[k] == null ? null : DateTime.parse(l[k] as String).toUtc();

  final program = _seznam(l['program']).map((p) => (_mapa(p)?['name'] as String?) ?? '').toList();
  final lode = _seznam(_mapa(l['rocket'])?['spacecraft_stage']).map(_mapa).whereType<_Json>().toList();
  final posadka = lode.any((s) => _seznam(s['launch_crew']).isNotEmpty);
  final typ = mise?['type'] as String?;
  final popis = (mise?['description'] as String?)?.trim();
  final kIss =
      program.any((p) => p.contains('International Space Station')) ||
      lode.any(
        (s) => _seznam(s['docking_events']).any(
          (d) => '${_mapa(_mapa(d)?['space_station_target'])?['name'] ?? _mapa(_mapa(d)?['space_station'])?['name']}'
              .contains('International Space Station'),
        ),
      ) ||
      (popis?.contains('International Space Station') ?? false);

  return Start(
    id: '${l['id']}',
    raketa: _cesky(raketa),
    raketaCele: _cesky(konfigurace?['full_name'] as String? ?? raketa),
    mise: miseCesky,
    cas: DateTime.parse(net).toUtc(),
    presnost: _presnost(_mapa(l['net_precision'])?['name'] as String?),
    stav: _stav(_mapa(l['status'])?['abbrev'] as String?),
    misto: _misto(lokace),
    rampa: pad?['name'] as String? ?? '',
    poskytovatel: _mapa(l['launch_service_provider'])?['name'] as String? ?? '',
    typMise: typ == null ? null : (_typyMisi[typ] ?? (typ == 'Unknown' ? null : typ)),
    draha: _draha(_mapa(mise?['orbit'])),
    popis: (popis == null || popis.isEmpty) ? null : popis,
    prenos: _prenos(_seznam(l['vid_urls'])),
    oknoOd: cas('window_start'),
    oknoDo: cas('window_end'),
    pravdepodobnost: l['probability'] as int?,
    sPosadkou: posadka || typ == 'Tourism' || (typ == 'Human Exploration' && lode.isNotEmpty),
    kIss: kIss,
    prvniStupen: _prvniStupen(_seznam(_mapa(l['rocket'])?['launcher_stage'])),
  );
}

String _cesky(String raketa) => raketa.replaceAll('Long March', 'Dlouhý pochod');

Presnost _presnost(String? n) {
  if (n == null) return Presnost.den;
  if (n.startsWith('Quarter')) return Presnost.ctvrtleti;
  if (n.startsWith('Half')) return Presnost.pololeti;
  return switch (n) {
    'Second' => Presnost.sekunda,
    'Minute' => Presnost.minuta,
    'Hour' => Presnost.hodina,
    'Morning' => Presnost.rano,
    'Afternoon' => Presnost.odpoledne,
    'Day' => Presnost.den,
    'Week' => Presnost.tyden,
    'Month' => Presnost.mesic,
    _ => Presnost.rok, // Year, Fiscal Year
  };
}

StavStartu _stav(String? a) => switch (a) {
  'Go' => StavStartu.potvrzeno,
  'TBC' => StavStartu.upresnuje,
  'Hold' => StavStartu.pozastaveno,
  'In Flight' => StavStartu.leti,
  'Success' => StavStartu.uspech,
  'Failure' => StavStartu.neuspech,
  'Partial Failure' => StavStartu.castecnyNeuspech,
  _ => StavStartu.planovano, // TBD
};

const _typyMisi = {
  'Communications': 'komunikační družice',
  'Earth Science': 'pozorování Země',
  'Government/Top Secret': 'vojenská nebo tajná mise',
  'Human Exploration': 'let s lidmi',
  'Navigation': 'navigační družice',
  'Planetary Science': 'výzkum planet',
  'Robotic Exploration': 'robotický průzkum',
  'Resupply': 'zásobování vesmírné stanice',
  'Space Science': 'vesmírný výzkum',
  'Astrophysics': 'astrofyzika',
  'Heliophysics': 'výzkum Slunce',
  'Test Flight': 'zkušební let',
  'Tourism': 'turistický let',
  'Dedicated Rideshare': 'svezení mnoha malých družic',
  'Technology': 'zkouška nové techniky',
};

String? _draha(_Json? o) {
  final a = o?['abbrev'] as String?;
  return switch (a) {
    null || 'N/A' => null,
    'LEO' => 'nízká oběžná dráha',
    'VLEO' => 'velmi nízká oběžná dráha',
    'SSO' => 'dráha synchronní se Sluncem',
    'PO' => 'polární dráha',
    'MEO' => 'střední oběžná dráha',
    'GTO' => 'přechodová dráha ke geostacionární',
    'GEO' || 'GSO' => 'geostacionární dráha',
    'HEO' || 'Elliptical' => 'protáhlá eliptická dráha',
    'Sub' => 'suborbitální let (nahoru a zpět)',
    'TLI' || 'Lunar' => 'let k Měsíci',
    'Heliocentric' => 'dráha kolem Slunce',
    'L1' || 'L2' => 'Lagrangeův bod $a',
    'Mars' => 'let k Marsu',
    _ => o?['name'] as String?,
  };
}

/// Krátké české názvy kosmodromů (podle začátku názvu lokace v LL2).
const _kosmodromy = {
  'Cape Canaveral': 'Cape Canaveral',
  'Kennedy Space Center': 'Kennedyho středisko',
  'Vandenberg': 'Vandenberg',
  'SpaceX Starbase': 'Starbase',
  'Wallops': 'Wallops',
  'Guiana Space Centre': 'Kourou',
  'Rocket Lab Launch Complex 1': 'Mahia',
  'Jiuquan': 'Ťiou-čchüan',
  'Wenchang': 'Wen-čchang',
  'Xichang': 'Si-čchang',
  'Taiyuan': 'Tchaj-jüan',
  'Haiyang': 'Žluté moře',
  'Baikonur': 'Bajkonur',
  'Plesetsk': 'Pleseck',
  'Vostochny': 'Vostočnyj',
  'Satish Dhawan': 'Šríharikota',
  'Tanegashima': 'Tanegašima',
  'Uchinoura': 'Učinoura',
  'Kodiak': 'Kodiak',
  'Esrange': 'Esrange',
  'Andøya': 'Andøya',
  'SaxaVord': 'SaxaVord',
};

const _zeme = {
  'USA': 'USA',
  'CHN': 'Čína',
  'GUF': 'Francouzská Guyana',
  'FRA': 'Francouzská Guyana',
  'NZL': 'Nový Zéland',
  'KAZ': 'Kazachstán',
  'RUS': 'Rusko',
  'IND': 'Indie',
  'JPN': 'Japonsko',
  'KOR': 'Jižní Korea',
  'PRK': 'Severní Korea',
  'IRN': 'Írán',
  'ISR': 'Izrael',
  'AUS': 'Austrálie',
  'GBR': 'Velká Británie',
  'NOR': 'Norsko',
  'SWE': 'Švédsko',
  'BRA': 'Brazílie',
};

String _misto(_Json? lokace) {
  final nazev = lokace?['name'] as String? ?? '';
  final zeme = _mapa(lokace?['country']);
  final kod = zeme?['alpha_3_code'] as String?;
  final cesky =
      _kosmodromy.entries.where((e) => nazev.startsWith(e.key)).map((e) => e.value).firstOrNull ??
      nazev.split(',').first.trim();
  final stat = _zeme[kod] ?? (zeme?['name'] as String?) ?? nazev.split(',').last.trim();
  return stat.isEmpty || stat == cesky ? cesky : '$cesky, $stat';
}

Prenos? _prenos(List<dynamic> videa) {
  final v = videa.map(_mapa).whereType<_Json>().where((v) => bezpecnaAdresa(v['url'] as String?) != null).toList();
  if (v.isEmpty) return null;
  bool oficialni(_Json x) => _mapa(x['type'])?['name'] == 'Official Webcast';
  v.sort((a, b) {
    final o = (oficialni(b) ? 1 : 0) - (oficialni(a) ? 1 : 0);
    if (o != 0) return o;
    return ((b['priority'] as int?) ?? 0) - ((a['priority'] as int?) ?? 0);
  });
  final x = v.first;
  return Prenos(
    url: bezpecnaAdresa(x['url'] as String).toString(),
    nazev: x['title'] as String? ?? '',
    vydavatel: x['publisher'] as String? ?? '',
    oficialni: oficialni(x),
  );
}

/// „Tento první stupeň už má za sebou 8 letů.“ ([pocet] = kolikrát už letěl).
/// Dřív „Je to 9. let…“, což se dalo přečíst jako „9 let“ (roků).
String _uzLetel(int pocet) => switch (pocet) {
  1 => 'Tento první stupeň už jednou letěl.',
  < 5 => 'Tento první stupeň už má za sebou $pocet lety.',
  _ => 'Tento první stupeň už má za sebou $pocet letů.',
};

String? _prvniStupen(List<dynamic> stupne) {
  final s = stupne.map(_mapa).whereType<_Json>().firstOrNull;
  if (s == null) return null;
  final cislo = s['launcher_flight_number'] as int?;
  final pristani = _mapa(s['landing']);
  final vety = <String>[if (s['reused'] == true && cislo != null && cislo > 1) _uzLetel(cislo - 1)];
  if (pristani != null && pristani['attempt'] == true) {
    final kde = switch (_mapa(pristani['type'])?['abbrev'] as String?) {
      'ASDS' => 'přistane na plovoucí plošině na moři',
      'RTLS' => 'se vrátí a přistane nedaleko místa startu',
      'Ocean' => 'zkusí měkce dosednout do oceánu',
      _ => 'se pokusí přistát',
    };
    vety.add(vety.isEmpty ? 'První stupeň $kde.' : 'Stupeň $kde.');
  } else if (vety.isNotEmpty) {
    vety.add('Přistávat nebude.');
  }
  return vety.isEmpty ? null : vety.join(' ');
}
