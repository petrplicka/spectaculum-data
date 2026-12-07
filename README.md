# Spectaculum – data o startech a dráhách družic

Veřejná data pro aplikaci Spectaculum:

- `launches.json` – přehled nadcházejících startů raket v češtině,
- `iss.tle` – dráha ISS (TLE) z [CelesTraku](https://celestrak.org/),
- `nove-druzice.json` – dráhy družic vypuštěných za posledních 30 dní
  z CelesTraku (aplikace z nich hledá vláčky Starlinku).

Dráhy družic se jen zrcadlí beze změny. Když CelesTrak neodpovídá, zůstane
na webu předchozí verze. Do repozitáře se neukládají.

- Zdroj: [Launch Library 2](https://thespacedevs.com/llapi) od The Space Devs.
- Každé 2 hodiny je stáhne úloha GitHub Actions (`.github/workflows/starty.yml`),
  převede je skriptem `bin/starty.dart` a zveřejní přes GitHub Pages.
- Aplikace tak nemusí posílat dotazy na Launch Library 2 z každého telefonu.

Když zdroj zrovna neodpovídá, úloha skončí chybou a na webu zůstane poslední
dobrá verze souboru.

## Pozor na kopie kódu

`lib/start.dart` a `lib/ll2.dart` jsou kopie souborů `lib/starty/start.dart`
a `lib/starty/ll2.dart` z aplikace. Když se v aplikaci změní, je potřeba je sem
zkopírovat znovu, jinak aplikace nepřečte nový formát.

## Ručně

```
dart bin/starty.dart verejne/launches.json
```
