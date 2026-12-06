// Start rakety ve vlastním formátu aplikace.
//
// Stejný formát bude mít později soubor launches.json na GitHub Pages
// (rozhodnutí R-0011): naplánovaná úloha ho připraví z Launch Library 2
// a doplní české komentáře. Aplikace teď převádí data z LL2 sama
// (viz ll2.dart), aby šlo zdroj vyměnit jen změnou adresy.

/// Stav startu. Odpovídá stavům Launch Library 2.
enum StavStartu {
  potvrzeno, // Go
  upresnuje, // TBC: datum skoro jisté, čeká na potvrzení
  planovano, // TBD: datum nejisté
  pozastaveno, // Hold
  leti, // In Flight
  uspech, // Success
  neuspech, // Failure
  castecnyNeuspech; // Partial Failure

  String get nazev => const [
    'Potvrzeno',
    'Upřesňuje se',
    'Plánováno',
    'Pozastaveno',
    'Letí',
    'Úspěch',
    'Neúspěch',
    'Částečný neúspěch',
  ][index];
}

/// Jak přesně je čas startu známý.
enum Presnost {
  sekunda,
  minuta,
  hodina,
  rano,
  odpoledne,
  den,
  tyden,
  mesic,
  ctvrtleti,
  pololeti,
  rok;

  /// Čas je známý aspoň na hodinu, má smysl odpočet.
  bool get znamyCas => index <= Presnost.hodina.index;

  /// Den je jistý, start patří do kalendáře na konkrétní den.
  bool get znamyDen => index <= Presnost.den.index;
}

class Prenos {
  final String url;
  final String nazev;
  final String vydavatel;
  final bool oficialni;
  const Prenos({required this.url, required this.nazev, required this.vydavatel, required this.oficialni});

  Map<String, dynamic> toJson() => {'url': url, 'nazev': nazev, 'vydavatel': vydavatel, 'oficialni': oficialni};
  factory Prenos.fromJson(Map<String, dynamic> j) => Prenos(
    url: j['url'] as String,
    nazev: j['nazev'] as String? ?? '',
    vydavatel: j['vydavatel'] as String? ?? '',
    oficialni: j['oficialni'] as bool? ?? false,
  );
}

class Start {
  final String id;
  final String raketa; // „Falcon 9“
  final String raketaCele; // „Falcon 9 Block 5“
  final String mise; // „Starlink Group 15-21“
  final DateTime cas; // UTC
  final Presnost presnost;
  final StavStartu stav;
  final String misto; // česky a krátce: „Vandenberg, USA“
  final String rampa;
  final String poskytovatel; // „SpaceX“
  final String? typMise; // česky
  final String? draha; // česky
  final String? popis; // anglicky, z LL2
  final Prenos? prenos;
  final DateTime? oknoOd;
  final DateTime? oknoDo;
  final int? pravdepodobnost; // počasí, %
  final bool sPosadkou;
  final bool kIss;
  final String? prvniStupen; // česky: přistání a kolikátý let
  final String? komentar; // český komentář (později z GitHubu), jinak se generuje

  const Start({
    required this.id,
    required this.raketa,
    required this.raketaCele,
    required this.mise,
    required this.cas,
    required this.presnost,
    required this.stav,
    required this.misto,
    required this.rampa,
    required this.poskytovatel,
    this.typMise,
    this.draha,
    this.popis,
    this.prenos,
    this.oknoOd,
    this.oknoDo,
    this.pravdepodobnost,
    this.sPosadkou = false,
    this.kIss = false,
    this.prvniStupen,
    this.komentar,
  });

  /// Místní čas startu.
  DateTime get kdy => cas.toLocal();

  Map<String, dynamic> toJson() => {
    'id': id,
    'raketa': raketa,
    'raketaCele': raketaCele,
    'mise': mise,
    'cas': cas.toUtc().toIso8601String(),
    'presnost': presnost.name,
    'stav': stav.name,
    'misto': misto,
    'rampa': rampa,
    'poskytovatel': poskytovatel,
    if (typMise != null) 'typMise': typMise,
    if (draha != null) 'draha': draha,
    if (popis != null) 'popis': popis,
    if (prenos != null) 'prenos': prenos!.toJson(),
    if (oknoOd != null) 'oknoOd': oknoOd!.toUtc().toIso8601String(),
    if (oknoDo != null) 'oknoDo': oknoDo!.toUtc().toIso8601String(),
    if (pravdepodobnost != null) 'pravdepodobnost': pravdepodobnost,
    'sPosadkou': sPosadkou,
    'kIss': kIss,
    if (prvniStupen != null) 'prvniStupen': prvniStupen,
    if (komentar != null) 'komentar': komentar,
  };

  factory Start.fromJson(Map<String, dynamic> j) {
    DateTime? cas(String k) => j[k] == null ? null : DateTime.parse(j[k] as String).toUtc();
    return Start(
      id: j['id'] as String,
      raketa: j['raketa'] as String,
      raketaCele: j['raketaCele'] as String? ?? j['raketa'] as String,
      mise: j['mise'] as String,
      cas: cas('cas')!,
      presnost: Presnost.values.byName(j['presnost'] as String),
      stav: StavStartu.values.byName(j['stav'] as String),
      misto: j['misto'] as String,
      rampa: j['rampa'] as String? ?? '',
      poskytovatel: j['poskytovatel'] as String? ?? '',
      typMise: j['typMise'] as String?,
      draha: j['draha'] as String?,
      popis: j['popis'] as String?,
      prenos: j['prenos'] == null ? null : Prenos.fromJson(j['prenos'] as Map<String, dynamic>),
      oknoOd: cas('oknoOd'),
      oknoDo: cas('oknoDo'),
      pravdepodobnost: j['pravdepodobnost'] as int?,
      sPosadkou: j['sPosadkou'] as bool? ?? false,
      kIss: j['kIss'] as bool? ?? false,
      prvniStupen: j['prvniStupen'] as String?,
      komentar: j['komentar'] as String?,
    );
  }
}

/// Celý soubor launches.json.
class SeznamStartu {
  static const verze = 1;
  final DateTime stazeno;
  final List<Start> starty;
  const SeznamStartu(this.stazeno, this.starty);

  Duration get stari => DateTime.now().difference(stazeno);

  Map<String, dynamic> toJson() => {
    'verze': verze,
    'stazeno': stazeno.toUtc().toIso8601String(),
    'zdroj': 'Launch Library 2, The Space Devs (thespacedevs.com)',
    'starty': [for (final s in starty) s.toJson()],
  };

  factory SeznamStartu.fromJson(Map<String, dynamic> j) => SeznamStartu(DateTime.parse(j['stazeno'] as String), [
    for (final s in j['starty'] as List) Start.fromJson(s as Map<String, dynamic>),
  ]);
}
