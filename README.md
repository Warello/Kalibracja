# Kalibracja — mod do Cyberpunk 2077

Bez poziomów, bez punktów i bez perków do rozdania. V staje się lepszy tylko w tym, co faktycznie robi. Wszczepy (Kiroshi, wszczep dłoni, cyberdeck, układ nerwowy) „kalibrują się” do V: strzelanie z pistoletu poprawia pistolety, hakowanie poprawia hakowanie.

> Wersja testowa. Balans (ile trafień wytrzymują bossowie, ile V) jest jeszcze strojony.

## Co zmienia

- **Kalibracja zamiast poziomów.** Pięć ścieżek: broń palna (osobno każda klasa broni), netrunning, walka wręcz, skradanie, odruchy. Rośnie od trafień, unieszkodliwień, hakowania i przeżytego ostrzału, od 15% w górę. Zmienia rozrzut, odrzut, kołysanie i przeładowanie broni, a przy wyższych progach odblokowuje umiejętności z drzewka.
- **Doświadczenie i poziomy z gry są zablokowane.** Poziom i liczby obrażeń są ukryte, pasek HP V nie pokazuje liczb.
- **Trafienia w ludzi:** liczy się miejsce trafienia i przebicie (kaliber P kontra pancerz A). Głowa i serce zabijają, nogi powalają, ręka rozbraja. Przebity pancerz pęka.
- **Bossowie i maszyny mają budżet trafień.** Ile trafień wytrzymują, zależy od broni i strefy, nie od ukrytego poziomu: boss ok. 120 pełnych trafień z karabinu w tułów, mech 60, android 12, dron 6. Efekty (krwawienie, ogień, prąd) też liczą się z budżetu, a leczenie i regeneracja są o połowę słabsze. Cyberpsycho dostaje ×5 za trafienie w głowę.
- **V ma budżet trafień od pocisków:** ok. 10 pełnych trafień z karabinu w tułów. Pancerz z wszczepów daje klasę A. Walka wręcz i wybuchy działają jak w grze.

## Wymagania

Cyberpunk 2077 **2.5** (testowane na GOG, z Widmem Wolności). Inne wersje nie były sprawdzane.

| Mod | Wymagany | Testowana wersja |
|---|---|---|
| [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) | tak | 1.31.1 |
| [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511) | tak | 0.5.32 |
| [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) | tak | 1.21.4 |
| [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197) | tak | 1.12.2 |
| [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) | zalecany (log i okno testowe) | 1.38.1 |

## Instalacja

1. Pobierz repozytorium (**Code → Download ZIP**) i rozpakuj.
2. Skopiuj folder `r6` do głównego folderu gry (tam, gdzie są `bin`, `archive`, `r6`). Powstanie `r6\scripts\Kalibracja`.
3. Opcjonalnie, dla okna testowego w CET: skopiuj też folder `bin`. Powstanie `bin\x64\plugins\cyber_engine_tweaks\mods\KalibracjaDebug`.
4. Zrób kopię zapisów, uruchom grę i wczytaj zapis.

Mod był testowany na istniejących zapisach (nowa gra nie była sprawdzana). Perki z drzewka przejmuje mod: odblokowują się według kalibracji, nie według wydanych punktów.

## Okno testowe (CET)

Nakładka CET → okno **Kalibracja — debug**:

- nadpisanie kalibracji (np. 1,0) bez zmiany prawdziwej kalibracji w zapisie,
- przywoływanie bossów, mechów, dronów i androidów,
- wydawanie broni i amunicji,
- wybór dźwięku headshota.

To narzędzie do testów i psuje normalną rozgrywkę.

## Zgłaszanie problemów

Mod pisze dziennik do `bin\x64\plugins\cyber_engine_tweaks\gamelog.log` (wymaga CET). Linie `[Kalibracja]` opisują trafienia, kalibrację i walki z bossami. Przy problemie załącz ten plik i opisz, co się działo i o której. Przy awarii gry dołącz też najnowszy folder z `%LOCALAPPDATA%\REDEngine\ReportQueue`.

## Licencja

[MIT](LICENSE). Cyberpunk 2077 i jego zasoby należą do CD PROJEKT RED; repozytorium zawiera tylko kod moda.

## Odinstalowanie

Usuń `r6\scripts\Kalibracja` (i ewentualnie `mods\KalibracjaDebug` w CET). W zapisie zostaje tylko kilkanaście liczb kalibracji; zmiany statystyk mod nakłada przy każdym wczytaniu, więc po usunięciu przestają działać.
