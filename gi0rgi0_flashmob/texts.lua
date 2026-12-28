-- What the player reads. For another language copy one block, change the two letters to those of txAdmin (Settings, General, Language) and translate it.
-- A language without a block of its own shows English, and so does a line that is missing. %d = a number, %s = the command, %% = the sign for per cent.
-- Turkish without its dotless i and its s with a tail, except in the menu (the last three lines of each block): the letters of the game do not have them.
Texts = {}

Texts.en = {
    no_right = 'You have no right to do that.', not_now = 'You cannot do that now.', failed = 'That did not work. Please try again.',
    in_vehicle = 'Get out of the vehicle first.', in_water = 'Not in the water.', no_room = 'There is not enough room here for so many people.',
    pause = 'You have just had one. The next one is possible in %d min.', rest = 'There has just been one here. The next one is possible in %d min.',
    limit = 'Too many flash mobs at the same time (limit: %d). Wait until one has ended.', too_close = 'Another flash mob is too close.', too_far = 'Too far away.',
    not_here = 'Flash mobs are not allowed at this place.', only_there = 'Not here. Flash mobs have their own places on this server.',
    gone = 'It is over already.', none = 'No flash mob of yours is running.', cleared = 'Flash mobs ended: %d',
    usage = 'Possible: /%s %s, stop or volume 40', volume_is = 'Music of the flash mobs: %d %%',
    join = 'Dance along', walk_away = 'Walk away to stop dancing', other_move = 'Other move', end_it = 'End it',
    help = 'Start a flash mob: choose the music, and the street dances with you',
    help_word = 'No word: the menu. A style: it begins at once. stop: ends yours. volume 40: how loud you hear it. Staff: clear ends all of them', key = 'Flash mob: open the menu',
    menu_title = 'Flash mob', menu_choose = 'Choose the music. The street dances with you.', menu_volume = 'Volume', menu_off = 'off',
    menu_start = 'Start', menu_close = 'Close', menu_wait = 'Looking for room …', menu_failed = 'That did not work. Please try again.',
    menu_style = 'next style',
}

Texts.fr = {
    no_right = 'Vous n\'avez pas le droit de faire cela.', not_now = 'Impossible pour le moment.', failed = 'Cela n\'a pas marché. Réessayez.',
    in_vehicle = 'Descendez d\'abord du véhicule.', in_water = 'Pas dans l\'eau.', no_room = 'Il n\'y a pas assez de place ici pour autant de monde.',
    pause = 'Vous venez d\'en faire une. La prochaine est possible dans %d min.', rest = 'Il vient d\'y en avoir une ici. La prochaine est possible dans %d min.',
    limit = 'Trop de flash mobs en même temps (maximum : %d). Attendez la fin de l\'une d\'elles.', too_close = 'Une autre flash mob est trop proche.', too_far = 'Trop loin.',
    not_here = 'Les flash mobs ne sont pas autorisées à cet endroit.', only_there = 'Pas ici. Sur ce serveur, les flash mobs ont leurs propres lieux.',
    gone = 'C\'est déjà fini.', none = 'Vous n\'avez pas de flash mob en cours.', cleared = 'Flash mobs terminées : %d',
    usage = 'Possible : /%s %s, stop ou volume 40', volume_is = 'Musique des flash mobs : %d %%',
    join = 'Danser avec eux', walk_away = 'Marchez pour arrêter de danser', other_move = 'Autre pas', end_it = 'Terminer',
    help = 'Lancer une flash mob : choisissez la musique, la rue danse avec vous',
    help_word = 'Rien : le menu. Un style : ça commence tout de suite. stop : termine la vôtre. volume 40 : votre volume. Staff : clear les termine toutes', key = 'Flash mob : ouvrir le menu',
    menu_title = 'Flash mob', menu_choose = 'Choisissez la musique. La rue danse avec vous.', menu_volume = 'Volume', menu_off = 'muet',
    menu_start = 'Lancer', menu_close = 'Fermer', menu_wait = 'Recherche de place …', menu_failed = 'Cela n\'a pas marché. Réessayez.',
    menu_style = 'style suivant',
}

Texts.de = {
    no_right = 'Das darfst du nicht.', not_now = 'Das geht gerade nicht.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    in_vehicle = 'Steig erst aus dem Fahrzeug aus.', in_water = 'Nicht im Wasser.', no_room = 'Hier ist nicht genug Platz für so viele Leute.',
    pause = 'Du hattest gerade erst einen. Der nächste geht in %d Min.', rest = 'Hier war gerade erst einer. Der nächste geht in %d Min.',
    limit = 'Zu viele Flashmobs gleichzeitig (höchstens %d). Warte, bis einer vorbei ist.', too_close = 'Ein anderer Flashmob ist zu nah.', too_far = 'Zu weit weg.',
    not_here = 'An diesem Ort sind Flashmobs nicht erlaubt.', only_there = 'Hier nicht. Auf diesem Server haben Flashmobs ihre eigenen Plätze.',
    gone = 'Er ist schon vorbei.', none = 'Von dir läuft gerade kein Flashmob.', cleared = 'Beendete Flashmobs: %d',
    usage = 'Möglich: /%s %s, stop oder volume 40', volume_is = 'Musik der Flashmobs: %d %%',
    join = 'Mittanzen', walk_away = 'Geh los, um aufzuhören', other_move = 'Andere Bewegung', end_it = 'Beenden',
    help = 'Einen Flashmob starten: Wähl die Musik, und die Straße tanzt mit',
    help_word = 'Ohne Wort: das Menü. Ein Stil: es geht sofort los. stop: beendet deinen. volume 40: wie laut du es hörst. Team: clear beendet alle', key = 'Flashmob: Menü öffnen',
    menu_title = 'Flashmob', menu_choose = 'Wähl die Musik. Die Straße tanzt mit.', menu_volume = 'Lautstärke', menu_off = 'aus',
    menu_start = 'Starten', menu_close = 'Schließen', menu_wait = 'Suche Platz …', menu_failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    menu_style = 'nächster Stil',
}

Texts.es = {
    no_right = 'No tienes permiso para eso.', not_now = 'Ahora no puedes hacerlo.', failed = 'No ha funcionado. Inténtalo otra vez.',
    in_vehicle = 'Baja primero del vehículo.', in_water = 'En el agua no.', no_room = 'Aquí no hay sitio para tanta gente.',
    pause = 'Acabas de hacer uno. El próximo será posible en %d min.', rest = 'Aquí acaba de haber uno. El próximo será posible en %d min.',
    limit = 'Demasiados flash mobs a la vez (máximo: %d). Espera a que termine uno.', too_close = 'Hay otro flash mob demasiado cerca.', too_far = 'Demasiado lejos.',
    not_here = 'En este lugar no se permiten flash mobs.', only_there = 'Aquí no. En este servidor los flash mobs tienen sus propios lugares.',
    gone = 'Ya ha terminado.', none = 'No tienes ningún flash mob en marcha.', cleared = 'Flash mobs terminados: %d',
    usage = 'Posible: /%s %s, stop o volume 40', volume_is = 'Música de los flash mobs: %d %%',
    join = 'Bailar con ellos', walk_away = 'Camina para dejar de bailar', other_move = 'Otro paso', end_it = 'Terminar',
    help = 'Empezar un flash mob: elige la música y la calle baila contigo',
    help_word = 'Nada: el menú. Un estilo: empieza enseguida. stop: termina el tuyo. volume 40: tu volumen. Staff: clear los termina todos', key = 'Flash mob: abrir el menú',
    menu_title = 'Flash mob', menu_choose = 'Elige la música. La calle baila contigo.', menu_volume = 'Volumen', menu_off = 'apagado',
    menu_start = 'Empezar', menu_close = 'Cerrar', menu_wait = 'Buscando sitio …', menu_failed = 'No ha funcionado. Inténtalo otra vez.',
    menu_style = 'siguiente estilo',
}

Texts.pt = {
    no_right = 'Não tens permissão para isso.', not_now = 'Agora não podes fazer isso.', failed = 'Não funcionou. Tenta outra vez.',
    in_vehicle = 'Sai primeiro do veículo.', in_water = 'Na água não.', no_room = 'Aqui não há espaço para tanta gente.',
    pause = 'Acabaste de fazer um. O próximo é possível daqui a %d min.', rest = 'Acabou de haver um aqui. O próximo é possível daqui a %d min.',
    limit = 'Demasiados flash mobs ao mesmo tempo (máximo: %d). Espera que um termine.', too_close = 'Há outro flash mob demasiado perto.', too_far = 'Demasiado longe.',
    not_here = 'Neste lugar não são permitidos flash mobs.', only_there = 'Aqui não. Neste servidor os flash mobs têm os seus próprios lugares.',
    gone = 'Já acabou.', none = 'Não tens nenhum flash mob a decorrer.', cleared = 'Flash mobs terminados: %d',
    usage = 'Possível: /%s %s, stop ou volume 40', volume_is = 'Música dos flash mobs: %d %%',
    join = 'Dançar com eles', walk_away = 'Anda para parar de dançar', other_move = 'Outro passo', end_it = 'Terminar',
    help = 'Começar um flash mob: escolhe a música e a rua dança contigo',
    help_word = 'Nada: o menu. Um estilo: começa logo. stop: termina o teu. volume 40: o teu volume. Staff: clear termina todos', key = 'Flash mob: abrir o menu',
    menu_title = 'Flash mob', menu_choose = 'Escolhe a música. A rua dança contigo.', menu_volume = 'Volume', menu_off = 'desligado',
    menu_start = 'Começar', menu_close = 'Fechar', menu_wait = 'À procura de espaço …', menu_failed = 'Não funcionou. Tenta outra vez.',
    menu_style = 'estilo seguinte',
}

Texts.it = {
    no_right = 'Non hai il permesso di farlo.', not_now = 'Adesso non si può.', failed = 'Non ha funzionato. Riprova.',
    in_vehicle = 'Prima scendi dal veicolo.', in_water = 'Non in acqua.', no_room = 'Qui non c\'è posto per così tanta gente.',
    pause = 'Ne hai appena fatto uno. Il prossimo è possibile tra %d min.', rest = 'Qui ce n\'è appena stato uno. Il prossimo è possibile tra %d min.',
    limit = 'Troppi flash mob insieme (massimo: %d). Aspetta che uno finisca.', too_close = 'Un altro flash mob è troppo vicino.', too_far = 'Troppo lontano.',
    not_here = 'In questo posto i flash mob non sono permessi.', only_there = 'Qui no. Su questo server i flash mob hanno i loro posti.',
    gone = 'È già finito.', none = 'Non hai nessun flash mob in corso.', cleared = 'Flash mob terminati: %d',
    usage = 'Possibile: /%s %s, stop o volume 40', volume_is = 'Musica dei flash mob: %d %%',
    join = 'Balla con loro', walk_away = 'Cammina per smettere di ballare', other_move = 'Altro passo', end_it = 'Termina',
    help = 'Inizia un flash mob: scegli la musica e la strada balla con te',
    help_word = 'Niente: il menu. Uno stile: parte subito. stop: termina il tuo. volume 40: il tuo volume. Staff: clear li termina tutti', key = 'Flash mob: apri il menu',
    menu_title = 'Flash mob', menu_choose = 'Scegli la musica. La strada balla con te.', menu_volume = 'Volume', menu_off = 'muto',
    menu_start = 'Inizia', menu_close = 'Chiudi', menu_wait = 'Cerco spazio …', menu_failed = 'Non ha funzionato. Riprova.',
    menu_style = 'stile seguente',
}

Texts.nl = {
    no_right = 'Dat mag je niet.', not_now = 'Dat kan nu niet.', failed = 'Dat is niet gelukt. Probeer het nog eens.',
    in_vehicle = 'Stap eerst uit het voertuig.', in_water = 'Niet in het water.', no_room = 'Hier is niet genoeg plek voor zoveel mensen.',
    pause = 'Je hebt er net een gehad. De volgende kan over %d min.', rest = 'Hier is er net een geweest. De volgende kan over %d min.',
    limit = 'Te veel flashmobs tegelijk (hoogstens %d). Wacht tot er een voorbij is.', too_close = 'Een andere flashmob is te dichtbij.', too_far = 'Te ver weg.',
    not_here = 'Op deze plek zijn flashmobs niet toegestaan.', only_there = 'Hier niet. Op deze server hebben flashmobs hun eigen plekken.',
    gone = 'Hij is al voorbij.', none = 'Er is nu geen flashmob van jou bezig.', cleared = 'Beëindigde flashmobs: %d',
    usage = 'Mogelijk: /%s %s, stop of volume 40', volume_is = 'Muziek van de flashmobs: %d %%',
    join = 'Meedansen', walk_away = 'Loop weg om te stoppen met dansen', other_move = 'Andere beweging', end_it = 'Stoppen',
    help = 'Een flashmob starten: kies de muziek en de straat danst mee',
    help_word = 'Zonder woord: het menu. Een stijl: het begint meteen. stop: stopt die van jou. volume 40: hoe hard jij het hoort. Staff: clear stopt ze allemaal', key = 'Flashmob: menu openen',
    menu_title = 'Flashmob', menu_choose = 'Kies de muziek. De straat danst mee.', menu_volume = 'Volume', menu_off = 'uit',
    menu_start = 'Starten', menu_close = 'Sluiten', menu_wait = 'Plek zoeken …', menu_failed = 'Dat is niet gelukt. Probeer het nog eens.',
    menu_style = 'volgende stijl',
}

Texts.pl = {
    no_right = 'Nie masz do tego prawa.', not_now = 'Teraz nie możesz tego zrobić.', failed = 'Nie udało się. Spróbuj jeszcze raz.',
    in_vehicle = 'Najpierw wysiądź z pojazdu.', in_water = 'Nie w wodzie.', no_room = 'Nie ma tu miejsca dla tylu osób.',
    pause = 'Twój flash mob dopiero się skończył. Następny możliwy za %d min.', rest = 'Tu dopiero był flash mob. Następny możliwy za %d min.',
    limit = 'Za dużo flash mobów naraz (limit: %d). Poczekaj, aż któryś się skończy.', too_close = 'Inny flash mob jest za blisko.', too_far = 'Za daleko.',
    not_here = 'W tym miejscu flash moby są niedozwolone.', only_there = 'Nie tutaj. Na tym serwerze flash moby mają swoje miejsca.',
    gone = 'Już się skończył.', none = 'Nie trwa teraz żaden twój flash mob.', cleared = 'Zakończone flash moby: %d',
    usage = 'Możliwe: /%s %s, stop lub volume 40', volume_is = 'Muzyka flash mobów: %d %%',
    join = 'Tańcz z nimi', walk_away = 'Odejdź, aby przestać tańczyć', other_move = 'Inny ruch', end_it = 'Zakończ',
    help = 'Zacznij flash mob: wybierz muzykę, a ulica zatańczy z tobą',
    help_word = 'Bez słowa: menu. Styl: zaczyna się od razu. stop: kończy twój. volume 40: twoja głośność. Administracja: clear kończy wszystkie', key = 'Flash mob: otwórz menu',
    menu_title = 'Flash mob', menu_choose = 'Wybierz muzykę. Ulica zatańczy z tobą.', menu_volume = 'Głośność', menu_off = 'wył.',
    menu_start = 'Zacznij', menu_close = 'Zamknij', menu_wait = 'Szukam miejsca …', menu_failed = 'Nie udało się. Spróbuj jeszcze raz.',
    menu_style = 'następny styl',
}

Texts.tr = {
    no_right = 'Buna yetkiniz yok.', not_now = 'Bu durumda olmaz.', failed = 'Hata oldu. Tekrar deneyin.',
    in_vehicle = 'Önce araçtan inin.', in_water = 'Suda olmaz.', no_room = 'Burada o kadar insan için yer yok.',
    pause = 'Sizinki yeni bitti. Sonraki %d dakika sonra mümkün.', rest = 'Burada yeni bitti. Sonraki %d dakika sonra mümkün.',
    limit = 'Flash mob limiti doldu (%d). Birinin bitmesini bekleyin.', too_close = 'Öteki flash mob ile mesafe az.', too_far = 'Çok uzak.',
    not_here = 'Burada flash mob yasak.', only_there = 'Burada olmaz. Bu sunucuda flash mob için özel yerler var.',
    gone = 'Bu flash mob bitti.', none = 'Devam eden bir flash mobunuz yok.', cleared = 'Biten flash mob: %d',
    usage = 'Seçenekler: /%s %s, stop ya da volume 40', volume_is = 'Flash mob müzik sesi: %%%d',
    join = 'Birlikte dans et', walk_away = 'Bitirmek için yürüyün', other_move = 'Sonraki hareket', end_it = 'Bitir',
    help = 'Flash mob: müzik seçin, sokak sizinle dans etsin',
    help_word = 'Kelime yoksa: menü. Bir stil: müzik hemen gelir. stop: sizinkini bitirir. volume 40: sizin için ses. Yetkililer: clear hepsini bitirir', key = 'Flash mob: menüyü aç',
    menu_title = 'Flash mob', menu_choose = 'Müziği seçin. Sokak sizinle dans etsin.', menu_volume = 'Ses', menu_off = 'kapalı',
    menu_start = 'Başlat', menu_close = 'Kapat', menu_wait = 'Yer aranıyor …', menu_failed = 'Olmadı. Tekrar deneyin.',
    menu_style = 'sonraki stil',
}
