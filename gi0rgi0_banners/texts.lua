-- The words of the list on the screen and the short lines above the map. For another language copy one block, change the two letters to those of txAdmin
-- (Settings, General, Language) and translate it. A language without a block of its own shows English, and so does a line that is missing.
-- "%s" and "%d" stand where a name or a number comes.
Texts = {}

Texts.en = {
    -- the list, while an admin chooses
    title = 'Street banners', count = '%d posts, %d banners', instead = 'The banners in %s come down.',
    every = 'Lamp posts', every_1 = 'Every one', every_2 = 'Every second one', every_3 = 'Every third one',
    sides = 'Side', sides_both = 'Both sides', sides_road = 'Towards the road', sides_walk = 'Away from the road',
    shape = 'Shape', shape_a = 'Straight', shape_b = 'Swallowtail',
    up = 'Height', set = 'Pictures',
    hang = 'Hang them up', cancel = 'Cancel', choose = 'Choose', change = 'Change',
    searching = 'Looking for the lamp posts',
    -- the sets of pictures
    set_auto = 'By the date', set_own = 'Your own', set_valentine = 'Valentine\'s Day', set_easter = 'Easter', set_summer = 'Summer', set_halloween = 'Halloween', set_christmas = 'Christmas',
    -- the lines above the map
    hung = 'Banners in %s: %d', down = 'The banners are down.', up_again = 'The banners hang again.',
    now_shows = 'The banners show: %s', now_auto = 'The banners go by the date again. Today: %s', which_set = 'These sets of pictures exist: %s',
    nothing = 'No banners hang yet. Stand in a street and type /%s.',
    no_right = 'You may not hang street banners.', not_now = 'You cannot do that now.', quick = 'One moment, please.', failed = 'That did not work. Try again.',
    no_street = 'There is no street here.', no_lamps = 'No lamp posts were found in this street.', too_far = 'You are too far away from this street.',
    no_pictures = 'There are no pictures for the banners. The server console says more.', broken = 'The banners are not installed completely. Please tell the staff.',
    help = 'Hang banners on the lamp posts of the street where you stand', help_word = 'off, on, set christmas, set auto',
}

Texts.fr = {
    title = 'Bannières de rue', count = '%d poteaux, %d bannières', instead = 'Les bannières de %s seront enlevées.',
    every = 'Lampadaires', every_1 = 'Tous', every_2 = 'Un sur deux', every_3 = 'Un sur trois',
    sides = 'Côté', sides_both = 'Des deux côtés', sides_road = 'Vers la route', sides_walk = 'Loin de la route',
    shape = 'Forme', shape_a = 'Droite', shape_b = 'À deux pointes',
    up = 'Hauteur', set = 'Images',
    hang = 'Accrocher', cancel = 'Annuler', choose = 'Choisir', change = 'Changer',
    searching = 'Recherche des lampadaires',
    set_auto = 'Selon la date', set_own = 'Les vôtres', set_valentine = 'Saint-Valentin', set_easter = 'Pâques', set_summer = 'Été', set_halloween = 'Halloween', set_christmas = 'Noël',
    hung = 'Bannières dans %s : %d', down = 'Les bannières sont enlevées.', up_again = 'Les bannières sont de retour.',
    now_shows = 'Les bannières montrent : %s', now_auto = 'Les bannières suivent de nouveau la date. Aujourd\'hui : %s', which_set = 'Les séries d\'images qui existent : %s',
    nothing = 'Aucune bannière pour le moment. Placez-vous dans une rue et tapez /%s.',
    no_right = 'Vous ne pouvez pas accrocher de bannières.', not_now = 'Impossible pour le moment.', quick = 'Un instant, s\'il vous plaît.', failed = 'Cela n\'a pas marché. Réessayez.',
    no_street = 'Il n\'y a pas de rue ici.', no_lamps = 'Aucun lampadaire trouvé dans cette rue.', too_far = 'Vous êtes trop loin de cette rue.',
    no_pictures = 'Il n\'y a pas d\'images pour les bannières. La console du serveur en dit plus.', broken = 'Les bannières ne sont pas installées complètement. Prévenez le staff.',
    help = 'Accrocher des bannières aux lampadaires de la rue où vous êtes', help_word = 'off, on, set christmas, set auto',
}

Texts.de = {
    title = 'Straßenbanner', count = '%d Masten, %d Banner', instead = 'Die Banner in %s werden abgenommen.',
    every = 'Laternen', every_1 = 'Jede', every_2 = 'Jede zweite', every_3 = 'Jede dritte',
    sides = 'Seite', sides_both = 'Beide Seiten', sides_road = 'Zur Straße', sides_walk = 'Von der Straße weg',
    shape = 'Form', shape_a = 'Gerade', shape_b = 'Schwalbenschwanz',
    up = 'Höhe', set = 'Bilder',
    hang = 'Aufhängen', cancel = 'Abbrechen', choose = 'Auswählen', change = 'Ändern',
    searching = 'Laternen werden gesucht',
    set_auto = 'Nach Datum', set_own = 'Eure eigenen', set_valentine = 'Valentinstag', set_easter = 'Ostern', set_summer = 'Sommer', set_halloween = 'Halloween', set_christmas = 'Weihnachten',
    hung = 'Banner in %s: %d', down = 'Die Banner sind abgenommen.', up_again = 'Die Banner hängen wieder.',
    now_shows = 'Die Banner zeigen jetzt: %s', now_auto = 'Die Banner richten sich wieder nach dem Datum. Heute: %s', which_set = 'Diese Bilder gibt es: %s',
    nothing = 'Es hängen noch keine Banner. Stell dich in eine Straße und gib /%s ein.',
    no_right = 'Du darfst keine Banner aufhängen.', not_now = 'Das geht gerade nicht.', quick = 'Einen Moment, bitte.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    no_street = 'Hier ist keine Straße.', no_lamps = 'In dieser Straße wurden keine Laternen gefunden.', too_far = 'Du bist zu weit von dieser Straße weg.',
    no_pictures = 'Es gibt keine Bilder für die Banner. Mehr steht in der Server-Konsole.', broken = 'Die Banner sind nicht vollständig installiert. Sag bitte dem Team Bescheid.',
    help = 'Banner an die Laternen der Straße hängen, in der du stehst', help_word = 'off, on, set christmas, set auto',
}

Texts.es = {
    title = 'Banderolas', count = '%d farolas, %d banderolas', instead = 'Se quitan las banderolas de %s.',
    every = 'Farolas', every_1 = 'Todas', every_2 = 'Una de cada dos', every_3 = 'Una de cada tres',
    sides = 'Lado', sides_both = 'Ambos lados', sides_road = 'Hacia la calle', sides_walk = 'Hacia la acera',
    shape = 'Forma', shape_a = 'Recta', shape_b = 'Cola de golondrina',
    up = 'Altura', set = 'Imágenes',
    hang = 'Colgar', cancel = 'Cancelar', choose = 'Elegir', change = 'Cambiar',
    searching = 'Buscando las farolas',
    set_auto = 'Según la fecha', set_own = 'Las vuestras', set_valentine = 'San Valentín', set_easter = 'Pascua', set_summer = 'Verano', set_halloween = 'Halloween', set_christmas = 'Navidad',
    hung = 'Banderolas en %s: %d', down = 'Las banderolas están quitadas.', up_again = 'Las banderolas vuelven a colgar.',
    now_shows = 'Las banderolas muestran: %s', now_auto = 'Las banderolas siguen otra vez la fecha. Hoy: %s', which_set = 'Estas son las series de imágenes: %s',
    nothing = 'Todavía no cuelga ninguna banderola. Ponte en una calle y escribe /%s.',
    no_right = 'No puedes colgar banderolas.', not_now = 'Ahora no puedes hacer eso.', quick = 'Un momento, por favor.', failed = 'No ha funcionado. Inténtalo otra vez.',
    no_street = 'Aquí no hay ninguna calle.', no_lamps = 'No se han encontrado farolas en esta calle.', too_far = 'Estás demasiado lejos de esta calle.',
    no_pictures = 'No hay imágenes para las banderolas. La consola del servidor dice más.', broken = 'Las banderolas no están instaladas por completo. Avisa al staff.',
    help = 'Colgar banderolas en las farolas de la calle donde estás', help_word = 'off, on, set christmas, set auto',
}

Texts.pt = {
    title = 'Banners de rua', count = '%d postes, %d banners', instead = 'Os banners de %s serão retirados.',
    every = 'Postes de luz', every_1 = 'Todos', every_2 = 'Um a cada dois', every_3 = 'Um a cada três',
    sides = 'Lado', sides_both = 'Os dois lados', sides_road = 'Para a rua', sides_walk = 'Para a calçada',
    shape = 'Forma', shape_a = 'Reta', shape_b = 'Cauda de andorinha',
    up = 'Altura', set = 'Imagens',
    hang = 'Pendurar', cancel = 'Cancelar', choose = 'Escolher', change = 'Mudar',
    searching = 'À procura dos postes',
    set_auto = 'Pela data', set_own = 'As suas', set_valentine = 'Dia de São Valentim', set_easter = 'Páscoa', set_summer = 'Verão', set_halloween = 'Halloween', set_christmas = 'Natal',
    hung = 'Banners em %s: %d', down = 'Os banners foram retirados.', up_again = 'Os banners estão de volta.',
    now_shows = 'Os banners mostram: %s', now_auto = 'Os banners seguem de novo a data. Hoje: %s', which_set = 'Existem estas séries de imagens: %s',
    nothing = 'Ainda não há banners. Fique numa rua e escreva /%s.',
    no_right = 'Você não pode pendurar banners.', not_now = 'Agora não é possível.', quick = 'Um momento, por favor.', failed = 'Não funcionou. Tente outra vez.',
    no_street = 'Aqui não há nenhuma rua.', no_lamps = 'Nenhum poste de luz foi encontrado nesta rua.', too_far = 'Você está longe demais desta rua.',
    no_pictures = 'Não há imagens para os banners. O console do servidor diz mais.', broken = 'Os banners não estão instalados por completo. Avise a equipe.',
    help = 'Pendurar banners nos postes da rua em que você está', help_word = 'off, on, set christmas, set auto',
}

Texts.it = {
    title = 'Stendardi', count = '%d lampioni, %d stendardi', instead = 'Gli stendardi in %s vengono tolti.',
    every = 'Lampioni', every_1 = 'Tutti', every_2 = 'Uno sì e uno no', every_3 = 'Uno ogni tre',
    sides = 'Lato', sides_both = 'Tutti e due i lati', sides_road = 'Verso la strada', sides_walk = 'Verso il marciapiede',
    shape = 'Forma', shape_a = 'Dritta', shape_b = 'A coda di rondine',
    up = 'Altezza', set = 'Immagini',
    hang = 'Appendi', cancel = 'Annulla', choose = 'Scegli', change = 'Cambia',
    searching = 'Ricerca dei lampioni',
    set_auto = 'Secondo la data', set_own = 'Le vostre', set_valentine = 'San Valentino', set_easter = 'Pasqua', set_summer = 'Estate', set_halloween = 'Halloween', set_christmas = 'Natale',
    hung = 'Stendardi in %s: %d', down = 'Gli stendardi sono stati tolti.', up_again = 'Gli stendardi sono di nuovo appesi.',
    now_shows = 'Gli stendardi mostrano: %s', now_auto = 'Gli stendardi seguono di nuovo la data. Oggi: %s', which_set = 'Esistono queste serie di immagini: %s',
    nothing = 'Non ci sono ancora stendardi. Mettiti in una strada e scrivi /%s.',
    no_right = 'Non puoi appendere stendardi.', not_now = 'Adesso non puoi farlo.', quick = 'Un momento, per favore.', failed = 'Non ha funzionato. Riprova.',
    no_street = 'Qui non c\'è nessuna strada.', no_lamps = 'Nessun lampione trovato in questa strada.', too_far = 'Sei troppo lontano da questa strada.',
    no_pictures = 'Non ci sono immagini per gli stendardi. La console del server dice di più.', broken = 'Gli stendardi non sono installati del tutto. Avvisa lo staff.',
    help = 'Appendi stendardi ai lampioni della strada in cui ti trovi', help_word = 'off, on, set christmas, set auto',
}

Texts.nl = {
    title = 'Straatbanieren', count = '%d palen, %d banieren', instead = 'De banieren in %s gaan weg.',
    every = 'Lantaarnpalen', every_1 = 'Elke paal', every_2 = 'Elke tweede', every_3 = 'Elke derde',
    sides = 'Kant', sides_both = 'Beide kanten', sides_road = 'Naar de weg', sides_walk = 'Van de weg af',
    shape = 'Vorm', shape_a = 'Recht', shape_b = 'Zwaluwstaart',
    up = 'Hoogte', set = 'Afbeeldingen',
    hang = 'Ophangen', cancel = 'Annuleren', choose = 'Kiezen', change = 'Wijzigen',
    searching = 'Lantaarnpalen zoeken',
    set_auto = 'Volgens de datum', set_own = 'Jullie eigen', set_valentine = 'Valentijnsdag', set_easter = 'Pasen', set_summer = 'Zomer', set_halloween = 'Halloween', set_christmas = 'Kerst',
    hung = 'Banieren in %s: %d', down = 'De banieren zijn weg.', up_again = 'De banieren hangen er weer.',
    now_shows = 'De banieren tonen: %s', now_auto = 'De banieren volgen weer de datum. Vandaag: %s', which_set = 'Deze reeksen afbeeldingen zijn er: %s',
    nothing = 'Er hangen nog geen banieren. Ga in een straat staan en typ /%s.',
    no_right = 'Je mag geen banieren ophangen.', not_now = 'Dat kan nu niet.', quick = 'Een moment, alsjeblieft.', failed = 'Dat is niet gelukt. Probeer het nog eens.',
    no_street = 'Hier is geen straat.', no_lamps = 'In deze straat zijn geen lantaarnpalen gevonden.', too_far = 'Je bent te ver van deze straat.',
    no_pictures = 'Er zijn geen afbeeldingen voor de banieren. In de serverconsole staat meer.', broken = 'De banieren zijn niet volledig geïnstalleerd. Vertel het de staff.',
    help = 'Hang banieren aan de lantaarnpalen van de straat waar je staat', help_word = 'off, on, set christmas, set auto',
}

Texts.pl = {
    title = 'Banery uliczne', count = 'Słupy: %d, banery: %d', instead = 'Banery z %s zostaną zdjęte.',
    every = 'Latarnie', every_1 = 'Każda', every_2 = 'Co druga', every_3 = 'Co trzecia',
    sides = 'Strona', sides_both = 'Obie strony', sides_road = 'Do ulicy', sides_walk = 'Od ulicy',
    shape = 'Kształt', shape_a = 'Prosty', shape_b = 'Jaskółczy ogon',
    up = 'Wysokość', set = 'Obrazy',
    hang = 'Powieś', cancel = 'Anuluj', choose = 'Wybierz', change = 'Zmień',
    searching = 'Szukanie latarni',
    set_auto = 'Według daty', set_own = 'Wasze własne', set_valentine = 'Walentynki', set_easter = 'Wielkanoc', set_summer = 'Lato', set_halloween = 'Halloween', set_christmas = 'Boże Narodzenie',
    hung = 'Banery w %s: %d', down = 'Banery są zdjęte.', up_again = 'Banery znowu wiszą.',
    now_shows = 'Banery pokazują: %s', now_auto = 'Banery znowu zmieniają się według daty. Dzisiaj: %s', which_set = 'Są takie zestawy obrazów: %s',
    nothing = 'Nie wisi jeszcze żaden baner. Stań na ulicy i wpisz /%s.',
    no_right = 'Nie możesz wieszać banerów.', not_now = 'Teraz nie możesz tego zrobić.', quick = 'Chwileczkę.', failed = 'Nie udało się. Spróbuj jeszcze raz.',
    no_street = 'Tu nie ma ulicy.', no_lamps = 'Na tej ulicy nie znaleziono latarni.', too_far = 'Jesteś za daleko od tej ulicy.',
    no_pictures = 'Nie ma obrazów na banery. Więcej jest w konsoli serwera.', broken = 'Banery nie są zainstalowane w całości. Powiedz o tym administracji.',
    help = 'Powieś banery na latarniach ulicy, na której stoisz', help_word = 'off, on, set christmas, set auto',
}

-- The lines above the map and the names of the sets do without ğ, ş, ı and İ, because the game's own letters may not have them.
Texts.tr = {
    title = 'Cadde flamaları', count = '%d direk, %d flama', instead = 'Buradaki flamalar iner: %s',
    every = 'Direkler', every_1 = 'Hepsi', every_2 = 'İki direkte bir', every_3 = 'Üç direkte bir',
    sides = 'Taraf', sides_both = 'İki taraf', sides_road = 'Yola doğru', sides_walk = 'Kaldırıma doğru',
    shape = 'Şekil', shape_a = 'Düz', shape_b = 'Kırlangıç kuyruğu',
    up = 'Yükseklik', set = 'Resimler',
    hang = 'As', cancel = 'Vazgeç', choose = 'Seç', change = 'Değiştir',
    searching = 'Direkler aranıyor',
    set_auto = 'Tarihe göre', set_own = 'Kendi resimleriniz', set_valentine = 'Sevgililer Günü', set_easter = 'Paskalya', set_summer = 'Yaz', set_halloween = 'Halloween', set_christmas = 'Noel',
    hung = '%s: %d flama', down = 'Flamalar indirildi.', up_again = 'Flamalar yeniden yerinde.',
    now_shows = 'Flamalardaki resimler: %s', now_auto = 'Flamalar yine tarihe göre. Bugün: %s', which_set = 'Mevcut resim setleri: %s',
    nothing = 'Henüz flama yok. Bir caddede durup /%s komutunu verin.',
    no_right = 'Flama asma yetkiniz yok.', not_now = 'Bu durumda olmaz.', quick = 'Bir saniye.', failed = 'Hata oldu. Tekrar deneyin.',
    no_street = 'Burada cadde yok.', no_lamps = 'Bu caddede uygun direk yok.', too_far = 'Bu cadde çok uzakta.',
    no_pictures = 'Flamalar için resim yok. Nedeni sunucu konsolunda.', broken = 'Flamalar eksik kurulu. Lütfen yetkililere bildirin.',
    help = 'Bulunduğunuz caddenin direklerine flama asar', help_word = 'off, on, set christmas, set auto',
}
