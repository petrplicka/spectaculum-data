// Stáhne nadcházející starty z Launch Library 2, převede je do formátu
// aplikace Spectaculum (lib/start.dart) a uloží jako launches.json.
//
// Spouští ho GitHub Actions každé 2 hodiny (.github/workflows/starty.yml).
// Ručně: dart bin/starty.dart verejne/launches.json
//
// Když zdroj neodpoví nebo vrátí nesmysl, skript skončí chybou a soubor
// nepřepíše. Na webu pak zůstane poslední dobrá verze.

import 'dart:convert';
import 'dart:io';

import '../lib/ll2.dart';

const _zdroj =
    'https://ll.thespacedevs.com/2.3.0/launches/upcoming/'
    '?limit=30&mode=detailed&hide_recent_previous=true';

Future<void> main(List<String> argumenty) async {
  final cil = File(argumenty.isEmpty ? 'verejne/launches.json' : argumenty.first);

  final klient = HttpClient()..userAgent = 'Spectaculum-data';
  final String text;
  try {
    final pozadavek = await klient.getUrl(Uri.parse(_zdroj));
    final odpoved = await pozadavek.close().timeout(const Duration(seconds: 60));
    text = await odpoved.transform(utf8.decoder).join();
    if (odpoved.statusCode != 200) {
      stderr.writeln('Launch Library 2 vrátila ${odpoved.statusCode}: '
          '${text.length > 300 ? text.substring(0, 300) : text}');
      exit(1);
    }
  } finally {
    klient.close();
  }

  final seznam = prevedLl2(jsonDecode(text) as Map<String, dynamic>, DateTime.now().toUtc());
  if (seznam.starty.isEmpty) {
    stderr.writeln('Ze zdroje nepřišel žádný start, soubor nechávám beze změny.');
    exit(1);
  }

  await cil.parent.create(recursive: true);
  await cil.writeAsString(const JsonEncoder.withIndent(' ').convert(seznam.toJson()));
  stdout.writeln('Uloženo ${seznam.starty.length} startů do ${cil.path}.');
}
