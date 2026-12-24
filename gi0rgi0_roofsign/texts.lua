-- The words of the panel, the notices in the game and the ready signs. For another language copy one block, change the two letters to those of
-- txAdmin (Settings, General, Language) and translate it. A language without a block of its own shows English, and so does a line that is missing.
-- %s and %d stand where a command or a number comes. The names of the ready signs (taxi, pizza ...) stay, they belong to the command.
Texts = {}

Texts.en = {
    -- the panel
    title = 'Roof sign', shape = 'Shape', classic = 'Classic', wedge = 'Wedge', wide = 'Light box',
    line = 'Line %d', colour = 'Sign', letters = 'Letters', signs = 'Ready signs', light = 'Light on',
    white = 'White', yellow = 'Yellow', orange = 'Orange', red = 'Red', pink = 'Pink', green = 'Green', blue = 'Blue', black = 'Black',
    put = 'Put it on the roof', change = 'Change the sign', off = 'Take it off',
    enter = 'Enter', next_line = 'Next line', esc = 'Esc', close = 'Close', not_there = 'The sign does not have this letter',
    -- what is wrong
    too_long = 'Too long for this sign', empty = 'Write something first', bad_word = 'This word is not allowed on a sign', only_job = 'This word is only for some jobs.',
    no_right = 'You may not put up roof signs.', no_seat = 'Only at the wheel of a car.', no_roof = 'There is no roof to put it on.', moving = 'Stop the car first.',
    none = 'There is no sign on your roof.', not_now = 'You cannot do that now.', quick = 'One moment, please.', failed = 'That did not work. Try again.',
    broken = 'The roof signs are not installed completely. Please tell the staff.',
    -- the notices in the game. %s is the command
    tip = 'Light on and off: /%s light', tip_off = 'Take it off: /%s off', twice = 'This sign was on your roof already. Now it is off.', cleared = 'Signs taken away: %d',
    key = 'Roof sign: open the panel', key_light = 'Roof sign: light on and off', help = 'Put a lit sign on the roof of your car',
    help_words = 'A ready sign (taxi, pizza ...), your own words, light or off. Leave it empty to open the panel', help_staff = 'Staff: clear takes all signs away, clear 50 those within 50 metres',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'DRIVING SCHOOL' }, delivery = { 'DELIVERY' }, security = { 'SECURITY' }, married = { 'JUST ♥', 'MARRIED' } },
}

Texts.fr = {
    title = 'Enseigne de toit', shape = 'Forme', classic = 'Classique', wedge = 'Chevalet', wide = 'Caisson lumineux',
    line = 'Ligne %d', colour = 'Enseigne', letters = 'Lettres', signs = 'Enseignes toutes prêtes', light = 'Lumière allumée',
    white = 'Blanc', yellow = 'Jaune', orange = 'Orange', red = 'Rouge', pink = 'Rose', green = 'Vert', blue = 'Bleu', black = 'Noir',
    put = 'Poser sur le toit', change = 'Changer l\'enseigne', off = 'Enlever',
    enter = 'Entrée', next_line = 'Ligne suivante', esc = 'Échap', close = 'Fermer', not_there = 'L\'enseigne n\'a pas cette lettre',
    too_long = 'Trop long pour cette enseigne', empty = 'Écrivez d\'abord un texte', bad_word = 'Ce mot est interdit sur une enseigne', only_job = 'Ce mot est réservé à certains métiers.',
    no_right = 'Vous ne pouvez pas poser d\'enseigne.', no_seat = 'Seulement au volant d\'une voiture.', no_roof = 'Il n\'y a pas de toit où la poser.', moving = 'Arrêtez d\'abord la voiture.',
    none = 'Il n\'y a pas d\'enseigne sur votre toit.', not_now = 'Impossible pour le moment.', quick = 'Un instant, s\'il vous plaît.', failed = 'Cela n\'a pas marché. Réessayez.',
    broken = 'Les enseignes ne sont pas installées complètement. Prévenez le staff.',
    tip = 'Allumer ou éteindre : /%s light', tip_off = 'Enlever : /%s off', twice = 'Cette enseigne était déjà sur votre toit. Elle est enlevée.', cleared = 'Enseignes retirées : %d',
    key = 'Enseigne de toit : ouvrir le menu', key_light = 'Enseigne de toit : allumer ou éteindre', help = 'Poser une enseigne lumineuse sur le toit de votre voiture',
    help_words = 'Une enseigne prête (taxi, pizza ...), votre texte, light ou off. Laissez vide pour ouvrir le menu', help_staff = 'Staff : clear retire toutes les enseignes, clear 50 celles à moins de 50 mètres',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'AUTO-ÉCOLE' }, delivery = { 'LIVRAISON' }, security = { 'SÉCURITÉ' }, married = { 'JEUNES', 'MARIÉS ♥' } },
}

Texts.de = {
    title = 'Dachschild', shape = 'Form', classic = 'Klassisch', wedge = 'Dreieck', wide = 'Leuchtkasten',
    line = 'Zeile %d', colour = 'Schild', letters = 'Schrift', signs = 'Fertige Schilder', light = 'Licht an',
    white = 'Weiß', yellow = 'Gelb', orange = 'Orange', red = 'Rot', pink = 'Rosa', green = 'Grün', blue = 'Blau', black = 'Schwarz',
    put = 'Aufs Dach setzen', change = 'Schild ändern', off = 'Abnehmen',
    enter = 'Enter', next_line = 'Nächste Zeile', esc = 'Esc', close = 'Schließen', not_there = 'Dieses Zeichen hat das Schild nicht',
    too_long = 'Zu lang für dieses Schild', empty = 'Schreib erst etwas', bad_word = 'Dieses Wort ist auf Schildern nicht erlaubt', only_job = 'Dieses Wort ist nur für bestimmte Berufe.',
    no_right = 'Du darfst keine Dachschilder benutzen.', no_seat = 'Nur am Steuer eines Autos.', no_roof = 'Hier ist kein Dach, auf das es passt.', moving = 'Halt zuerst an.',
    none = 'Auf deinem Dach ist kein Schild.', not_now = 'Das geht gerade nicht.', quick = 'Einen Moment, bitte.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    broken = 'Die Dachschilder sind nicht vollständig installiert. Sag bitte dem Team Bescheid.',
    tip = 'Licht an und aus: /%s light', tip_off = 'Abnehmen: /%s off', twice = 'Dieses Schild war schon auf deinem Dach. Jetzt ist es ab.', cleared = 'Schilder entfernt: %d',
    key = 'Dachschild: Menü öffnen', key_light = 'Dachschild: Licht an und aus', help = 'Setzt ein leuchtendes Schild auf das Dach deines Autos',
    help_words = 'Ein fertiges Schild (taxi, pizza ...), dein eigener Text, light oder off. Lass es leer, um das Menü zu öffnen', help_staff = 'Team: clear entfernt alle Schilder, clear 50 die im Umkreis von 50 Metern',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'FAHRSCHULE' }, delivery = { 'LIEFERDIENST' }, security = { 'SICHERHEIT' }, married = { 'FRISCH', 'VERHEIRATET ♥' } },
}

Texts.es = {
    title = 'Letrero de techo', shape = 'Forma', classic = 'Clásico', wedge = 'Triangular', wide = 'Caja de luz',
    line = 'Línea %d', colour = 'Letrero', letters = 'Letras', signs = 'Letreros preparados', light = 'Luz encendida',
    white = 'Blanco', yellow = 'Amarillo', orange = 'Naranja', red = 'Rojo', pink = 'Rosa', green = 'Verde', blue = 'Azul', black = 'Negro',
    put = 'Ponerlo en el techo', change = 'Cambiar el letrero', off = 'Quitarlo',
    enter = 'Intro', next_line = 'Línea siguiente', esc = 'Esc', close = 'Cerrar', not_there = 'El letrero no tiene esta letra',
    too_long = 'Demasiado largo para este letrero', empty = 'Escribe algo primero', bad_word = 'Esta palabra no está permitida en un letrero', only_job = 'Esta palabra es solo para algunos trabajos.',
    no_right = 'No puedes poner letreros de techo.', no_seat = 'Solo al volante de un coche.', no_roof = 'No hay techo donde ponerlo.', moving = 'Primero para el coche.',
    none = 'No hay ningún letrero en tu techo.', not_now = 'Ahora no puedes hacerlo.', quick = 'Un momento, por favor.', failed = 'No ha funcionado. Inténtalo otra vez.',
    broken = 'Los letreros no están instalados del todo. Avisa al staff.',
    tip = 'Encender o apagar: /%s light', tip_off = 'Quitarlo: /%s off', twice = 'Este letrero ya estaba en tu techo. Ahora está quitado.', cleared = 'Letreros retirados: %d',
    key = 'Letrero de techo: abrir el menú', key_light = 'Letrero de techo: encender o apagar', help = 'Pone un letrero luminoso en el techo de tu coche',
    help_words = 'Un letrero preparado (taxi, pizza ...), tu texto, light u off. Déjalo vacío para abrir el menú', help_staff = 'Staff: clear retira todos los letreros, clear 50 los que están a menos de 50 metros',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'AUTOESCUELA' }, delivery = { 'REPARTO' }, security = { 'SEGURIDAD' }, married = { 'RECIÉN', 'CASADOS ♥' } },
}

Texts.pt = {
    title = 'Letreiro de teto', shape = 'Formato', classic = 'Clássico', wedge = 'Triangular', wide = 'Caixa de luz',
    line = 'Linha %d', colour = 'Letreiro', letters = 'Letras', signs = 'Letreiros prontos', light = 'Luz acesa',
    white = 'Branco', yellow = 'Amarelo', orange = 'Laranja', red = 'Vermelho', pink = 'Rosa', green = 'Verde', blue = 'Azul', black = 'Preto',
    put = 'Colocar no teto', change = 'Mudar o letreiro', off = 'Tirar',
    enter = 'Enter', next_line = 'Próxima linha', esc = 'Esc', close = 'Fechar', not_there = 'O letreiro não tem esta letra',
    too_long = 'Longo demais para este letreiro', empty = 'Escreva algo primeiro', bad_word = 'Esta palavra não é permitida em um letreiro', only_job = 'Esta palavra é só para alguns empregos.',
    no_right = 'Você não pode colocar letreiros de teto.', no_seat = 'Só ao volante de um carro.', no_roof = 'Não há teto onde colocar.', moving = 'Pare o carro primeiro.',
    none = 'Não há letreiro no seu teto.', not_now = 'Você não pode fazer isso agora.', quick = 'Um momento, por favor.', failed = 'Não deu certo. Tente de novo.',
    broken = 'Os letreiros não estão instalados por completo. Avise a equipe.',
    tip = 'Acender ou apagar: /%s light', tip_off = 'Tirar: /%s off', twice = 'Este letreiro já estava no seu teto. Agora foi retirado.', cleared = 'Letreiros retirados: %d',
    key = 'Letreiro de teto: abrir o menu', key_light = 'Letreiro de teto: acender ou apagar', help = 'Coloca um letreiro luminoso no teto do seu carro',
    help_words = 'Um letreiro pronto (taxi, pizza ...), seu texto, light ou off. Deixe vazio para abrir o menu', help_staff = 'Equipe: clear retira todos os letreiros, clear 50 os que estão a menos de 50 metros',

    ready = { taxi = { 'TÁXI' }, pizza = { 'PIZZA' }, school = { 'AUTOESCOLA' }, delivery = { 'ENTREGA' }, security = { 'SEGURANÇA' }, married = { 'RECÉM', 'CASADOS ♥' } },
}

Texts.it = {
    title = 'Insegna da tetto', shape = 'Forma', classic = 'Classica', wedge = 'A cuneo', wide = 'Cassonetto luminoso',
    line = 'Riga %d', colour = 'Insegna', letters = 'Lettere', signs = 'Insegne pronte', light = 'Luce accesa',
    white = 'Bianco', yellow = 'Giallo', orange = 'Arancione', red = 'Rosso', pink = 'Rosa', green = 'Verde', blue = 'Blu', black = 'Nero',
    put = 'Metti sul tetto', change = 'Cambia l\'insegna', off = 'Togli',
    enter = 'Invio', next_line = 'Riga successiva', esc = 'Esc', close = 'Chiudi', not_there = 'L\'insegna non ha questa lettera',
    too_long = 'Troppo lungo per questa insegna', empty = 'Prima scrivi qualcosa', bad_word = 'Questa parola non è ammessa su un\'insegna', only_job = 'Questa parola è solo per alcuni lavori.',
    no_right = 'Non puoi mettere insegne sul tetto.', no_seat = 'Solo al volante di un\'auto.', no_roof = 'Non c\'è un tetto su cui metterla.', moving = 'Prima ferma l\'auto.',
    none = 'Non c\'è nessuna insegna sul tuo tetto.', not_now = 'Adesso non puoi farlo.', quick = 'Un momento, per favore.', failed = 'Non ha funzionato. Riprova.',
    broken = 'Le insegne non sono installate del tutto. Avvisa lo staff.',
    tip = 'Accendi o spegni: /%s light', tip_off = 'Togli: /%s off', twice = 'Questa insegna era già sul tuo tetto. Ora è stata tolta.', cleared = 'Insegne rimosse: %d',
    key = 'Insegna da tetto: apri il menu', key_light = 'Insegna da tetto: accendi o spegni', help = 'Mette un\'insegna luminosa sul tetto della tua auto',
    help_words = 'Un\'insegna pronta (taxi, pizza ...), il tuo testo, light o off. Lascia vuoto per aprire il menu', help_staff = 'Staff: clear rimuove tutte le insegne, clear 50 quelle entro 50 metri',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'SCUOLA GUIDA' }, delivery = { 'CONSEGNE' }, security = { 'SICUREZZA' }, married = { 'OGGI', 'SPOSI ♥' } },
}

Texts.nl = {
    title = 'Dakbord', shape = 'Vorm', classic = 'Klassiek', wedge = 'Driehoek', wide = 'Lichtbak',
    line = 'Regel %d', colour = 'Bord', letters = 'Letters', signs = 'Kant-en-klare borden', light = 'Licht aan',
    white = 'Wit', yellow = 'Geel', orange = 'Oranje', red = 'Rood', pink = 'Roze', green = 'Groen', blue = 'Blauw', black = 'Zwart',
    put = 'Op het dak zetten', change = 'Bord wijzigen', off = 'Eraf halen',
    enter = 'Enter', next_line = 'Volgende regel', esc = 'Esc', close = 'Sluiten', not_there = 'Het bord heeft deze letter niet',
    too_long = 'Te lang voor dit bord', empty = 'Typ eerst iets', bad_word = 'Dit woord mag niet op een bord', only_job = 'Dit woord is alleen voor bepaalde banen.',
    no_right = 'Je mag geen dakborden gebruiken.', no_seat = 'Alleen achter het stuur van een auto.', no_roof = 'Er is geen dak om het op te zetten.', moving = 'Stop eerst de auto.',
    none = 'Er staat geen bord op je dak.', not_now = 'Dat kan nu niet.', quick = 'Een moment, alsjeblieft.', failed = 'Dat is niet gelukt. Probeer het nog eens.',
    broken = 'De dakborden zijn niet volledig geïnstalleerd. Meld het aan de staff.',
    tip = 'Licht aan en uit: /%s light', tip_off = 'Eraf halen: /%s off', twice = 'Dit bord stond al op je dak. Nu is het eraf.', cleared = 'Borden weggehaald: %d',
    key = 'Dakbord: menu openen', key_light = 'Dakbord: licht aan en uit', help = 'Zet een verlicht bord op het dak van je auto',
    help_words = 'Een kant-en-klaar bord (taxi, pizza ...), je eigen tekst, light of off. Laat het leeg om het menu te openen', help_staff = 'Staff: clear haalt alle borden weg, clear 50 die binnen 50 meter',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'RIJSCHOOL' }, delivery = { 'BEZORGING' }, security = { 'BEVEILIGING' }, married = { 'NET ♥', 'GETROUWD' } },
}

Texts.pl = {
    title = 'Kogut na dach', shape = 'Kształt', classic = 'Klasyczny', wedge = 'Trójkątny', wide = 'Kaseton',
    line = 'Wiersz %d', colour = 'Kogut', letters = 'Litery', signs = 'Gotowe koguty', light = 'Światło włączone',
    white = 'Biały', yellow = 'Żółty', orange = 'Pomarańczowy', red = 'Czerwony', pink = 'Różowy', green = 'Zielony', blue = 'Niebieski', black = 'Czarny',
    put = 'Postaw na dachu', change = 'Zmień kogut', off = 'Zdejmij',
    enter = 'Enter', next_line = 'Następny wiersz', esc = 'Esc', close = 'Zamknij', not_there = 'Kogut nie ma tego znaku',
    too_long = 'Za długie na ten kogut', empty = 'Najpierw coś wpisz', bad_word = 'To słowo jest niedozwolone na kogucie', only_job = 'To słowo jest tylko dla niektórych zawodów.',
    no_right = 'Nie możesz używać kogutów.', no_seat = 'Tylko za kierownicą auta.', no_roof = 'Nie ma dachu, na którym można go postawić.', moving = 'Najpierw zatrzymaj auto.',
    none = 'Na twoim dachu nie ma koguta.', not_now = 'Teraz nie możesz tego zrobić.', quick = 'Chwileczkę.', failed = 'Nie udało się. Spróbuj jeszcze raz.',
    broken = 'Koguty nie są w pełni zainstalowane. Powiadom administrację.',
    tip = 'Włącz lub wyłącz światło: /%s light', tip_off = 'Zdejmij: /%s off', twice = 'Ten kogut już był na dachu. Teraz jest zdjęty.', cleared = 'Usunięte koguty: %d',
    key = 'Kogut na dach: otwórz menu', key_light = 'Kogut na dach: światło', help = 'Stawia podświetlany kogut na dachu twojego auta',
    help_words = 'Gotowy kogut (taxi, pizza ...), własny tekst, light albo off. Zostaw puste, aby otworzyć menu', help_staff = 'Administracja: clear usuwa wszystkie koguty, clear 50 te w promieniu 50 metrów',

    ready = { taxi = { 'TAXI' }, pizza = { 'PIZZA' }, school = { 'NAUKA JAZDY' }, delivery = { 'DOSTAWA' }, security = { 'OCHRONA' }, married = { 'MŁODA', 'PARA ♥' } },
}

-- The game itself has no dotless i, no s with a tail and no g with a hook: the notices do without them. The panel has all letters.
Texts.tr = {
    title = 'Tavan tabelası', shape = 'Şekil', classic = 'Klasik', wedge = 'Üçgen', wide = 'Işıklı kutu',
    line = '%d. satır', colour = 'Tabela', letters = 'Harfler', signs = 'Hazır tabelalar', light = 'Işık açık',
    white = 'Beyaz', yellow = 'Sarı', orange = 'Turuncu', red = 'Kırmızı', pink = 'Pembe', green = 'Yeşil', blue = 'Mavi', black = 'Siyah',
    put = 'Tavana koy', change = 'Tabelayı değiştir', off = 'Çıkar',
    enter = 'Enter', next_line = 'Sonraki satır', esc = 'Esc', close = 'Kapat', not_there = 'Bu harf tabelada yok',
    too_long = 'Bu tabela için çok uzun', empty = 'Önce bir metin gerekli', bad_word = 'Bu kelime tabelada yasak', only_job = 'Bu kelime yalnizca belirli meslekler için.',
    no_right = 'Tavan tabelasi kullanamazsiniz.', no_seat = 'Yalnizca bir arabanin direksiyonunda.', no_roof = 'Tabela koyacak bir tavan yok.', moving = 'Önce arabayi durdurun.',
    none = 'Tavaninizda tabela yok.', not_now = 'Bu durumda olmaz.', quick = 'Bir saniye.', failed = 'Hata oldu. Tekrar deneyin.',
    broken = 'Tabelalar eksik kurulu. Lütfen yetkililere bildirin.',
    tip = 'Lambayi aç ya da kapat: /%s light', tip_off = 'Tabelayi çikar: /%s off', twice = 'Bu tabela zaten takiliydi. Çikarildi.', cleared = 'Toplanan tabela: %d',
    key = 'Tavan tabelasi: menüyü aç', key_light = 'Tavan tabelasi: lamba', help = 'Arabanin tavanina parlayan bir tabela koyar',
    help_words = 'Hazir tabela (taxi, pizza ...), kendi metniniz, light ya da off. Menüyü açmak için bos birakin', help_staff = 'Yetkililer: clear tüm tabelalari kaldirir, clear 50 ise 50 metre içindekileri',

    ready = { taxi = { 'TAKSİ' }, pizza = { 'PİZZA' }, school = { 'SÜRÜCÜ KURSU' }, delivery = { 'PAKET SERVİS' }, security = { 'GÜVENLİK' }, married = { 'YENİ', 'EVLİ ♥' } },
}
