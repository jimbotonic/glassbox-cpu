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
              'pointeur de pile ; à droite, A, B, l’UAL avec ses '
              'indicateurs, le port E/S (Étendu) et le registre de sortie.',
        ],
        [
          'Afficheur',
          'Sous la colonne de gauche : ce que le programme affiche avec '
              '`OUT`. Le fil rouge vient du registre de sortie.',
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
          'Pas en arrière (◂)',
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
        ['`OUT port`  `IN port`', 'Périphériques (chapitre 7).'],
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
      'Il n’y a pas d’écriture « à travers B ». Pour écrire à une adresse '
          'calculée, le programme peut modifier l’opérande de son propre '
          '`STA` : voir le programme « Tri à bulles (code '
          'auto-modifiant) ».',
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
          'Choisit la ligne (0-7) pour le prochain octet.',
        ],
        [
          '4',
          'Matrice de LED, pixels',
          'Les 8 LED de la ligne, bit 7 à gauche. La ligne suivante est '
              'choisie ensuite.',
        ],
        [
          '5',
          'Clavier',
          'Le code ASCII de la dernière touche pressée, lu une seule fois. '
              '0 si aucune touche n’attend.',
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
    ManualHeading('Matériel réel'),
    ManualText(
      'Le bouton **Matériel réel** du panneau Périphériques E/S reproduit '
      'les périphériques sur un Arduino, un ESP32, un Raspberry Pi Pico ou '
      'un Raspberry Pi, par USB ou par Wi-Fi : le programme pilote un vrai '
      'écran LCD ou une vraie matrice de LED.',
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
      ],
    ),
  ]),
];
