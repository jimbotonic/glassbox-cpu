import 'manual_content.dart';

const ManualFrame manualFrameDe = ManualFrame(
  'BEDIENUNGSANLEITUNG',
  'So funktioniert GlassBox CPU, Kapitel für Kapitel',
  'Weiter',
  'Über',
);

const List<ManualChapter> manualDe = [
  ManualChapter('Erste Schritte', [
    ManualText(
      'GlassBox CPU ist ein kleiner Computer, dem man bei der Arbeit '
      'zusehen kann. Bei jedem Schritt zeigt er, welches Teil einen Wert '
      'auf den **Bus** legt (in **Blau**) und welches Teil ihn liest (in '
      '**Orange**). Nichts geschieht im Verborgenen.',
    ),
    ManualHeading('Das erste Programm in vier Schritten'),
    ManualList([
      'Rechts im Bereich **Programm** auf **Beispielprogramme** klicken '
          'und eines öffnen, zum Beispiel „Countdown ab 10“. Oder ein '
          'eigenes Programm eintippen.',
      'Auf **Assemblieren & laden** klicken. Der Assembler übersetzt den '
          'Text in Bytes und legt sie in den RAM, links.',
      'Ein paarmal auf **Schritt · Takt** klicken und die Leiste **Letzter '
          'Schritt** unter der oberen Leiste lesen: Sie sagt, was sich '
          'bewegt hat und warum.',
      'Auf **Start** klicken, damit der Takt läuft. Mit dem Regler '
          '**Takt** die Geschwindigkeit ändern.',
    ]),
    ManualHeading('Zwei Maschinen'),
    ManualText(
      'Der Schalter **Klassisch / Erweitert** oben wählt die Maschine. '
      '**Klassisch** ist der ursprüngliche 8-Bit-Computer auf dem '
      'Steckbrett: 16 Byte RAM und 11 Befehle, klein genug, um jedes Bit '
      'zu verfolgen. **Erweitert** hat 256 Byte, einen Stapel, '
      'Unterprogramme und Geräte: ein LCD, eine LED-Matrix und ein '
      'Tastenfeld. Ein Wechsel der Maschine löscht den RAM.',
    ),
    ManualHeading('Sprache und Bildschirm'),
    ManualText(
      'Der Schalter **EN / FR / DE** ändert die Sprache der ganzen '
      'Oberfläche, auch dieser Anleitung. Im Webbrowser bleibt die Wahl '
      'für den nächsten Besuch gespeichert.',
    ),
    ManualText(
      'Die Platine braucht ein Fenster von mindestens 1340 × 640 Pixeln. '
      'Auf einem breiten Bildschirm (ab etwa 1900 Pixeln) erhalten die '
      'Geräte der erweiterten CPU eine eigene Spalte, und alles ist auf '
      'einmal sichtbar.',
    ),
  ]),

  ManualChapter('Die Platine', [
    ManualImage(
      'assets/manual/de/board.png',
      'Die erweiterte CPU spielt Snake in der Detailansicht: RAM, Datenpfad mit Mikrocode, Anzeige und E/A-Geräte, und das Programm.',
    ),
    ManualText('Von oben nach unten und von links nach rechts:'),
    ManualTable(
      ['Teil', 'Was es zeigt'],
      [
        [
          'Obere Leiste',
          'Die Steuerung und der Takt, dann die Maschine (Klassisch / '
              'Erweitert), die Ansicht (Einfach / Detailliert), die Sprache, '
              'diese Anleitung (?) und „Über GlassBox CPU“ (i).',
        ],
        [
          'Letzter Schritt',
          'Was der letzte Taktzyklus getan hat, in Worten, z. B. '
              '`RAM[0xE] = 0x07 → bus → A`, und was der nächste tun wird.',
        ],
        [
          'RAM',
          'Jedes Byte des Speichers. Das Byte, das die CPU auswählt (MAR), '
              'ist hervorgehoben. PC und, bei Erweitert, SP markieren, wohin '
              'Programmzähler und Stapelzeiger zeigen. Auf ein Byte klicken, '
              'um es zu ändern.',
        ],
        [
          'Register',
          'Auf beiden Seiten des Busses. Links: Programmzähler, '
              'Speicheradresse, RAM, Befehl und, bei Erweitert, '
              'Stapelzeiger und Timer. Rechts: A, B, die ALU mit ihren Flags, der '
              'E/A-Port (Erweitert) und das Ausgaberegister.',
        ],
        [
          'Anzeige',
          'Was das Programm mit `OUT` ausgibt. Bei Klassisch unter der '
              'linken Spalte, mit rotem Draht vom Ausgaberegister; bei '
              'Erweitert oben über den E/A-Geräten.',
        ],
        [
          'E/A-Geräte',
          'Nur bei Erweitert: LCD, LED-Matrix und Tastenfeld (Kapitel 7). '
              'Auf breiten Bildschirmen in einer eigenen Spalte, sonst unter '
              'den Registern.',
        ],
        [
          'Mikrocode',
          'Nur in der detaillierten Ansicht: die Schritte des aktuellen '
              'Befehls, der aktuelle Schritt hervorgehoben, und jedes '
              'Steuersignal.',
        ],
        [
          'Programm',
          'Der Editor und seine Schaltflächen. Darunter das '
              'Assembler-Protokoll oder der ganze Kommentar der Zeile, in '
              'der der Cursor steht.',
        ],
      ],
    ),
    ManualHeading('Farben'),
    ManualList([
      '**Blau**: treibt den Bus. Das kann bei jedem Schritt nur ein Teil.',
      '**Orange**: liest den Bus. Das können mehrere Teile.',
      '**Gelb**: der Bus selbst und Zähler, die um eins hoch- oder '
          'herunterzählen.',
    ]),
    ManualHeading('Einfache und detaillierte Ansicht'),
    ManualText(
      '**Einfach** blendet den Mikrocode und die Signalnamen aus. '
      '**Detailliert** zeigt sie: Diese Ansicht lohnt sich, sobald der '
      'Ablauf von Holen und Ausführen vertraut ist.',
    ),
  ]),

  ManualChapter('Ausführen und Fehlersuche', [
    ManualTable(
      ['Steuerung', 'Was sie tut'],
      [
        [
          'Schritt zurück (◄)',
          'Macht den letzten Schritt rückgängig, bis zu 2000 Schritte '
              'zurück. Auch die Geräte werden wiederhergestellt.',
        ],
        ['Schritt · Takt', 'Ein Taktzyklus: eine Zeile des Mikrocodes.'],
        ['Schritt · Befehl', 'Führt den Rest des aktuellen Befehls aus.'],
        ['Start / Pause', 'Läuft bis zu einem Haltepunkt oder `HLT`.'],
        [
          'Bis Cursor',
          'Läuft bis zum Befehl in der Editorzeile, in der der Cursor '
              'steht.',
        ],
        [
          'Reset',
          'Startet das geladene Programm neu: Der RAM kehrt zum Programm '
              'zurück, wie es geladen wurde, die Register auf 0.',
        ],
        [
          'Takt',
          'Von 0,25 bis 1000 Zyklen pro Sekunde. Bei 2 Hz lässt sich alles '
              'gut mitverfolgen.',
        ],
        [
          'Takte · Befehle · Zeit',
          'Gezählt seit dem letzten Reset. Die Zeit ist Taktzeit: Jeder Takt '
              'zählt eine Periode bei der Geschwindigkeit, mit der er lief. '
              'Schritt zurück macht sie mit rückgängig.',
        ],
        [
          'Interrupts Aus / An',
          'Nur bei Erweitert: baut die Interrupt-Hardware ein (Kapitel 8). '
              'Umschalten startet das Programm neu.',
        ],
      ],
    ),
    ManualHeading('Takte und Befehle'),
    ManualText(
      'Jeder Befehl beginnt mit denselben zwei Takten, dem **Holen**: '
      '`T0` kopiert den Programmzähler ins Speicheradressregister, `T1` '
      'lädt das Befehlsregister und erhöht den Programmzähler um 1. Die '
      'nächsten Takte, ab `T2`, sind das **Ausführen** des Befehls. Ein Befehl '
      'endet nach seinem letzten Schritt, kurze Befehle brauchen also '
      'weniger Takte.',
    ),
    ManualHeading('Haltepunkte'),
    ManualText(
      'In den Rand des Editors links neben einem Befehl klicken, um einen '
      'Haltepunkt zu setzen oder zu entfernen. **Start** hält vor diesem '
      'Befehl an.',
    ),
    ManualHeading('Taktgeschwindigkeit'),
    ManualText(
      'Der **Takt**-Regler reicht von 0,25 Hz, um jedem Schritt zu '
      'folgen, bis 10 kHz. Spiele und Echtzeitprogramme sind für eine '
      'Geschwindigkeit geschrieben, denn ihr Timer zählt Takte: Snake, '
      'der DSKY oder die Stoppuhr stellen den Takt beim Öffnen auf 1 kHz, '
      'die Tastenfeld-Programme auf 200 Hz. Ab 50 Hz ist ein Lauf zu '
      'schnell, um jedem Takt zu folgen: Die Platine wird 3-mal pro '
      'Sekunde aktualisiert, Anzeige und Geräte laufen live, und der '
      'Streifen **Letzter Schritt** sagt es. Pausieren oder schrittweise '
      'ausführen, um jeden Takt wieder zu sehen.',
    ),
    ManualText(
      'Tastenfeld oder DSKY anklicken, dann auf dem Computer tippen: Die '
      'Tasten gehen an dieses Gerät. Snake nimmt auch die Pfeiltasten, '
      'auf seinen Tasten 2, 4, 6 und 8 gezeigt. Tasten, die schneller '
      'getippt werden, als das Programm sie liest, warten, bis zu 8, und '
      'werden der Reihe nach gelesen.',
    ),
  ]),

  ManualChapter('Programme schreiben', [
    ManualText(
      'Ein Befehl pro Zeile. Ein Semikolon beginnt einen Kommentar. Groß- '
      'oder Kleinschreibung spielt keine Rolle.',
    ),
    ManualCode(
      '; Count down from 5\n'
      '.equ START 5 ; a constant\n'
      'loop:  LDA n       ; a label\n'
      '       OUT\n'
      '       SUB one\n'
      '       STA n\n'
      '       JZ  done    ; jump ahead\n'
      '       JMP loop\n'
      'done:  HLT\n'
      'n:     .db START   ; data\n'
      'one:   .db 1',
    ),
    ManualTable(
      ['Schreibweise', 'Bedeutung'],
      [
        ['`42`  `0x2A`  `0b101010`', 'Dezimal, hexadezimal, binär.'],
        ["`'A'`", 'Ein Zeichen: sein Code, 65.'],
        ['`#5`', 'Ein Direktwert. Das `#` ist freiwillig.'],
        ['`loop:`', 'Ein Label: die Adresse des nächsten Bytes.'],
        ['`.equ NAME 5`', 'Eine Konstante. Belegt keinen Platz im RAM.'],
        [
          '`.db 1, 2, "HI", 0`',
          'Bytes im RAM: Zahlen, Zeichen, Zeichenketten, Labels.',
        ],
        [
          '`name+1`  `name-1`',
          'Ein Name plus oder minus eine Zahl, z. B. das Operandenbyte '
              'eines Befehls mit Label.',
        ],
      ],
    ),
    ManualText(
      'In Zeichenketten stehen `\\n`, `\\t`, `\\0`, `\\\\` und `\\"` für '
      'einen Zeilenumbruch, einen Tabulator, ein Null-Byte, einen '
      'Backslash und ein Anführungszeichen. In einem Befehl ein '
      'Leerzeichen als `32` oder `0x20` schreiben.',
    ),
    ManualHeading('Kommentare'),
    ManualText(
      'Eine lange Erklärung kann in Kommentarzeilen direkt über ihrem '
      'Befehl stehen. Steht der Cursor auf diesem Befehl, erscheint der '
      'ganze Kommentar unter dem Editor. Die Beispielprogramme sind so '
      'geschrieben, mit Zeilen von höchstens 36 Zeichen.',
    ),
    ManualHeading('Listing und Fehler'),
    ManualText(
      'Nach dem Assemblieren zeigt jede Zeile ihre Adresse. Mit der Maus '
      'darauf zeigen, um ihre Bytes zu sehen. Ein Fehler erscheint mit '
      'seiner Zeilennummer im **Assembler-Protokoll**, und die Zeile wird '
      'im Rand rot.',
    ),
    ManualText(
      'Die Schaltfläche **Befehlssatz** listet jeden Befehl der aktuellen '
      'Maschine auf, mit Beispielen.',
    ),
  ]),

  ManualChapter('Die klassische CPU', [
    ManualText(
      'Die klassische CPU ist der 8-Bit-Steckbrett-Computer von Ben Eater. '
      'Jeder Befehl ist ein Byte: ein 4-Bit-**Opcode** und ein '
      '4-Bit-**Operand**. Adressen und Direktwerte gehen also von 0 bis 15.',
    ),
    ManualTable(
      ['Register', 'Aufgabe'],
      [
        ['A', 'Der Akkumulator: Die meisten Befehle arbeiten mit ihm.'],
        ['B', 'Der zweite Eingang des Addierers, aus dem RAM geladen.'],
        ['PC', 'Programmzähler: Adresse des nächsten Befehls.'],
        ['MAR', 'Speicheradressregister: welches RAM-Byte ausgewählt ist.'],
        ['IR', 'Befehlsregister: der Befehl, der gerade läuft.'],
        ['OUT', 'Ausgaberegister, auf der Anzeige zu sehen.'],
      ],
    ),
    ManualHeading('Flags'),
    ManualList([
      '**Z** (Null) wird gesetzt, wenn das Ergebnis 0 ist.',
      '**C** (Übertrag) wird gesetzt, wenn eine Addition über 255 hinausgeht '
          'oder eine Subtraktion unter 0 fällt (ein Borgen: A war kleiner).',
      'Nur `ADD` und `SUB` ändern die Flags. `LDA`, `LDI` und `STA` behalten '
          'sie, so kann ein Sprung ein Ergebnis noch prüfen, nachdem es '
          'gespeichert wurde.',
    ]),
    ManualText(
      'Das Programm „Überlauf (200 + 100)“ ausprobieren: Der Addierer '
      'behält die unteren 8 Bits, also 44, und das Übertrags-Flag hält die '
      '256 fest, die nicht hineingepasst haben.',
    ),
  ]),

  ManualChapter('Die erweiterte CPU', [
    ManualText(
      'Die erweiterte CPU behält die klassische Maschine und baut sie aus: '
      '256 Byte RAM sowie Programmzähler, Speicheradresse und Stapelzeiger '
      'mit 8 Bit. Der Opcode ist ein ganzes Byte. Braucht ein Befehl eine '
      'Adresse oder einen Wert, folgt ihm ein zweites Byte, sein '
      '**Operand**. Direktwerte gehen von -128 bis 255.',
    ),
    ManualHeading('Was neu ist'),
    ManualTable(
      ['Befehle', 'Zweck'],
      [
        ['`LDB addr`', 'B aus dem RAM laden.'],
        ['`ADI val`  `SBI val`', 'Einen Wert addieren oder subtrahieren.'],
        ['`AND`  `OR`  `XOR addr`', 'Bitweise Operationen; sie löschen C.'],
        [
          '`CMP addr`',
          'Vergleichen: setzt die Flags wie `SUB`, A bleibt unverändert.',
        ],
        [
          '`SHL`  `SHR`',
          'A um ein Bit schieben; das hinausgeschobene Bit geht nach C.',
        ],
        ['`JNZ`  `JNC addr`', 'Springen, wenn Z oder C gelöscht ist.'],
        ['`PUSH`  `POP`', 'A auf dem Stapel sichern und wiederherstellen.'],
        ['`CALL addr`  `RET`', 'Unterprogramme.'],
        [
          '`LDA [B]`',
          'Von der Adresse laden, die in B steht: Arrays, Zeichenketten.',
        ],
        [
          '`STA [B]`',
          'A an die Adresse speichern, die in B steht: ein Array füllen.',
        ],
        ['`OUT port`  `IN port`', 'Geräte (Kapitel 7).'],
        ['`STT`  `LDT`', 'Der Timer (Kapitel 8).'],
        ['`EI`  `DI`  `RTI`', 'Interrupts, eingeschaltet (Kapitel 8).'],
      ],
    ),
    ManualHeading('Gut zu wissen'),
    ManualList([
      'Die ALU arbeitet immer mit A und B: `ADD`, `CMP`, `ADI` und die '
          'anderen **überschreiben also B**.',
      'Nur ALU-Befehle ändern die Flags. `LDA`, `LDI`, `STA`, `POP` und '
          '`IN` behalten sie: Nach `IN` den Wert mit `CMP` prüfen.',
      'Nach `CMP x` bedeutet **C = 1**, dass A < x ist, und **Z = 1**, '
          'dass A = x ist.',
      'Der Stapel beginnt bei 0xFF und wächst nach unten. Programm und '
          'Daten darunter halten.',
      'B kann eine Adresse enthalten: einen **Zeiger**. `LDA [B]` liest '
          'über ihn, `STA [B]` schreibt über ihn. „Bubblesort“ zeigt den '
          'anderen Weg: Ein Programm kann den Operanden seines eigenen `STA` '
          'ändern.',
    ]),
    ManualCode(
      '; CALL saves the return\n'
      '; address on the stack\n'
      '        LDI 7\n'
      '        CALL double\n'
      '        OUT           ; 14\n'
      '        HLT\n'
      'double: STA tmp\n'
      '        ADD tmp       ; A + A\n'
      '        RET\n'
      'tmp:    .db 0',
    ),
  ]),

  ManualChapter('E/A-Geräte', [
    ManualText(
      'Im Modus Erweitert sendet `OUT port` A an ein Gerät, und `IN port` '
      'liest ein Gerät nach A. Einfaches `OUT` ist Port 0, die Anzeige.',
    ),
    ManualTable(
      ['Port', 'Gerät', 'Zweck'],
      [
        ['0', 'Anzeige', '`OUT` oder `OUT 0`.'],
        [
          '1',
          'LCD, Befehle',
          '`0x38` 2 Zeilen, `0x0C` Anzeige an, `0x01` löschen, `0x80` + '
              'Spalte für Zeile 1, `0xC0` + Spalte für Zeile 2, `0x40` '
              'eigene Zeichen.',
        ],
        [
          '2',
          'LCD, Zeichen',
          'Ein Zeichen am Cursor; der Cursor rückt nach rechts.',
        ],
        [
          '3',
          'LED-Matrix, Zeile',
          'Wählt die 8 × 8-Zeile (0-7) für das nächste Byte.',
        ],
        [
          '4',
          'LED-Matrix, Pixel',
          'Die 8 Pixel der Zeile, Bit 7 links; jedes Pixel lässt 2 × 2 LEDs '
              'leuchten. Danach ist die nächste Zeile gewählt.',
        ],
        [
          '5',
          'Tastenfeld',
          'Der ASCII-Code der ältesten ungelesenen Taste: bis zu 8 Tastendrücke '
              'warten und werden je einmal, der Reihe nach, gelesen. 0, wenn '
              'keine Taste wartet.',
        ],
        [
          '6',
          'Summer',
          'Ein Ton bis zum nächsten: 0 ist still, 60 das mittlere C (C4), 69 '
              'das A mit 440 Hz; ein Schritt ist ein Halbton. Hörbar in der '
              'Web-Version.',
        ],
        [
          '7',
          'LED-Matrix, Adresse',
          'Wählt das Byte (0-31) für das nächste Pixelbyte.',
        ],
        [
          '8',
          'LED-Matrix, 16 × 16',
          '8 LEDs, Bit 7 links. Danach ist das nächste Byte gewählt.',
        ],
        [
          '9',
          'DSKY, Ziffer',
          'Wählt eine der 24 Ziffern: PROG 0-1, VERB 2-3, NOUN 4-5, dann R1 '
              '6-11, R2 12-17 und R3 18-23. `IN 9` liest sie zurück.',
        ],
        [
          '10',
          'DSKY, Daten',
          "`'0'`-`'9'`, `'+'`, `'-'` oder ein Leerzeichen für diese Ziffer. "
              'Danach ist die nächste Ziffer gewählt.',
        ],
        [
          '11',
          'DSKY, Lampen',
          'Ein Bit pro Lampe: 7 RESTART, 6 PROG, 5 GIMBAL LOCK, 4 TEMP, 3 OPR '
              'ERR, 2 KEY REL, 1 NO ATT, 0 UPLINK ACTY.',
        ],
        [
          '12',
          'DSKY, Tasten',
          "`IN`: die älteste ungelesene Taste (bis zu 8 warten): `'0'`-`'9'`, `'V'` VERB, "
              "`'N'` NOUN, `'E'` ENTR, `'R'` RSET, `'C'`, `'P'`, `'K'`, "
              "`'+'`, `'-'`; 0 wenn keine. `OUT`: 1 schaltet COMP ACTY ein, 2 "
              'lässt VERB und NOUN blinken, 4 erlaubt den Tasten-Interrupt, '
              '0x80 löscht alle Ziffern.',
        ],
      ],
    ),
    ManualText(
      'Das LCD startet ausgeschaltet, wie der echte HD44780: zuerst `0x38` '
      'und `0x0C` senden.',
    ),
    ManualCode(
      '; Show each key on the LCD\n'
      '        LDI 0x38      ; 2 lines\n'
      '        OUT 1\n'
      '        LDI 0x0C      ; display on\n'
      '        OUT 1\n'
      'wait:   IN  5         ; key or 0\n'
      '        ; IN sets no flags\n'
      '        CMP zero\n'
      '        JZ  wait\n'
      '        OUT 2         ; show it\n'
      '        JMP wait\n'
      'zero:   .db 0',
    ),
    ManualText(
      'Die Matrix hat 16 × 16 LEDs und zwei Zugänge. Die Ports 3 und 4 '
      'zeichnen 8 × 8 Pixel, Zeile für Zeile; jedes Pixel lässt ein Quadrat '
      'aus 2 × 2 LEDs leuchten. Die Ports 7 und 8 erreichen jede LED: Die '
      'Matrix ist dann ein Videospeicher aus 32 Bytes, zwei pro Zeile, die '
      'linke Hälfte zuerst. Die LED in Zeile z, Spalte s liegt in Byte '
      '(16z + s) / 8, bei Bit 7 − s % 8: Drei `SHR` ergeben das Byte. '
      '`IN 8` liest das gewählte Byte zurück.',
    ),
    ManualCode(
      '; Light the LED at row 5, column 9\n'
      '        LDI 11        ; (5*16+9)/8\n'
      '        OUT 7         ; select byte 11\n'
      '        LDI 0x40      ; bit 7-9%8 = 6\n'
      '        OUT 8\n'
      '        HLT',
    ),
    ManualImage(
      'assets/manual/de/snake.png',
      'Die Geräte von Snake: Nur die, die das Programm nutzt, werden gezeigt, und die LED-Matrix nimmt die Höhe, die die anderen lassen.',
    ),
    ManualText(
      'Der **DSKY** ist der Anzeige und Tastatur des Apollo Guidance '
      'Computer nachempfunden: PROG, VERB und NOUN, drei Register aus '
      'Vorzeichen und fünf Ziffern, acht Lampen und 19 Tasten. Wähle eine '
      'Ziffer an Port 9 und schreibe dann Zeichen an Port 10: Jedes rückt '
      'zur nächsten Ziffer, ein Register braucht also sechs Schreibvorgänge. '
      'Klick den DSKY an, um darauf zu tippen: V, N, Ziffern, + und −, C, P, '
      'K, Eingabe und R. Mit Bit 2 von Port 12 und dem Schalter Interrupts '
      'ruft eine Taste die Routine bei 0x14 auf, wie das Tastenfeld.',
    ),
    ManualCode(
      '; VERB 16 on the DSKY\n'
      '        LDI 2         ; VERB: digits 2-3\n'
      '        OUT 9\n'
      "        LDI '1'\n"
      '        OUT 10        ; then digit 3\n'
      "        LDI '6'\n"
      '        OUT 10\n'
      '        LDI 0x40      ; the PROG lamp\n'
      '        OUT 11\n'
      '        HLT',
    ),
    ManualImage(
      'assets/manual/de/dsky.png',
      'Das DSKY-Programm nach VERB 16 NOUN 36 ENTR: Die Missionsuhr zählt in R3, in Hundertstelsekunden.',
    ),
    ManualImage(
      'assets/manual/de/alarm1202.png',
      'Der Alarm 1202: der kompakte DSKY neben Matrix und Summer. PROG und RESTART leuchten, und V05 N09 blinkt mit 01202 in R1.',
    ),
    ManualHeading('Echte Hardware'),
    ManualText(
      'Die Schaltfläche **Echte Hardware** im Bereich E/A-Geräte spiegelt '
      'die Geräte auf einen Arduino, ESP32, Raspberry Pi Pico oder '
      'Raspberry Pi, über USB oder WLAN: Das Programm steuert ein echtes '
      'LCD oder eine echte LED-Matrix.',
    ),
  ]),

  ManualChapter('Timer und Interrupts', [
    ManualText(
      'Die erweiterte CPU hat einen Hardware-**Timer**, unter dem '
      'Stapelzeiger gezeichnet. Ein Programm kann auf ihn warten, indem es '
      'ihn liest, oder ihn mit eingeschalteten **Interrupts** selbst eine '
      'Routine aufrufen lassen.',
    ),
    ManualHeading('Der Timer'),
    ManualTable(
      ['Befehl', 'Zweck'],
      [
        [
          '`STT`',
          'Den Timer aus A laden. Er zählt pro Takt eins herunter; 0 hält '
              'ihn an.',
        ],
        ['`LDT`', 'Den Timer nach A kopieren. Die Flags bleiben.'],
      ],
    ),
    ManualText(
      'Geht der Timer von 1 auf 0, stellt er eine **Anforderung**, zu sehen '
      'im TIMER-Feld; das nächste `STT` löscht sie. Der Timer zählt Takte, '
      'keine Sekunden: Ein Programm läuft bei jeder Taktgeschwindigkeit '
      'gleich. Ohne Interrupts **fragt** das Programm ab: Es liest den '
      'Timer, bis er 0 ist.',
    ),
    ManualCode(
      '; Count to 5, one step every\n'
      '; 20 cycles, by polling\n'
      'loop:   LDI 20\n'
      '        STT           ; timer = 20\n'
      'wait:   LDT           ; A = timer\n'
      '        CMP zero      ; LDT keeps the flags\n'
      '        JNZ wait\n'
      '        LDA n\n'
      '        ADI 1\n'
      '        STA n\n'
      '        OUT\n'
      '        CMP five\n'
      '        JNZ loop\n'
      '        HLT\n'
      'n:      .db 0\n'
      'zero:   .db 0\n'
      'five:   .db 5',
    ),
    ManualHeading('Interrupts'),
    ManualText(
      'Oben in der Leiste **Interrupts** auf **An** stellen (nur '
      'Erweitert). Die CPU bekommt das **I**-Flag, drei Befehle und die '
      'Interrupt-Folge. Ausgeschaltet sind `EI`, `DI` und `RTI` '
      'Assemblerfehler. Umschalten startet das Programm neu.',
    ),
    ManualTable(
      ['Befehl', 'Zweck'],
      [
        ['`EI`', 'I = 1: Interrupts erlaubt.'],
        ['`DI`', 'I = 0: Interrupts gesperrt; Anforderungen warten.'],
        [
          '`RTI`',
          'Rückkehr aus einer Routine: erst die Flags, dann PC vom Stapel. '
              '7 Takte.',
        ],
      ],
    ),
    ManualList([
      'Ein Interrupt kommt nur **zwischen zwei Befehlen**, und nur bei '
          'I = 1. Nach Reset ist I 0: Kein Programm wird vor seinem `EI` '
          'unterbrochen.',
      'Die **Interrupt-Folge** (INT) ersetzt das nächste Holen. In 5 '
          'Takten legt sie PC und die Flags auf den Stapel, setzt I auf 0 '
          'und springt zur Routine. Sie zählt nicht als Befehl.',
      'Zwei Quellen mit je einer Routine: der **Timer** bei 0x10, die '
          '**Tastatur** bei 0x14. Fragen beide, kommt der Timer zuerst. '
          'Eine Routine platziert `.org 0x10`. Mit beiden Routinen beginnt '
          'die bei 0x10 mit `JMP`: Nur 4 Bytes trennen sie.',
      'Die Tastatur fordert erst nach `OUT 5` mit 1 an (0 schaltet ab). '
          'Ihre Anforderung endet, wenn `IN 5` die Taste liest.',
      'Interrupts verschachteln sich nicht: I bleibt in der Routine 0, bis '
          '`RTI` es zurückholt.',
    ]),
    ManualHeading('Gesichert wie beim 6502'),
    ManualText(
      'GlassBox folgt der Konvention des **6502**, der CPU von Apple II und '
      'Commodore 64: Bei einem Interrupt sichert die Hardware den '
      'Programmzähler **und die Flags**. Zuerst kommt PC auf den Stapel, '
      'dann das Flag-Byte; `RTI` holt sie in umgekehrter Reihenfolge '
      'zurück. Im Flag-Byte steht C in Bit 0, Z in Bit 1 und I in Bit 2, '
      'wie beim 6502. Ein Unterschied: Bei GlassBox heißt I = 1 Interrupts '
      '**erlaubt**, beim 6502 gesperrt.',
    ),
    ManualText(
      'Warum die Flags? Ein Interrupt kann zwischen ein `CMP` und das `JZ` '
      'fallen, das sein Ergebnis liest. Die Routine ändert Z mit ihrem '
      'eigenen `ADI` oder `CMP`; ohne gesicherte Flags entschiede das `JZ` '
      'nach dem Ergebnis der Routine. A und B werden nicht gesichert: Eine '
      'Routine, die sie benutzt, sichert sie zuerst (`STA` oder `PUSH`) und '
      'stellt sie vor `RTI` wieder her. Der Z80 sichert nur PC und '
      'überlässt die Flags der Routine.',
    ),
    ManualCode(
      '; Every 40 cycles the timer calls\n'
      '; tick; the main loop counts on\n'
      'start:  LDA delay\n'
      '        STT           ; timer = 40\n'
      '        EI            ; I = 1\n'
      'main:   LDA work\n'
      '        ADI 1\n'
      '        STA work\n'
      '        JMP main\n'
      '        .org 0x10     ; timer handler\n'
      'tick:   STA saveA     ; save A\n'
      '        LDA ticks\n'
      '        ADI 1\n'
      '        STA ticks\n'
      '        OUT\n'
      '        LDA delay\n'
      '        STT           ; again in 40\n'
      '        LDA saveA     ; restore A\n'
      '        RTI           ; flags, then PC\n'
      'delay:  .db 40\n'
      'ticks:  .db 0\n'
      'work:   .db 0\n'
      'saveA:  .db 0',
    ),
    ManualText(
      'In der Ansicht Detailliert zeigt der Mikrocode die Schritte von INT '
      'und, mit Interrupts, die Zeilen T6 und T7, die `RTI` braucht. Das '
      'FLAGS-Feld zeigt I und den Interrupt-Zustand: keine Anforderung, '
      'eine Anforderung, die auf I = 1 wartet, der nächste Interrupt oder '
      'der laufende INT-Schritt.',
    ),
  ]),

  ManualChapter('Beispielprogramme', [
    ManualText(
      'Im Bereich Programm auf **Beispielprogramme** klicken. Beim Öffnen '
      'eines Programms wechselt die App zu seiner Maschine; dann auf '
      '**Assemblieren & laden** klicken. Eine mögliche Reihenfolge:',
    ),
    ManualTable(
      ['Kategorie', 'Was man lernt'],
      [
        ['Einstieg', 'Holen und Ausführen, `OUT`, Sprünge.'],
        ['Arithmetik', 'Binär addieren, Überlauf und Übertrag.'],
        ['Kontrollfluss', 'Schleifen, Bedingungen, Labels.'],
        ['Muster', 'Wiederholungen und Folgen.'],
        [
          'Erweiterte CPU',
          'Direktwerte, Zeichenketten, der Stapel, Unterprogramme, '
              'Schiebebefehle.',
        ],
        ['E/A-Geräte', 'Das LCD, die LED-Matrix und das Tastenfeld ansteuern.'],
        [
          'Algorithmen',
          'Binär nach dezimal, Caesar-Verschlüsselung, Bubblesort.',
        ],
        [
          'Spiele & Projekte',
          'Ein Zahlenschloss, Zahlenraten und die Mondlandung von Apollo 11.',
        ],
      ],
    ),
    ManualText(
      'Jedes Programm erklärt sich in seinen Kommentaren selbst. Einen Wert '
      'ändern, neu assemblieren und schauen, was passiert: So lernt man am '
      'besten.',
    ),
  ]),

  ManualChapter('Glossar', [
    ManualTable(
      ['Begriff', 'Bedeutung'],
      [
        [
          'Bus',
          'Die 8 gemeinsamen Leitungen, die bei jedem Schritt ein Byte von '
              'einem Teil zu einem anderen bringen.',
        ],
        ['Taktzyklus', 'Ein Schritt der CPU: eine Zeile des Mikrocodes.'],
        [
          'Holen',
          'Die ersten zwei Takte jedes Befehls: ihn aus dem RAM lesen.',
        ],
        ['Opcode', 'Die Zahl, die sagt, welcher Befehl es ist.'],
        ['Operand', 'Die Adresse oder der Wert, mit dem der Befehl arbeitet.'],
        ['Direktwert', 'Ein Wert, der direkt im Befehl steht.'],
        [
          'Flag',
          'Ein Bit, das etwas über das letzte Ergebnis festhält: Null, '
              'Übertrag.',
        ],
        [
          'Mikrocode',
          'Die Steuersignale, die in jedem Takt eines Befehls eingeschaltet '
              'sind.',
        ],
        [
          'Steuersignal',
          'Ein Draht, der einem Teil sagt, was es tun soll, z. B. `AI`: A '
              'liest den Bus.',
        ],
        [
          'Stapel (Stack)',
          'RAM, der nach dem Prinzip „zuletzt hinein, zuerst heraus“ '
              'genutzt wird, für `PUSH`, `POP`, `CALL`.',
        ],
        ['Port', 'Eine nummerierte Verbindung zu einem Gerät.'],
        [
          'Interrupt',
          'Eine Anforderung, bei der die CPU zwischen zwei Befehlen eine '
              'Routine ausführt und dann dorthin zurückkehrt, wo sie war.',
        ],
      ],
    ),
  ]),
];
