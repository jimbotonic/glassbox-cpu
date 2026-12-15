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
              'Stapelzeiger. Rechts: A, B, die ALU mit ihren Flags, der '
              'E/A-Port (Erweitert) und das Ausgaberegister.',
        ],
        [
          'Anzeige',
          'Unter der linken Spalte: was das Programm mit `OUT` ausgibt. '
              'Der rote Draht kommt vom Ausgaberegister.',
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
          'Schritt zurück (◂)',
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
        ['`OUT port`  `IN port`', 'Geräte (Kapitel 7).'],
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
      'Es gibt kein „Speichern über B“. Um an eine berechnete Adresse zu '
          'schreiben, kann das Programm den Operanden seines eigenen `STA` '
          'ändern: siehe das Programm „Bubblesort (selbstmodifizierend)“.',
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
          'Wählt die Zeile (0-7) für das nächste Byte.',
        ],
        [
          '4',
          'LED-Matrix, Pixel',
          'Die 8 LEDs der Zeile, Bit 7 links. Danach ist die nächste Zeile '
              'gewählt.',
        ],
        [
          '5',
          'Tastenfeld',
          'Der ASCII-Code der zuletzt gedrückten Taste, nur einmal lesbar. '
              '0, wenn keine Taste wartet.',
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
    ManualHeading('Echte Hardware'),
    ManualText(
      'Die Schaltfläche **Echte Hardware** im Bereich E/A-Geräte spiegelt '
      'die Geräte auf einen Arduino, ESP32, Raspberry Pi Pico oder '
      'Raspberry Pi, über USB oder WLAN: Das Programm steuert ein echtes '
      'LCD oder eine echte LED-Matrix.',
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
      ],
    ),
  ]),
];
