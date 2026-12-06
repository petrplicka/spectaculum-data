# Spectaculum – data o startech

Veřejná data pro aplikaci Spectaculum: přehled nadcházejících startů raket
v češtině, soubor `launches.json`.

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
