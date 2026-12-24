-- The words of the panel, the hints in the game and the ready messages. For another language copy one block, change the two letters to those of
-- txAdmin (Settings, General, Language) and translate it. A language without a block of its own shows English, and so does a line that is missing.
Texts = {}

Texts.en = {
    -- the panel
    title = 'Road sign', trailer = 'Trailer', tripod = 'Tripod',
    page = 'Page %d', line = 'Line %d',
    arrow = 'Arrow', none = 'No arrow', left = 'Arrow left', right = 'Arrow right', both = 'Arrow both ways', up = 'Arrow straight on', run_left = 'Running arrow left', run_right = 'Running arrow right',
    colour = 'Colour', amber = 'Amber', white = 'White', red = 'Red', green = 'Green', flash = 'Flash',
    messages = 'Ready messages', clear = 'Clear this page',
    slow = 'Cars slow down', keep = 'Keep after a restart',
    place = 'Place it', show = 'Show it',
    enter = 'Enter', next_line = 'Next line', esc = 'Esc', close = 'Close',
    not_there = 'The sign does not have this letter',
    -- what is wrong
    too_long = 'Too long for the sign', empty = 'Write something or choose an arrow', bad_word = 'This word is not allowed on a sign',
    no_right = 'You may not put up road signs.', too_many = 'You already have %d signs. Pack one up first.', full = 'There are already too many signs on this server.',
    gone = 'This sign is gone.', quick = 'One moment, please.', not_now = 'You cannot do that now.', failed = 'That did not work. Try again.',
    broken = 'The road signs are not installed completely. Please tell the staff.',
    too_far = 'Too far away', too_steep = 'Too steep here', in_water = 'Not in the water', in_vehicle = 'Get out of the vehicle first', no_ground = 'No ground here', taken = 'Another sign is in the way', blocked = 'Something is in the way',
    -- the hints in the game. hold: %s is the key
    put = 'Put it up', turn = 'Turn', back = 'Back to the text', stop = 'Stop', working = 'Working on the sign: %d s',
    change = 'Change the text', pack = 'Pack up', hold = 'Hold %s to pack up', tamper = 'Tamper with the sign',
    cleared = 'Signs taken away: %d', key = 'LED road sign: open the panel', help = 'Put up an LED road sign', help_staff = 'Staff: takes all signs away. With a number: those within so many metres.',

    ready = {
        { 'ACCIDENT', 'AHEAD', 'SLOW DOWN' }, { 'ROAD', 'CLOSED' }, { 'DETOUR', arrow = 'right' }, { 'ROAD WORK', 'AHEAD' },
        { 'POLICE', 'CHECKPOINT', 'AHEAD' }, { 'KEEP', 'LEFT', arrow = 'run_left' }, { 'KEEP', 'RIGHT', arrow = 'run_right' }, { 'EMERGENCY', 'VEHICLES', 'KEEP CLEAR' },
        { 'EXIT', 'CLOSED' }, { 'EVENT', 'PARKING', arrow = 'right' }, { 'SLOW', 'DOWN' }, { 'THANK YOU', 'DRIVE', 'SAFELY' },
    },
    -- while somebody tampers with a sign
    jokes = { { 'ZOMBIES', 'AHEAD' }, { 'RUN', 'FOR YOUR', 'LIVES' }, { 'FREE', 'DONUTS', arrow = 'right' }, { 'YOU ARE', 'BEING', 'WATCHED' } },
}

Texts.fr = {
    title = 'Panneau LED', trailer = 'Remorque', tripod = 'Trépied',
    page = 'Page %d', line = 'Ligne %d',
    arrow = 'Flèche', none = 'Sans flèche', left = 'Flèche à gauche', right = 'Flèche à droite', both = 'Flèche des deux côtés', up = 'Flèche tout droit', run_left = 'Flèche défilante à gauche', run_right = 'Flèche défilante à droite',
    colour = 'Couleur', amber = 'Ambre', white = 'Blanc', red = 'Rouge', green = 'Vert', flash = 'Clignotant',
    messages = 'Messages tout prêts', clear = 'Vider la page',
    slow = 'Les voitures ralentissent', keep = 'Garder après un redémarrage',
    place = 'Installer', show = 'Afficher',
    enter = 'Entrée', next_line = 'Ligne suivante', esc = 'Échap', close = 'Fermer',
    not_there = 'Le panneau n\'a pas cette lettre',
    too_long = 'Trop long pour le panneau', empty = 'Écrivez un texte ou choisissez une flèche', bad_word = 'Ce mot est interdit sur un panneau',
    no_right = 'Vous ne pouvez pas installer de panneaux.', too_many = 'Vous avez déjà %d panneaux. Rangez-en un d\'abord.', full = 'Il y a déjà trop de panneaux sur ce serveur.',
    gone = 'Ce panneau n\'est plus là.', quick = 'Un instant, s\'il vous plaît.', not_now = 'Impossible pour le moment.', failed = 'Cela n\'a pas marché. Réessayez.',
    broken = 'Les panneaux ne sont pas installés complètement. Prévenez le staff.',
    too_far = 'Trop loin', too_steep = 'Trop en pente ici', in_water = 'Pas dans l\'eau', in_vehicle = 'Descendez d\'abord du véhicule', no_ground = 'Pas de sol ici', taken = 'Un autre panneau est au même endroit', blocked = 'Il y a quelque chose à cet endroit',
    put = 'Installer', turn = 'Tourner', back = 'Revenir au texte', stop = 'Arrêter', working = 'Travail sur le panneau : %d s',
    change = 'Changer le texte', pack = 'Ranger', hold = 'Maintenez %s pour ranger', tamper = 'Pirater le panneau',
    cleared = 'Panneaux retirés : %d', key = 'Panneau LED : ouvrir le menu', help = 'Installer un panneau LED', help_staff = 'Staff : retire tous les panneaux. Avec un nombre : ceux à moins de tant de mètres.',

    ready = {
        { 'ACCIDENT', 'RALENTISSEZ' }, { 'ROUTE', 'BARRÉE' }, { 'SUIVRE', 'DÉVIATION' }, { 'TRAVAUX', 'RALENTISSEZ' },
        { 'CONTRÔLE', 'DE POLICE' }, { 'SERREZ', 'À GAUCHE', arrow = 'run_left' }, { 'SERREZ', 'À DROITE', arrow = 'run_right' }, { 'SECOURS', 'SUR PLACE', 'PRUDENCE' },
        { 'SORTIE', 'FERMÉE' }, { 'PARKING', arrow = 'right' }, { 'ROULEZ', 'LENTEMENT' }, { 'MERCI', 'BONNE ROUTE' },
    },
    jokes = { { 'ATTENTION', 'ZOMBIES' }, { 'SAUVE', 'QUI PEUT' }, { 'DONUTS', 'GRATUITS', arrow = 'right' }, { 'ON VOUS', 'SURVEILLE' } },
}

Texts.de = {
    title = 'LED-Schild', trailer = 'Anhänger', tripod = 'Stativ',
    page = 'Seite %d', line = 'Zeile %d',
    arrow = 'Pfeil', none = 'Kein Pfeil', left = 'Pfeil nach links', right = 'Pfeil nach rechts', both = 'Pfeil nach beiden Seiten', up = 'Pfeil geradeaus', run_left = 'Laufender Pfeil nach links', run_right = 'Laufender Pfeil nach rechts',
    colour = 'Farbe', amber = 'Gelb', white = 'Weiß', red = 'Rot', green = 'Grün', flash = 'Blinken',
    messages = 'Fertige Texte', clear = 'Seite leeren',
    slow = 'Autos fahren langsamer', keep = 'Nach einem Neustart behalten',
    place = 'Aufstellen', show = 'Anzeigen',
    enter = 'Enter', next_line = 'Nächste Zeile', esc = 'Esc', close = 'Schließen',
    not_there = 'Dieses Zeichen hat das Schild nicht',
    too_long = 'Zu lang für das Schild', empty = 'Schreib etwas oder wähle einen Pfeil', bad_word = 'Dieses Wort ist auf Schildern nicht erlaubt',
    no_right = 'Du darfst keine Schilder aufstellen.', too_many = 'Du hast schon %d Schilder. Bau erst eins ab.', full = 'Auf diesem Server stehen schon zu viele Schilder.',
    gone = 'Dieses Schild gibt es nicht mehr.', quick = 'Einen Moment, bitte.', not_now = 'Das geht gerade nicht.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    broken = 'Die Schilder sind nicht vollständig installiert. Sag bitte dem Team Bescheid.',
    too_far = 'Zu weit weg', too_steep = 'Hier ist es zu steil', in_water = 'Nicht im Wasser', in_vehicle = 'Steig erst aus dem Fahrzeug aus', no_ground = 'Hier ist kein Boden', taken = 'Hier steht schon ein Schild', blocked = 'Hier steht etwas im Weg',
    put = 'Aufstellen', turn = 'Drehen', back = 'Zurück zum Text', stop = 'Abbrechen', working = 'Arbeit am Schild: %d s',
    change = 'Text ändern', pack = 'Abbauen', hold = '%s halten: abbauen', tamper = 'Schild manipulieren',
    cleared = 'Schilder entfernt: %d', key = 'LED-Schild: Menü öffnen', help = 'Ein LED-Schild aufstellen', help_staff = 'Team: entfernt alle Schilder. Mit einer Zahl: die im Umkreis von so vielen Metern.',

    ready = {
        { 'UNFALL', 'LANGSAM', 'FAHREN' }, { 'STRASSE', 'GESPERRT' }, { 'UMLEITUNG', 'FOLGEN' }, { 'BAUSTELLE' },
        { 'POLIZEI-', 'KONTROLLE' }, { 'LINKS', 'HALTEN', arrow = 'run_left' }, { 'RECHTS', 'HALTEN', arrow = 'run_right' }, { 'RETTUNGS-', 'GASSE', 'BILDEN' },
        { 'AUSFAHRT', 'GESPERRT' }, { 'PARKEN', arrow = 'right' }, { 'LANGSAM', 'FAHREN' }, { 'DANKE', 'GUTE FAHRT' },
    },
    jokes = { { 'VORSICHT', 'ZOMBIES' }, { 'RETTE SICH', 'WER KANN' }, { 'GRATIS', 'DONUTS', arrow = 'right' }, { 'WIR', 'SEHEN', 'DICH' } },
}

Texts.es = {
    title = 'Panel LED', trailer = 'Remolque', tripod = 'Trípode',
    page = 'Página %d', line = 'Línea %d',
    arrow = 'Flecha', none = 'Sin flecha', left = 'Flecha a la izquierda', right = 'Flecha a la derecha', both = 'Flecha a ambos lados', up = 'Flecha de frente', run_left = 'Flecha en marcha a la izquierda', run_right = 'Flecha en marcha a la derecha',
    colour = 'Color', amber = 'Ámbar', white = 'Blanco', red = 'Rojo', green = 'Verde', flash = 'Parpadeo',
    messages = 'Mensajes preparados', clear = 'Vaciar la página',
    slow = 'Los coches van más lento', keep = 'Conservar tras un reinicio',
    place = 'Colocar', show = 'Mostrar',
    enter = 'Intro', next_line = 'Línea siguiente', esc = 'Esc', close = 'Cerrar',
    not_there = 'El panel no tiene esta letra',
    too_long = 'Demasiado largo para el panel', empty = 'Escribe algo o elige una flecha', bad_word = 'Esta palabra no está permitida en un panel',
    no_right = 'No puedes colocar paneles.', too_many = 'Ya tienes %d paneles. Recoge uno primero.', full = 'Ya hay demasiados paneles en este servidor.',
    gone = 'Este panel ya no está.', quick = 'Un momento, por favor.', not_now = 'Ahora no puedes hacerlo.', failed = 'No ha funcionado. Inténtalo otra vez.',
    broken = 'Los paneles no están instalados del todo. Avisa al staff.',
    too_far = 'Demasiado lejos', too_steep = 'Demasiada pendiente', in_water = 'En el agua no', in_vehicle = 'Baja primero del vehículo', no_ground = 'Aquí no hay suelo', taken = 'Ya hay otro panel aquí', blocked = 'Hay algo en medio',
    put = 'Colocar', turn = 'Girar', back = 'Volver al texto', stop = 'Cancelar', working = 'Trabajando en el panel: %d s',
    change = 'Cambiar el texto', pack = 'Recoger', hold = 'Mantén %s para recoger', tamper = 'Manipular el panel',
    cleared = 'Paneles retirados: %d', key = 'Panel LED: abrir el menú', help = 'Colocar un panel LED', help_staff = 'Staff: retira todos los paneles. Con un número: los que están a menos de esos metros.',

    ready = {
        { 'ACCIDENTE', 'REDUZCA', 'VELOCIDAD' }, { 'CARRETERA', 'CORTADA' }, { 'DESVÍO', arrow = 'right' }, { 'OBRAS', 'REDUZCA', 'VELOCIDAD' },
        { 'CONTROL', 'POLICIAL' }, { 'CARRIL', 'IZQ.', arrow = 'run_left' }, { 'CARRIL', 'DER.', arrow = 'run_right' }, { 'EMERGENCIA', 'DEJE PASO' },
        { 'SALIDA', 'CERRADA' }, { 'PARKING', arrow = 'right' }, { 'CIRCULE', 'DESPACIO' }, { 'GRACIAS', 'BUEN VIAJE' },
    },
    jokes = { { 'CUIDADO', 'ZOMBIS' }, { 'SÁLVESE', 'QUIEN', 'PUEDA' }, { 'DONUTS', 'GRATIS', arrow = 'right' }, { 'TE ESTAMOS', 'VIENDO' } },
}

Texts.pt = {
    title = 'Painel de LED', trailer = 'Reboque', tripod = 'Tripé',
    page = 'Página %d', line = 'Linha %d',
    arrow = 'Seta', none = 'Sem seta', left = 'Seta para a esquerda', right = 'Seta para a direita', both = 'Seta para os dois lados', up = 'Seta em frente', run_left = 'Seta em movimento para a esquerda', run_right = 'Seta em movimento para a direita',
    colour = 'Cor', amber = 'Âmbar', white = 'Branco', red = 'Vermelho', green = 'Verde', flash = 'Piscar',
    messages = 'Mensagens prontas', clear = 'Limpar a página',
    slow = 'Os carros vão mais devagar', keep = 'Manter após um reinício',
    place = 'Colocar', show = 'Mostrar',
    enter = 'Enter', next_line = 'Próxima linha', esc = 'Esc', close = 'Fechar',
    not_there = 'O painel não tem esta letra',
    too_long = 'Longo demais para o painel', empty = 'Escreva algo ou escolha uma seta', bad_word = 'Esta palavra não é permitida em um painel',
    no_right = 'Você não pode colocar painéis.', too_many = 'Você já tem %d painéis. Recolha um primeiro.', full = 'Já há painéis demais neste servidor.',
    gone = 'Este painel não está mais aqui.', quick = 'Um momento, por favor.', not_now = 'Você não pode fazer isso agora.', failed = 'Não deu certo. Tente de novo.',
    broken = 'Os painéis não estão instalados por completo. Avise a equipe.',
    too_far = 'Longe demais', too_steep = 'Inclinado demais aqui', in_water = 'Na água não', in_vehicle = 'Saia do veículo primeiro', no_ground = 'Aqui não há chão', taken = 'Já existe outro painel aqui', blocked = 'Há algo no caminho',
    put = 'Colocar', turn = 'Girar', back = 'Voltar ao texto', stop = 'Cancelar', working = 'Trabalhando no painel: %d s',
    change = 'Mudar o texto', pack = 'Recolher', hold = 'Segure %s para recolher', tamper = 'Adulterar o painel',
    cleared = 'Painéis retirados: %d', key = 'Painel de LED: abrir o menu', help = 'Colocar um painel de LED', help_staff = 'Equipe: retira todos os painéis. Com um número: os que estão a menos de tantos metros.',

    ready = {
        { 'ACIDENTE', 'REDUZA A', 'VELOCIDADE' }, { 'ESTRADA', 'FECHADA' }, { 'DESVIO', arrow = 'right' }, { 'OBRAS', 'REDUZA A', 'VELOCIDADE' },
        { 'OPERAÇÃO', 'POLICIAL' }, { 'FAIXA', 'ESQUERDA', arrow = 'run_left' }, { 'FAIXA', 'DIREITA', arrow = 'run_right' }, { 'EMERGÊNCIA', 'DÊ PASSAGEM' },
        { 'SAÍDA', 'FECHADA' }, { 'EVENTO', arrow = 'right' }, { 'DIRIJA', 'DEVAGAR' }, { 'OBRIGADO', 'BOA VIAGEM' },
    },
    jokes = { { 'CUIDADO', 'ZUMBIS' }, { 'SALVE-SE', 'QUEM', 'PUDER' }, { 'DONUTS', 'GRÁTIS', arrow = 'right' }, { 'ESTAMOS', 'DE OLHO', 'EM VOCÊ' } },
}

Texts.it = {
    title = 'Pannello LED', trailer = 'Rimorchio', tripod = 'Treppiede',
    page = 'Pagina %d', line = 'Riga %d',
    arrow = 'Freccia', none = 'Nessuna freccia', left = 'Freccia a sinistra', right = 'Freccia a destra', both = 'Freccia in entrambe le direzioni', up = 'Freccia dritta', run_left = 'Freccia in movimento a sinistra', run_right = 'Freccia in movimento a destra',
    colour = 'Colore', amber = 'Ambra', white = 'Bianco', red = 'Rosso', green = 'Verde', flash = 'Lampeggio',
    messages = 'Messaggi pronti', clear = 'Svuota la pagina',
    slow = 'Le auto rallentano', keep = 'Tieni dopo un riavvio',
    place = 'Posiziona', show = 'Mostra',
    enter = 'Invio', next_line = 'Riga successiva', esc = 'Esc', close = 'Chiudi',
    not_there = 'Il pannello non ha questa lettera',
    too_long = 'Troppo lungo per il pannello', empty = 'Scrivi qualcosa o scegli una freccia', bad_word = 'Questa parola non è ammessa su un pannello',
    no_right = 'Non puoi mettere pannelli.', too_many = 'Hai già %d pannelli. Prima ritirane uno.', full = 'Ci sono già troppi pannelli su questo server.',
    gone = 'Questo pannello non c\'è più.', quick = 'Un momento, per favore.', not_now = 'Adesso non puoi farlo.', failed = 'Non ha funzionato. Riprova.',
    broken = 'I pannelli non sono installati del tutto. Avvisa lo staff.',
    too_far = 'Troppo lontano', too_steep = 'Troppo ripido qui', in_water = 'Non in acqua', in_vehicle = 'Prima scendi dal veicolo', no_ground = 'Qui non c\'è terreno', taken = 'Qui c\'è già un altro pannello', blocked = 'C\'è qualcosa in mezzo',
    put = 'Posiziona', turn = 'Gira', back = 'Torna al testo', stop = 'Annulla', working = 'Lavoro sul pannello: %d s',
    change = 'Cambia il testo', pack = 'Ritira', hold = 'Tieni premuto %s per ritirare', tamper = 'Manometti il pannello',
    cleared = 'Pannelli rimossi: %d', key = 'Pannello LED: apri il menu', help = 'Metti un pannello LED', help_staff = 'Staff: rimuove tutti i pannelli. Con un numero: quelli entro tanti metri.',

    ready = {
        { 'INCIDENTE', 'RALLENTARE' }, { 'STRADA', 'CHIUSA' }, { 'SEGUIRE', 'DEVIAZIONE' }, { 'LAVORI', 'IN CORSO' },
        { 'CONTROLLO', 'DI POLIZIA' }, { 'CORSIA', 'SINISTRA', arrow = 'run_left' }, { 'CORSIA', 'DESTRA', arrow = 'run_right' }, { 'SOCCORSI', 'IN AZIONE', 'RALLENTARE' },
        { 'USCITA', 'CHIUSA' }, { 'EVENTO', arrow = 'right' }, { 'GUIDARE', 'PIANO' }, { 'GRAZIE', 'BUON', 'VIAGGIO' },
    },
    jokes = { { 'ATTENZIONE', 'ZOMBIE' }, { 'SI SALVI', 'CHI PUÒ' }, { 'PIZZA', 'GRATIS', arrow = 'right' }, { 'VI STIAMO', 'GUARDANDO' } },
}

Texts.nl = {
    title = 'Ledbord', trailer = 'Aanhanger', tripod = 'Statief',
    page = 'Pagina %d', line = 'Regel %d',
    arrow = 'Pijl', none = 'Geen pijl', left = 'Pijl naar links', right = 'Pijl naar rechts', both = 'Pijl naar beide kanten', up = 'Pijl rechtdoor', run_left = 'Lopende pijl naar links', run_right = 'Lopende pijl naar rechts',
    colour = 'Kleur', amber = 'Amber', white = 'Wit', red = 'Rood', green = 'Groen', flash = 'Knipperen',
    messages = 'Kant-en-klare teksten', clear = 'Pagina leegmaken',
    slow = 'Auto\'s rijden langzamer', keep = 'Bewaren na een herstart',
    place = 'Plaatsen', show = 'Tonen',
    enter = 'Enter', next_line = 'Volgende regel', esc = 'Esc', close = 'Sluiten',
    not_there = 'Het bord heeft deze letter niet',
    too_long = 'Te lang voor het bord', empty = 'Typ iets of kies een pijl', bad_word = 'Dit woord mag niet op een bord',
    no_right = 'Je mag geen borden plaatsen.', too_many = 'Je hebt al %d borden. Ruim er eerst een op.', full = 'Er staan al te veel borden op deze server.',
    gone = 'Dit bord is er niet meer.', quick = 'Een moment, alsjeblieft.', not_now = 'Dat kan nu niet.', failed = 'Dat is niet gelukt. Probeer het nog eens.',
    broken = 'De borden zijn niet volledig geïnstalleerd. Meld het aan de staff.',
    too_far = 'Te ver weg', too_steep = 'Te steil hier', in_water = 'Niet in het water', in_vehicle = 'Stap eerst uit het voertuig', no_ground = 'Hier is geen grond', taken = 'Hier staat al een bord', blocked = 'Er staat iets in de weg',
    put = 'Plaatsen', turn = 'Draaien', back = 'Terug naar de tekst', stop = 'Stoppen', working = 'Bezig met het bord: %d s',
    change = 'Tekst wijzigen', pack = 'Opruimen', hold = 'Houd %s ingedrukt om op te ruimen', tamper = 'Met het bord knoeien',
    cleared = 'Borden weggehaald: %d', key = 'Ledbord: menu openen', help = 'Een ledbord plaatsen', help_staff = 'Staff: haalt alle borden weg. Met een getal: die binnen zoveel meter.',

    ready = {
        { 'ONGEVAL', 'RIJD', 'LANGZAAM' }, { 'WEG', 'AFGESLOTEN' }, { 'VOLG', 'OMLEIDING' }, { 'WERK IN', 'UITVOERING' },
        { 'POLITIE-', 'CONTROLE' }, { 'LINKS', 'HOUDEN', arrow = 'run_left' }, { 'RECHTS', 'HOUDEN', arrow = 'run_right' }, { 'HULPDIENST', 'GEEF', 'RUIMTE' },
        { 'AFRIT', 'DICHT' }, { 'PARKEREN', arrow = 'right' }, { 'RIJD', 'LANGZAAM' }, { 'BEDANKT', 'GOEDE REIS' },
    },
    jokes = { { 'PAS OP', 'ZOMBIES' }, { 'REN VOOR', 'JE LEVEN' }, { 'GRATIS', 'DONUTS', arrow = 'right' }, { 'WIJ', 'ZIEN', 'JOU' } },
}

Texts.pl = {
    title = 'Tablica LED', trailer = 'Przyczepa', tripod = 'Statyw',
    page = 'Strona %d', line = 'Wiersz %d',
    arrow = 'Strzałka', none = 'Bez strzałki', left = 'Strzałka w lewo', right = 'Strzałka w prawo', both = 'Strzałka w obie strony', up = 'Strzałka prosto', run_left = 'Biegnąca strzałka w lewo', run_right = 'Biegnąca strzałka w prawo',
    colour = 'Kolor', amber = 'Bursztynowy', white = 'Biały', red = 'Czerwony', green = 'Zielony', flash = 'Miganie',
    messages = 'Gotowe teksty', clear = 'Wyczyść stronę',
    slow = 'Auta zwalniają', keep = 'Zostaw po restarcie',
    place = 'Postaw', show = 'Pokaż',
    enter = 'Enter', next_line = 'Następny wiersz', esc = 'Esc', close = 'Zamknij',
    not_there = 'Tablica nie ma tego znaku',
    too_long = 'Za długie na tablicę', empty = 'Wpisz tekst albo wybierz strzałkę', bad_word = 'To słowo jest niedozwolone na tablicy',
    no_right = 'Nie możesz stawiać tablic.', too_many = 'Twoje tablice: %d. Najpierw zabierz jedną.', full = 'Na tym serwerze jest już za dużo tablic.',
    gone = 'Tej tablicy już nie ma.', quick = 'Chwileczkę.', not_now = 'Teraz nie możesz tego zrobić.', failed = 'Nie udało się. Spróbuj jeszcze raz.',
    broken = 'Tablice nie są w pełni zainstalowane. Powiadom administrację.',
    too_far = 'Za daleko', too_steep = 'Tu jest za stromo', in_water = 'Nie w wodzie', in_vehicle = 'Najpierw wysiądź z pojazdu', no_ground = 'Tu nie ma podłoża', taken = 'Tu stoi już inna tablica', blocked = 'Coś tu stoi na drodze',
    put = 'Postaw', turn = 'Obróć', back = 'Wróć do tekstu', stop = 'Przerwij', working = 'Praca przy tablicy: %d s',
    change = 'Zmień tekst', pack = 'Zabierz', hold = 'Przytrzymaj %s, aby zabrać', tamper = 'Majstruj przy tablicy',
    cleared = 'Usunięte tablice: %d', key = 'Tablica LED: otwórz menu', help = 'Postaw tablicę LED', help_staff = 'Administracja: usuwa wszystkie tablice. Z liczbą: te w promieniu tylu metrów.',

    ready = {
        { 'WYPADEK', 'ZWOLNIJ' }, { 'DROGA', 'ZAMKNIĘTA' }, { 'OBJAZD', arrow = 'right' }, { 'ROBOTY', 'DROGOWE' },
        { 'KONTROLA', 'POLICYJNA' }, { 'LEWY', 'PAS', arrow = 'run_left' }, { 'PRAWY', 'PAS', arrow = 'run_right' }, { 'AKCJA', 'RATUNKOWA', 'ZWOLNIJ' },
        { 'ZJAZD', 'ZAMKNIĘTY' }, { 'PARKING', arrow = 'right' }, { 'JEDŹ', 'POWOLI' }, { 'DZIĘKUJEMY', 'SZEROKIEJ', 'DROGI' },
    },
    jokes = { { 'UWAGA', 'ZOMBIE' }, { 'RATUJ SIĘ', 'KTO MOŻE' }, { 'DARMOWE', 'PĄCZKI', arrow = 'right' }, { 'WIDZIMY', 'CIĘ' } },
}

-- The hints in the game do without ğ, ş, ı and İ, because the game's own letters may not have them.
Texts.tr = {
    title = 'LED tabela', trailer = 'Römork', tripod = 'Tripod',
    page = '%d. sayfa', line = '%d. satır',
    arrow = 'Ok', none = 'Ok yok', left = 'Sola ok', right = 'Sağa ok', both = 'İki yöne ok', up = 'Düz ok', run_left = 'Sola kayan ok', run_right = 'Sağa kayan ok',
    colour = 'Renk', amber = 'Sarı', white = 'Beyaz', red = 'Kırmızı', green = 'Yeşil', flash = 'Yanıp sönme',
    messages = 'Hazır yazılar', clear = 'Sayfayı temizle',
    slow = 'Araçlar yavaşlasın', keep = 'Yeniden başlatınca kalsın',
    place = 'Yerleştir', show = 'Göster',
    enter = 'Enter', next_line = 'Sonraki satır', esc = 'Esc', close = 'Kapat',
    not_there = 'Bu harf tabelada yok',
    too_long = 'Tabela için çok uzun', empty = 'Metin ya da ok gerekli', bad_word = 'Bu kelime tabelada yasak',
    no_right = 'Tabela kurma yetkiniz yok.', too_many = 'Size ait %d tabela var. Önce birini toplamak gerek.', full = 'Bu sunucuda çok fazla tabela var.',
    gone = 'Bu tabela yok oldu.', quick = 'Bir saniye.', not_now = 'Bu durumda olmaz.', failed = 'Hata oldu. Tekrar deneyin.',
    broken = 'Tabelalar eksik kurulu. Lütfen yetkililere bildirin.',
    too_far = 'Çok uzak', too_steep = 'Zemin çok dik', in_water = 'Suda olmaz', in_vehicle = 'Önce araçtan inin', no_ground = 'Burada zemin yok', taken = 'Burada zaten bir tabela var', blocked = 'Burada bir engel var',
    put = 'Kur', turn = 'Döndür', back = 'Metne dön', stop = 'Vazgeç', working = 'Kalan süre: %d sn',
    change = 'Metni düzenle', pack = 'Topla', hold = '%s uzun bas: topla', tamper = 'Tabelayla oyna',
    cleared = 'Toplanan tabela: %d', key = 'LED tabela: menüyü aç', help = 'LED tabela kur', help_staff = 'Yetkililer: tüm tabelaları kaldırır. Sayı yazılırsa: o kadar metre içindekileri.',

    ready = {
        { 'KAZA VAR', 'YAVAŞLAYIN' }, { 'YOL', 'KAPALI' }, { 'TALİ YOL', arrow = 'right' }, { 'YOL', 'ÇALIŞMASI' },
        { 'POLİS', 'KONTROLÜ' }, { 'SOLDAN', 'GİDİN', arrow = 'run_left' }, { 'SAĞDAN', 'GİDİN', arrow = 'run_right' }, { 'ACİL DURUM', 'YOL VERİN' },
        { 'ÇIKIŞ', 'KAPALI' }, { 'OTOPARK', arrow = 'right' }, { 'YAVAŞ', 'GİDİN' }, { 'TEŞEKKÜRLER', 'İYİ', 'YOLCULUKLAR' },
    },
    jokes = { { 'DİKKAT', 'ZOMBİ VAR' }, { 'CANINI', 'SEVEN', 'KAÇSIN' }, { 'BEDAVA', 'DONUT', arrow = 'right' }, { 'SİZİ', 'İZLİYORUZ' } },
}
