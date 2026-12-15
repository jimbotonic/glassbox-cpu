import 'manual_content.dart';

const ManualFrame manualFrameFr = ManualFrame(
  'MODE D’EMPLOI',
  'Utiliser GlassBox CPU, chapitre par chapitre',
  'Suivant',
  'À propos',
);

const List<ManualChapter> manualFr = [
  ManualChapter('Premiers pas', [
    ManualText(
      'GlassBox CPU est un petit ordinateur que l’on peut regarder '
      'travailler. À chaque étape, il montre quelle partie met une valeur '
      'sur le **bus** (en **bleu**) et quelle partie la lit (en '
      '**orange**). Rien ne se passe en cachette.',
    ),
    ManualHeading('Un premier programme en quatre étapes'),
    ManualList([
      'Dans le panneau **Programme** à droite, cliquer sur **Programmes '
          'intégrés** et en ouvrir un, par exemple « Compte à rebours depuis '
          '10 ». Ou écrire son propre programme.',
      'Cliquer sur **Assembler et charger**. L’assembleur transforme le '
          'texte en octets et les place dans la RAM, à gauche.',
      'Cliquer plusieurs fois sur **Pas · cycle** et lire la bande '
          '**Dernière étape** sous la barre du haut : elle dit ce qui a '
          'bougé et pourquoi.',
      'Cliquer sur **Lancer** pour laisser tourner l’horloge. Régler sa '
          'vitesse avec le curseur **Horloge**.',
    ]),
    ManualHeading('Deux machines'),
    ManualText(
      'Le sélecteur **Classique / Étendu**, en haut, choisit la machine. '
      '**Classique** est l’ordinateur 8 bits d’origine, monté sur plaque '
      'd’essai : 16 octets de RAM et 11 instructions, assez petit pour '
      'suivre chaque bit. **Étendu** a 256 octets, une pile, des '
      'sous-programmes et des périphériques : un écran LCD, une matrice de '
      'LED et un clavier. Changer de machine efface la RAM.',
    ),
    ManualHeading('Langue et écran'),
    ManualText(
      'Le sélecteur **EN / FR / DE** change la langue de toute '
      'l’interface, ce mode d’emploi compris. Dans un navigateur web, le '
      'choix est gardé pour la prochaine visite.',
    ),
    ManualText(
      'La carte demande une fenêtre d’au moins 1340 × 640 pixels. Sur un '
      'écran large (environ 1900 pixels et plus), les périphériques du '
      'mode Étendu ont leur propre colonne et tout est visible d’un coup.',
    ),
  ]),

  ManualChapter('La carte', [
    ManualImage(
      'assets/manual/fr/board.png',
      'Le CPU Étendu qui joue à Snake, en vue Détaillée : la RAM, le chemin de données avec le microcode, l’afficheur et les périphériques E/S, et le programme.',
    ),
    ManualText('De haut en bas et de gauche à droite :'),
    ManualTable(
      ['Partie', 'Ce qu’elle montre'],
      [
        [
          'Barre du haut',
          'Les commandes et l’horloge, puis la machine (Classique / '
              'Étendu), la vue (Simple / Détaillé), la langue, ce mode '
              'd’emploi (?) et À propos (i).',
        ],
        [
          'Dernière étape',
          'Ce qu’a fait le dernier cycle d’horloge, en mots, par exemple '
              '`RAM[0xE] = 0x07 → bus → A`, et ce que fera le suivant.',
        ],
        [
          'RAM',
          'Chaque octet de la mémoire. L’octet sélectionné par le CPU (MAR) '
              'est mis en évidence ; PC et, en mode Étendu, SP marquent où '
              'pointent le compteur de programme et le pointeur de pile. '
              'Cliquer sur un octet pour le modifier.',
        ],
        [
          'Registres',
          'De chaque côté du bus : à gauche, compteur de programme, '
              'adresse mémoire, RAM, instruction et, en mode Étendu, '
              'pointeur de pile et minuterie ; à droite, A, B, l’UAL avec ses '
              'indicateurs, le port E/S (Étendu) et le registre de sortie.',
        ],
        [
          'Afficheur',
          'Ce que le programme affiche avec `OUT`. En Classique, sous la '
              'colonne de gauche, avec un fil rouge depuis le registre de '
              'sortie ; en Étendu, en tête des périphériques E/S.',
        ],
        [
          'Périphériques E/S',
          'Mode Étendu seulement : écran LCD, matrice de LED et clavier '
              '(chapitre 7). Dans leur propre colonne sur les écrans '
              'larges, sinon sous les registres.',
        ],
        [
          'Microcode',
          'Vue Détaillé seulement : les étapes de l’instruction en cours, '
              'l’étape actuelle mise en évidence, et tous les signaux de '
              'contrôle.',
        ],
        [
          'Programme',
          'L’éditeur, ses boutons et, en dessous, le journal de '
              'l’assembleur ou le commentaire complet de la ligne où se '
              'trouve le curseur.',
        ],
      ],
    ),
    ManualHeading('Couleurs'),
    ManualList([
      '**Bleu** : pilote le bus. Une seule partie peut le faire à chaque '
          'étape.',
      '**Orange** : lit le bus. Plusieurs parties peuvent le faire.',
      '**Jaune** : le bus lui-même, et les compteurs qui montent ou '
          'descendent de un.',
    ]),
    ManualHeading('Vue Simple et vue Détaillé'),
    ManualText(
      '**Simple** cache le microcode et les noms des signaux. **Détaillé** '
      'les montre : à utiliser une fois que le cycle lecture-exécution est '
      'bien compris.',
    ),
  ]),

  ManualChapter('Exécuter et déboguer', [
    ManualTable(
      ['Commande', 'Ce qu’elle fait'],
      [
        [
          'Pas en arrière (◄)',
          'Annule le dernier pas, jusqu’à 2000 pas en arrière. Les '
              'périphériques sont aussi remis dans leur état.',
        ],
        ['Pas · cycle', 'Un cycle d’horloge : une ligne du microcode.'],
        ['Pas · instruction', 'Exécute le reste de l’instruction en cours.'],
        ['Lancer / Pause', 'Exécute jusqu’à un point d’arrêt ou `HLT`.'],
        [
          'Jusqu’au curseur',
          'Exécute jusqu’à l’instruction de la ligne de l’éditeur où se '
              'trouve le curseur.',
        ],
        [
          'Reset',
          'Relance le programme chargé : la RAM revient au programme tel '
              'qu’il a été chargé, les registres à 0.',
        ],
        [
          'Horloge',
          'De 0,25 à 1000 cycles par seconde. À 2 Hz, c’est assez lent pour '
              'suivre.',
        ],
        [
          'Cycles · Instructions · Durée',
          'Comptés depuis le dernier Reset. La durée est celle de l’horloge : '
              'chaque cycle compte une période à la vitesse où il a tourné. '
              'Le pas en arrière les défait aussi.',
        ],
        [
          'Interruptions Non / Oui',
          'Étendu seulement : ajoute le matériel des interruptions '
              '(chapitre 8). Changer redémarre le programme.',
        ],
      ],
    ),
    ManualHeading('Cycles et instructions'),
    ManualText(
      'Chaque instruction commence par les deux mêmes cycles, la '
      '**lecture** : `T0` copie le compteur de programme dans le registre '
      'd’adresse mémoire, `T1` charge le registre d’instruction et ajoute 1 '
      'au compteur de programme. Les cycles suivants, à partir de `T2`, '
      '**exécutent** l’instruction. Une instruction se termine après sa '
      'dernière étape : les instructions courtes prennent donc moins de '
      'cycles.',
    ),
    ManualHeading('Points d’arrêt'),
    ManualText(
      'Cliquer dans la marge de l’éditeur, à gauche d’une instruction, pour '
      'poser ou enlever un point d’arrêt. **Lancer** s’arrête avant cette '
      'instruction.',
    ),
    ManualHeading('Vitesse de l’horloge'),
    ManualText(
      'Le curseur **Horloge** va de 0,25 Hz, pour suivre chaque étape, '
      'jusqu’à 10 kHz. Les jeux et les programmes en temps réel sont '
      'écrits pour une vitesse, car leur minuterie compte des cycles : '
      'ouvrir le Serpent, le DSKY ou le Chronomètre règle l’horloge sur 1 kHz, '
      'et les programmes du clavier sur 200 Hz. Dès 50 Hz, l’exécution '
      'est trop rapide pour suivre chaque cycle : la carte se rafraîchit '
      '3 fois par seconde, l’afficheur et les périphériques restent en '
      'direct, et la bande **Dernière étape** le signale. Mettez en pause '
      'ou avancez pas à pas pour revoir chaque cycle.',
    ),
    ManualText(
      'Cliquez sur le clavier ou le DSKY, puis tapez sur votre '
      'ordinateur : les touches vont à ce périphérique. Le Serpent accepte '
      'aussi les flèches, indiquées sur ses touches 2, 4, 6 et 8. Les '
      'touches tapées plus vite que le programme ne les lit attendent, '
      'jusqu’à 8, et sont lues dans l’ordre.',
    ),
  ]),

  ManualChapter('Écrire des programmes', [
    ManualText(
      'Une instruction par ligne. Un point-virgule commence un commentaire. '
      'Majuscules ou minuscules, peu importe.',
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
      ['Écrire', 'Signification'],
      [
        ['`42`  `0x2A`  `0b101010`', 'Décimal, hexadécimal, binaire.'],
        ["`'A'`", 'Un caractère : son code, 65.'],
        ['`#5`', 'Une valeur immédiate. Le `#` est facultatif.'],
        ['`loop:`', 'Une étiquette : l’adresse de l’octet suivant.'],
        ['`.equ NAME 5`', 'Une constante. Ne prend pas de place en RAM.'],
        [
          '`.db 1, 2, "HI", 0`',
          'Des octets placés en RAM : nombres, caractères, chaînes, '
              'étiquettes.',
        ],
        [
          '`name+1`  `name-1`',
          'Un nom plus ou moins un nombre, par exemple l’octet d’opérande '
              'd’une instruction qui porte une étiquette.',
        ],
      ],
    ),
    ManualText(
      'Dans les chaînes, `\\n`, `\\t`, `\\0`, `\\\\` et `\\"` remplacent un '
      'saut de ligne, une tabulation, un octet nul, une barre oblique '
      'inverse et un guillemet. Dans une instruction, écrire une espace '
      'sous la forme `32` ou `0x20`.',
    ),
    ManualHeading('Commentaires'),
    ManualText(
      'Une longue explication peut aller sur des lignes de commentaire '
      'juste au-dessus de son instruction. Quand le curseur est sur cette '
      'instruction, tout le commentaire s’affiche en entier sous '
      'l’éditeur. Les programmes intégrés sont écrits ainsi, avec des '
      'lignes de 36 caractères au plus.',
    ),
    ManualHeading('Listing et erreurs'),
    ManualText(
      'Après l’assemblage, chaque ligne affiche son adresse. Passer la '
      'souris dessus pour voir ses octets. Une erreur apparaît dans le '
      "**Journal de l'assembleur** avec son numéro de ligne, et la ligne "
      'devient rouge dans la marge.',
    ),
    ManualText(
      "Le bouton **Jeu d'instructions** liste toutes les instructions de "
      'la machine actuelle, avec des exemples.',
    ),
  ]),

  ManualChapter('Le CPU Classique', [
    ManualText(
      'Le CPU Classique est l’ordinateur 8 bits sur plaque d’essai de Ben '
      'Eater. Chaque instruction tient sur un octet : un **opcode** de '
      '4 bits et un **opérande** de 4 bits. Les adresses et les valeurs '
      'immédiates vont donc de 0 à 15.',
    ),
    ManualTable(
      ['Registre', 'Rôle'],
      [
        [
          'A',
          'L’accumulateur : la plupart des instructions travaillent '
              'dessus.',
        ],
        ['B', 'La deuxième entrée de l’additionneur, chargée depuis la RAM.'],
        ['PC', 'Compteur de programme : adresse de l’instruction suivante.'],
        ['MAR', 'Registre d’adresse mémoire : l’octet de RAM sélectionné.'],
        ['IR', 'Registre d’instruction : l’instruction en cours.'],
        ['OUT', 'Registre de sortie, montré sur l’afficheur.'],
      ],
    ),
    ManualHeading('Indicateurs'),
    ManualList([
      '**Z** (zéro) est mis à 1 quand le résultat vaut 0.',
      '**C** (retenue) est mis à 1 quand une addition dépasse 255, ou '
          'quand une soustraction passe sous 0 (un emprunt : A était plus '
          'petit).',
      'Seuls `ADD` et `SUB` modifient les indicateurs. `LDA`, `LDI` et '
          '`STA` les conservent : un saut peut donc tester un résultat '
          'après l’avoir stocké.',
    ]),
    ManualText(
      'Essayer le programme « Dépassement (200 + 100) » : l’additionneur '
      'garde les 8 bits de poids faible, 44, et l’indicateur de retenue '
      'enregistre les 256 qui ne rentraient pas.',
    ),
  ]),

  ManualChapter('Le CPU Étendu', [
    ManualText(
      'Le CPU Étendu garde la machine Classique et l’agrandit : 256 octets '
      'de RAM, et un compteur de programme, une adresse mémoire et un '
      'pointeur de pile de 8 bits. L’opcode occupe un octet entier. Une '
      'instruction qui a besoin d’une adresse ou d’une valeur est suivie '
      'd’un deuxième octet, son **opérande**. Les valeurs immédiates vont '
      'de -128 à 255.',
    ),
    ManualHeading('Ce qu’il ajoute'),
    ManualTable(
      ['Instructions', 'Usage'],
      [
        ['`LDB addr`', 'Charger B depuis la RAM.'],
        ['`ADI val`  `SBI val`', 'Ajouter ou soustraire une valeur.'],
        [
          '`AND`  `OR`  `XOR addr`',
          'Opérations bit à bit ; elles mettent C à 0.',
        ],
        [
          '`CMP addr`',
          'Comparer : règle les indicateurs comme `SUB`, sans changer A.',
        ],
        ['`SHL`  `SHR`', 'Décaler A d’un bit ; le bit qui sort va dans C.'],
        ['`JNZ`  `JNC addr`', 'Sauter si Z ou C vaut 0.'],
        ['`PUSH`  `POP`', 'Sauver A sur la pile et le restaurer.'],
        ['`CALL addr`  `RET`', 'Sous-programmes.'],
        [
          '`LDA [B]`',
          'Charger depuis l’adresse contenue dans B : tableaux, chaînes.',
        ],
        [
          '`STA [B]`',
          'Ranger A à l’adresse contenue dans B : remplir un tableau.',
        ],
        ['`OUT port`  `IN port`', 'Périphériques (chapitre 7).'],
        ['`STT`  `LDT`', 'La minuterie (chapitre 8).'],
        ['`EI`  `DI`  `RTI`', 'Interruptions activées (chapitre 8).'],
      ],
    ),
    ManualHeading('Bon à savoir'),
    ManualList([
      'L’UAL travaille toujours sur A et B, donc `ADD`, `CMP`, `ADI` et '
          'les autres **écrasent B**.',
      'Seules les instructions de l’UAL modifient les indicateurs. `LDA`, '
          '`LDI`, `STA`, `POP` et `IN` les conservent : après `IN`, '
          'utiliser `CMP` pour tester la valeur.',
      'Après `CMP x`, **C = 1** veut dire A < x, et **Z = 1** veut dire '
          'A = x.',
      'La pile commence à 0xFF et grandit vers le bas. Garder le programme '
          'et les données en dessous.',
      'B peut contenir une adresse : un **pointeur**. `LDA [B]` lit '
          'à travers lui et `STA [B]` écrit à travers lui. « Tri à bulles » '
          'montre l’autre voie : un programme peut modifier '
          'l’opérande de son propre `STA`.',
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

  ManualChapter('Périphériques E/S', [
    ManualText(
      'En mode Étendu, `OUT port` envoie A vers un périphérique et '
      '`IN port` lit un périphérique dans A. `OUT` seul correspond au '
      'port 0, l’afficheur.',
    ),
    ManualTable(
      ['Port', 'Périphérique', 'Usage'],
      [
        ['0', 'Afficheur', '`OUT` ou `OUT 0`.'],
        [
          '1',
          'LCD, commandes',
          '`0x38` 2 lignes, `0x0C` affichage allumé, `0x01` effacer, '
              '`0x80` + colonne pour la ligne 1, `0xC0` + colonne pour la '
              'ligne 2, `0x40` caractères personnalisés.',
        ],
        [
          '2',
          'LCD, caractères',
          'Un caractère au curseur ; le curseur avance vers la droite.',
        ],
        [
          '3',
          'Matrice de LED, ligne',
          'Choisit la ligne 8 × 8 (0-7) pour le prochain octet.',
        ],
        [
          '4',
          'Matrice de LED, pixels',
          'Les 8 pixels de la ligne, bit 7 à gauche ; chaque pixel allume '
              '2 × 2 LED. La ligne suivante est choisie ensuite.',
        ],
        [
          '5',
          'Clavier',
          'Le code ASCII de la plus ancienne touche non lue : jusqu’à 8 '
              'appuis attendent, lus une fois chacun, dans l’ordre. 0 si aucune '
              'touche n’attend.',
        ],
        [
          '6',
          'Buzzer',
          'Une note, jusqu’à la suivante : 0 est le silence, 60 le do du '
              'milieu (do4), 69 le la à 440 Hz ; un pas vaut un demi-ton. '
              'Le son se joue dans la version web.',
        ],
        [
          '7',
          'Matrice de LED, adresse',
          'Choisit l’octet (0-31) du prochain octet de pixels.',
        ],
        [
          '8',
          'Matrice de LED, 16 × 16',
          '8 LED, bit 7 à gauche. L’octet suivant est choisi ensuite.',
        ],
        [
          '9',
          'DSKY, chiffre',
          'Choisit l’un des 24 chiffres : PROG 0-1, VERB 2-3, NOUN 4-5, '
              'puis R1 6-11, R2 12-17 et R3 18-23. `IN 9` le relit.',
        ],
        [
          '10',
          'DSKY, données',
          "`'0'`-`'9'`, `'+'`, `'-'` ou un blanc pour ce chiffre. Le chiffre "
              'suivant est choisi ensuite.',
        ],
        [
          '11',
          'DSKY, voyants',
          'Un bit par voyant : 7 RESTART, 6 PROG, 5 GIMBAL LOCK, 4 TEMP, '
              '3 OPR ERR, 2 KEY REL, 1 NO ATT, 0 UPLINK ACTY.',
        ],
        [
          '12',
          'DSKY, touches',
          "`IN` : la plus ancienne touche non lue (jusqu’à 8 attendent) : `'0'`-`'9'`, "
              "`'V'` VERB, `'N'` NOUN, `'E'` ENTR, `'R'` RSET, `'C'`, `'P'`, "
              "`'K'`, `'+'`, `'-'` ; 0 sinon. `OUT` : 1 allume COMP "
              'ACTY, 2 fait clignoter VERB et NOUN, 4 permet l’interruption '
              'clavier, 0x80 efface tous les chiffres.',
        ],
      ],
    ),
    ManualText(
      'L’écran LCD démarre éteint, comme le vrai HD44780 : envoyer d’abord '
      '`0x38` et `0x0C`.',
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
      'La matrice compte 16 × 16 LED et deux entrées. Les ports 3 et 4 '
      'dessinent 8 × 8 pixels, une ligne à la fois ; chaque pixel allume un '
      'carré de 2 × 2 LED. Les ports 7 et 8 atteignent chaque LED : la '
      'matrice est alors une mémoire vidéo de 32 octets, deux par ligne, '
      'moitié gauche d’abord. La LED de la ligne l, colonne c est dans '
      'l’octet (16l + c) / 8, au bit 7 − c % 8 : trois `SHR` donnent '
      'l’octet. `IN 8` relit l’octet choisi.',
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
      'assets/manual/fr/snake.png',
      'Les périphériques de Snake : seuls ceux qu’utilise le programme s’affichent, et la matrice de LED prend la hauteur que les autres laissent.',
    ),
    ManualText(
      'Le **DSKY** reprend l’afficheur et le clavier de l’ordinateur de '
      'guidage d’Apollo : PROG, VERB et NOUN, trois registres d’un signe '
      'et cinq chiffres, huit voyants et 19 touches. Choisissez un chiffre '
      'sur le port 9, puis écrivez des caractères sur le port 10 : chacun '
      'passe au chiffre suivant, un registre prend donc six écritures. '
      'Cliquez sur le DSKY pour y taper : V, N, chiffres, + et −, C, P, K, '
      'Entrée et R. Avec le bit 2 du port 12 et l’interrupteur '
      'Interruptions, une touche appelle la routine en 0x14, comme le '
      'clavier.',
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
      'assets/manual/fr/dsky.png',
      'Le programme DSKY après VERB 16 NOUN 36 ENTR : l’horloge de la mission compte dans R3, en centièmes de seconde.',
    ),
    ManualImage(
      'assets/manual/fr/alarm1202.png',
      'L’alarme 1202 : le DSKY compact à côté de la matrice et du buzzer. PROG et RESTART sont allumés, et V05 N09 clignote avec 01202 dans R1.',
    ),
    ManualHeading('Matériel réel'),
    ManualText(
      'Le bouton **Matériel réel** du panneau Périphériques E/S reproduit '
      'les périphériques sur un Arduino, un ESP32, un Raspberry Pi Pico ou '
      'un Raspberry Pi, par USB ou par Wi-Fi : le programme pilote un vrai '
      'écran LCD ou une vraie matrice de LED.',
    ),
  ]),

  ManualChapter('Minuterie et interruptions', [
    ManualText(
      'Le CPU Étendu a une **minuterie** matérielle, dessinée sous le '
      'pointeur de pile. Un programme peut l’attendre en la lisant ou, '
      'avec les **interruptions** activées, la laisser appeler une routine '
      'd’elle-même.',
    ),
    ManualHeading('La minuterie'),
    ManualTable(
      ['Instruction', 'Usage'],
      [
        [
          '`STT`',
          'Charger la minuterie depuis A. Elle décompte de un par cycle '
              'd’horloge ; 0 l’arrête.',
        ],
        [
          '`LDT`',
          'Copier la minuterie dans A. Les indicateurs ne changent pas.',
        ],
      ],
    ),
    ManualText(
      'Quand la minuterie passe de 1 à 0, elle lève une **requête**, '
      'visible dans le panneau MINUTERIE ; le `STT` suivant l’efface. La '
      'minuterie compte des cycles, pas des secondes : un programme se '
      'déroule de la même façon à toutes les vitesses d’horloge. Sans '
      'interruptions, le programme **scrute** : il lit la minuterie '
      'jusqu’à 0.',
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
    ManualHeading('Les interruptions'),
    ManualText(
      'Mettre **Interruptions** sur **Oui** dans la barre du haut (Étendu '
      'seulement). Le CPU reçoit l’indicateur **I**, trois instructions et '
      'la séquence d’interruption. Désactivées, `EI`, `DI` et `RTI` sont '
      'des erreurs d’assemblage. Changer redémarre le programme.',
    ),
    ManualTable(
      ['Instruction', 'Usage'],
      [
        ['`EI`', 'I = 1 : interruptions autorisées.'],
        ['`DI`', 'I = 0 : interruptions bloquées ; les requêtes attendent.'],
        [
          '`RTI`',
          'Retour d’une routine : les indicateurs, puis PC, reviennent de '
              'la pile. 7 cycles.',
        ],
      ],
    ),
    ManualList([
      'Une interruption n’a lieu qu’**entre deux instructions**, et '
          'seulement si I = 1. I vaut 0 après Reset : aucun programme '
          'n’est interrompu avant son `EI`.',
      'La **séquence d’interruption** (INT) remplace la lecture suivante. '
          'En 5 cycles, elle empile PC, empile les indicateurs, met I à 0 '
          'et saute à la routine. Elle ne compte pas comme une instruction.',
      'Deux sources, chacune avec sa routine : la **minuterie** en 0x10, '
          'le **clavier** en 0x14. Si les deux demandent, la minuterie '
          'passe d’abord. Placer une routine avec `.org 0x10`. Avec les '
          'deux routines, celle en 0x10 commence par un `JMP` : 4 octets '
          'seulement les séparent.',
      'Le clavier ne demande qu’après `OUT 5` avec 1 (0 l’arrête). Sa '
          'requête prend fin quand `IN 5` lit la touche.',
      'Les interruptions ne s’imbriquent pas : I reste à 0 dans la '
          'routine jusqu’à ce que `RTI` le rétablisse.',
    ]),
    ManualHeading('Sauvegarde comme sur le 6502'),
    ManualText(
      'GlassBox suit la convention du **6502**, le CPU de l’Apple II et du '
      'Commodore 64 : lors d’une interruption, le matériel sauvegarde le '
      'compteur de programme **et les indicateurs**. PC va d’abord sur la '
      'pile, puis l’octet des indicateurs ; `RTI` les reprend dans l’ordre '
      'inverse. L’octet des indicateurs a C au bit 0, Z au bit 1 et I au '
      'bit 2, comme sur le 6502. Une différence : sur GlassBox, I = 1 veut '
      'dire interruptions **autorisées** ; sur le 6502, bloquées.',
    ),
    ManualText(
      'Pourquoi les indicateurs ? Une interruption peut tomber entre un '
      '`CMP` et le `JZ` qui lit son résultat. La routine change Z avec son '
      'propre `ADI` ou `CMP` ; sans les indicateurs sauvegardés, le `JZ` '
      'déciderait sur le résultat de la routine. A et B ne sont pas '
      'sauvegardés : une routine qui s’en sert les sauvegarde d’abord '
      '(`STA`, ou `PUSH`) et les rétablit avant `RTI`. Le Z80 ne sauvegarde '
      'que PC et laisse les indicateurs à la routine.',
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
      'En vue Détaillé, le microcode montre les étapes d’INT et, avec les '
      'interruptions, les lignes T6 et T7 dont `RTI` a besoin. La case '
      'INDICATEURS montre I et l’état des interruptions : aucune requête, '
      'une requête qui attend I = 1, l’interruption qui vient, ou l’étape '
      'd’INT en cours.',
    ),
  ]),

  ManualChapter('Programmes intégrés', [
    ManualText(
      'Cliquer sur **Programmes intégrés** dans le panneau Programme. Ouvrir '
      'un programme passe sur sa machine ; cliquer ensuite sur **Assembler '
      'et charger**. Un ordre conseillé :',
    ),
    ManualTable(
      ['Catégorie', 'Ce qu’on y apprend'],
      [
        ['Débutant', 'Lecture et exécution, `OUT`, sauts.'],
        ['Arithmétique', 'Additionner en binaire, dépassement et retenue.'],
        ['Flux de contrôle', 'Boucles, conditions, étiquettes.'],
        ['Motifs', 'Répétitions et suites.'],
        [
          'CPU étendu',
          'Valeurs immédiates, chaînes, pile, sous-programmes, décalages.',
        ],
        [
          'Périphériques E/S',
          'Piloter l’écran LCD, la matrice de LED et le clavier.',
        ],
        [
          'Algorithmes',
          'Binaire vers décimal, chiffre de César, tri à bulles.',
        ],
        [
          'Jeux et projets',
          'Une serrure à code, deviner le nombre, et l’alunissage '
              'd’Apollo 11.',
        ],
      ],
    ),
    ManualText(
      'Chaque programme s’explique dans ses commentaires. Changer une '
      'valeur, assembler à nouveau et observer ce qui se passe : c’est la '
      'meilleure façon d’apprendre.',
    ),
  ]),

  ManualChapter('Glossaire', [
    ManualTable(
      ['Mot', 'Signification'],
      [
        [
          'Bus',
          'Les 8 fils partagés qui portent un octet d’une partie à une '
              'autre à chaque étape.',
        ],
        ['Cycle d’horloge', 'Un pas du CPU : une ligne du microcode.'],
        [
          'Lecture',
          'Les deux premiers cycles de chaque instruction : la lire dans '
              'la RAM.',
        ],
        ['Opcode', 'Le nombre qui dit de quelle instruction il s’agit.'],
        [
          'Opérande',
          'L’adresse ou la valeur sur laquelle travaille '
              'l’instruction.',
        ],
        ['Valeur immédiate', 'Une valeur écrite dans l’instruction elle-même.'],
        [
          'Indicateur',
          'Une note d’un bit sur le dernier résultat : zéro, retenue.',
        ],
        [
          'Microcode',
          'Les signaux de contrôle activés à chaque cycle d’une '
              'instruction.',
        ],
        [
          'Signal de contrôle',
          'Un fil qui dit à une partie quoi faire, par exemple `AI` : A lit '
              'le bus.',
        ],
        [
          'Pile',
          'RAM utilisée en « dernier entré, premier sorti », pour `PUSH`, '
              '`POP`, `CALL`.',
        ],
        ['Port', 'Une connexion numérotée vers un périphérique.'],
        [
          'Interruption',
          'Une requête qui fait exécuter au CPU une routine entre deux '
              'instructions, puis le ramène où il était.',
        ],
      ],
    ),
  ]),
];
