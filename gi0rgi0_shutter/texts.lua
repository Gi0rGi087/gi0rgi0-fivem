-- The words of the hints in the game and of the panel. For another language copy one block, change the two letters to those of txAdmin (Settings,
-- General, Language) and translate it. A language without a block of its own shows English, and so does a line that is missing.
Texts = {}

Texts.en = {
    -- the hints in the game
    down = 'Pull it down', up = 'Push it up', help = 'Staff: put up a roller shutter, or change the one that you stand at',
    -- looking for the place
    next = 'Continue', moves = 'Move', sizes = 'Size', turns = 'Turn', fits = 'Fit to the opening', depth = 'Into the opening', cancel = 'Cancel', size_now = '%.2f m wide, %.2f m high',
    -- the panel
    title = 'Roller shutter', look = 'On the steel', colour = 'Colour', steel = 'Bare steel', picture = 'Picture', none = 'No picture', label = 'Name on it', example = 'YOUR SHOP',
    own = 'Your own pictures: PNG files in the folder "pictures"',
    may = 'Who may use it', all = 'Everybody', jobs = 'Jobs', staff = 'Only staff', job = 'Job or gang', grade = 'from grade', add = 'Add a job', drop = 'Take this job away', exit = 'From inside everybody can push it up',
    here = 'You stand inside. The picture is on the other side.', there = 'You stand outside. The picture is on your side.', round = 'Turn it round',
    times = 'Opening hours', open = 'Opens at', shut = 'Closes at', clock = 'Clock', game = 'Time in the game', real = 'Real time',
    name = 'Name for other scripts', optional = 'not needed',
    put = 'Put it up', save = 'Save', place = 'Another place', remove = 'Take it away', sure = 'Really take it away', close = 'Close',
    hangs = 'It hangs. Step up to it and press E to pull it down.', hangs_eye = 'It hangs. Open the target eye to pull it down.',
    -- what is wrong
    no_right = 'You are not allowed to do that.', not_now = 'You cannot do that now.', too_far = 'Too far away', in_vehicle = 'Get out of the vehicle first', quick = 'One moment, please.',
    full = 'There are already too many shutters on this server.', gone = 'This shutter is gone.', moving = 'It is moving right now.', size = 'This size is not possible.', who = 'Choose at least one job.',
    hours = 'Look at the opening hours: two different times, for example 08:00 and 22:00.', too_long = 'This text is too long.', no_file = 'This picture is not in the folder "pictures".',
    taken = 'Another shutter hangs here already', name_taken = 'Another shutter has this name already.', failed = 'That did not work. Try again.',
    broken = 'The 3D objects are missing. Take the ZIP from the Releases page, not the source code.',
}

Texts.fr = {
    down = 'Baisser le rideau', up = 'Lever le rideau', help = 'Staff : poser un rideau métallique, ou modifier celui devant vous',
    next = 'Continuer', moves = 'Déplacer', sizes = 'Taille', turns = 'Tourner', fits = 'Ajuster à l\'ouverture', depth = 'Dans l\'ouverture', cancel = 'Annuler', size_now = '%.2f m de large, %.2f m de haut',
    title = 'Rideau métallique', look = 'Sur le métal', colour = 'Couleur', steel = 'Métal nu', picture = 'Image', none = 'Aucune image', label = 'Nom dessus', example = 'VOTRE BOUTIQUE',
    own = 'Vos images : des fichiers PNG dans le dossier « pictures »',
    may = 'Qui peut l\'utiliser', all = 'Tout le monde', jobs = 'Métiers', staff = 'Staff seulement', job = 'Métier ou gang', grade = 'dès le grade', add = 'Ajouter un métier', drop = 'Retirer ce métier', exit = 'De l\'intérieur, tout le monde peut le lever',
    here = 'Vous êtes à l\'intérieur. L\'image est de l\'autre côté.', there = 'Vous êtes à l\'extérieur. L\'image est de votre côté.', round = 'Retourner',
    times = 'Horaires d\'ouverture', open = 'Ouvre à', shut = 'Ferme à', clock = 'Horloge', game = 'Heure du jeu', real = 'Heure réelle',
    name = 'Nom pour d\'autres scripts', optional = 'facultatif',
    put = 'Installer', save = 'Enregistrer', place = 'Autre endroit', remove = 'Retirer', sure = 'Vraiment retirer', close = 'Fermer',
    hangs = 'Il est posé. Approchez-vous et appuyez sur E pour le baisser.', hangs_eye = 'Il est posé. Ouvrez l\'œil de ciblage pour le baisser.',
    no_right = 'Vous n\'en avez pas le droit.', not_now = 'Impossible pour le moment.', too_far = 'Trop loin', in_vehicle = 'Descendez d\'abord du véhicule', quick = 'Un instant, s\'il vous plaît.',
    full = 'Il y a déjà trop de rideaux sur ce serveur.', gone = 'Ce rideau n\'est plus là.', moving = 'Il est en train de bouger.', size = 'Cette taille n\'est pas possible.', who = 'Choisissez au moins un métier.',
    hours = 'Vérifiez les horaires : deux heures différentes, par exemple 08:00 et 22:00.', too_long = 'Ce texte est trop long.', no_file = 'Cette image n\'est pas dans le dossier « pictures ».',
    taken = 'Un autre rideau est déjà ici', name_taken = 'Un autre rideau porte déjà ce nom.', failed = 'Cela n\'a pas marché. Réessayez.',
    broken = 'Les objets 3D manquent. Prenez le ZIP de la page Releases, pas le code source.',
}

Texts.de = {
    down = 'Herunterziehen', up = 'Hochschieben', help = 'Team: ein Rolltor anbringen, oder das ändern, vor dem du stehst',
    next = 'Weiter', moves = 'Verschieben', sizes = 'Größe', turns = 'Drehen', fits = 'An die Öffnung anpassen', depth = 'In die Öffnung', cancel = 'Abbrechen', size_now = '%.2f m breit, %.2f m hoch',
    title = 'Rolltor', look = 'Auf dem Stahl', colour = 'Farbe', steel = 'Blanker Stahl', picture = 'Bild', none = 'Kein Bild', label = 'Name darauf', example = 'DEIN LADEN',
    own = 'Eigene Bilder: PNG-Dateien im Ordner „pictures“',
    may = 'Wer es benutzen darf', all = 'Alle', jobs = 'Berufe', staff = 'Nur das Team', job = 'Beruf oder Gang', grade = 'ab Rang', add = 'Beruf hinzufügen', drop = 'Diesen Beruf entfernen', exit = 'Von innen kann es jeder hochschieben',
    here = 'Du stehst innen. Das Bild ist auf der anderen Seite.', there = 'Du stehst außen. Das Bild ist auf deiner Seite.', round = 'Umdrehen',
    times = 'Öffnungszeiten', open = 'Öffnet um', shut = 'Schließt um', clock = 'Uhr', game = 'Zeit im Spiel', real = 'Echte Zeit',
    name = 'Name für andere Scripts', optional = 'nicht nötig',
    put = 'Anbringen', save = 'Speichern', place = 'Anderer Platz', remove = 'Abnehmen', sure = 'Wirklich abnehmen', close = 'Schließen',
    hangs = 'Es hängt. Geh hin und drück E, um es herunterzuziehen.', hangs_eye = 'Es hängt. Öffne das Target-Auge, um es herunterzuziehen.',
    no_right = 'Das darfst du nicht.', not_now = 'Das geht gerade nicht.', too_far = 'Zu weit weg', in_vehicle = 'Steig erst aus dem Fahrzeug aus', quick = 'Einen Moment, bitte.',
    full = 'Auf diesem Server hängen schon zu viele Rolltore.', gone = 'Dieses Rolltor gibt es nicht mehr.', moving = 'Es bewegt sich gerade.', size = 'Diese Größe geht nicht.', who = 'Wähle mindestens einen Beruf.',
    hours = 'Prüf die Öffnungszeiten: zwei verschiedene Uhrzeiten, zum Beispiel 08:00 und 22:00.', too_long = 'Dieser Text ist zu lang.', no_file = 'Dieses Bild liegt nicht im Ordner „pictures“.',
    taken = 'Hier hängt schon ein Rolltor', name_taken = 'Ein anderes Rolltor heißt schon so.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    broken = 'Die 3D-Objekte fehlen. Nimm das ZIP von der Seite Releases, nicht den Quellcode.',
}

Texts.es = {
    down = 'Bajar la persiana', up = 'Subir la persiana', help = 'Staff: colocar una persiana metálica, o cambiar la que tienes delante',
    next = 'Continuar', moves = 'Mover', sizes = 'Tamaño', turns = 'Girar', fits = 'Ajustar al hueco', depth = 'Dentro del hueco', cancel = 'Cancelar', size_now = '%.2f m de ancho, %.2f m de alto',
    title = 'Persiana metálica', look = 'Sobre el metal', colour = 'Color', steel = 'Metal sin pintar', picture = 'Imagen', none = 'Sin imagen', label = 'Nombre encima', example = 'TU TIENDA',
    own = 'Tus imágenes: archivos PNG en la carpeta «pictures»',
    may = 'Quién puede usarla', all = 'Todos', jobs = 'Trabajos', staff = 'Solo el staff', job = 'Trabajo o banda', grade = 'desde el rango', add = 'Añadir un trabajo', drop = 'Quitar este trabajo', exit = 'Desde dentro todos pueden subirla',
    here = 'Estás dentro. La imagen está al otro lado.', there = 'Estás fuera. La imagen está de tu lado.', round = 'Darle la vuelta',
    times = 'Horario', open = 'Abre a las', shut = 'Cierra a las', clock = 'Reloj', game = 'Hora del juego', real = 'Hora real',
    name = 'Nombre para otros scripts', optional = 'opcional',
    put = 'Colocar', save = 'Guardar', place = 'Otro sitio', remove = 'Quitar', sure = 'Quitar de verdad', close = 'Cerrar',
    hangs = 'Ya está colocada. Acércate y pulsa E para bajarla.', hangs_eye = 'Ya está colocada. Abre el ojo de target para bajarla.',
    no_right = 'No tienes permiso.', not_now = 'Ahora no puedes hacerlo.', too_far = 'Demasiado lejos', in_vehicle = 'Baja primero del vehículo', quick = 'Un momento, por favor.',
    full = 'Ya hay demasiadas persianas en este servidor.', gone = 'Esta persiana ya no está.', moving = 'Se está moviendo.', size = 'Este tamaño no es posible.', who = 'Elige al menos un trabajo.',
    hours = 'Revisa el horario: dos horas distintas, por ejemplo 08:00 y 22:00.', too_long = 'Este texto es demasiado largo.', no_file = 'Esta imagen no está en la carpeta «pictures».',
    taken = 'Ya hay otra persiana aquí', name_taken = 'Otra persiana ya tiene este nombre.', failed = 'No ha funcionado. Inténtalo otra vez.',
    broken = 'Faltan los objetos 3D. Usa el ZIP de la página Releases, no el código fuente.',
}

Texts.pt = {
    down = 'Baixar a porta', up = 'Levantar a porta', help = 'Equipe: colocar uma porta de enrolar, ou mudar a que está na sua frente',
    next = 'Continuar', moves = 'Mover', sizes = 'Tamanho', turns = 'Girar', fits = 'Ajustar ao vão', depth = 'Dentro do vão', cancel = 'Cancelar', size_now = '%.2f m de largura, %.2f m de altura',
    title = 'Porta de enrolar', look = 'Sobre o aço', colour = 'Cor', steel = 'Aço sem pintura', picture = 'Imagem', none = 'Sem imagem', label = 'Nome nela', example = 'SUA LOJA',
    own = 'Suas imagens: arquivos PNG na pasta "pictures"',
    may = 'Quem pode usar', all = 'Todos', jobs = 'Empregos', staff = 'Só a equipe', job = 'Emprego ou gangue', grade = 'a partir do cargo', add = 'Adicionar um emprego', drop = 'Tirar este emprego', exit = 'De dentro todos podem levantar',
    here = 'Você está do lado de dentro. A imagem está do outro lado.', there = 'Você está do lado de fora. A imagem está do seu lado.', round = 'Virar',
    times = 'Horário de funcionamento', open = 'Abre às', shut = 'Fecha às', clock = 'Relógio', game = 'Hora do jogo', real = 'Hora real',
    name = 'Nome para outros scripts', optional = 'opcional',
    put = 'Colocar', save = 'Salvar', place = 'Outro lugar', remove = 'Retirar', sure = 'Retirar mesmo', close = 'Fechar',
    hangs = 'Está no lugar. Chegue perto e aperte E para baixar.', hangs_eye = 'Está no lugar. Abra o olho do target para baixar.',
    no_right = 'Você não tem permissão.', not_now = 'Você não pode fazer isso agora.', too_far = 'Longe demais', in_vehicle = 'Saia do veículo primeiro', quick = 'Um momento, por favor.',
    full = 'Já há portas de enrolar demais neste servidor.', gone = 'Esta porta não está mais aqui.', moving = 'Ela está em movimento.', size = 'Este tamanho não é possível.', who = 'Escolha pelo menos um emprego.',
    hours = 'Confira o horário: duas horas diferentes, por exemplo 08:00 e 22:00.', too_long = 'Este texto é longo demais.', no_file = 'Esta imagem não está na pasta "pictures".',
    taken = 'Já existe outra porta aqui', name_taken = 'Outra porta já tem este nome.', failed = 'Não deu certo. Tente de novo.',
    broken = 'Faltam os objetos 3D. Use o ZIP da página Releases, não o código-fonte.',
}

Texts.it = {
    down = 'Abbassa la serranda', up = 'Alza la serranda', help = 'Staff: monta una serranda, o modifica quella davanti a te',
    next = 'Avanti', moves = 'Sposta', sizes = 'Misura', turns = 'Gira', fits = 'Adatta all\'apertura', depth = 'Dentro l\'apertura', cancel = 'Annulla', size_now = 'Larga %.2f m, alta %.2f m',
    title = 'Serranda', look = 'Sul metallo', colour = 'Colore', steel = 'Metallo nudo', picture = 'Immagine', none = 'Nessuna immagine', label = 'Nome sopra', example = 'IL TUO NEGOZIO',
    own = 'Le tue immagini: file PNG nella cartella «pictures»',
    may = 'Chi può usarla', all = 'Tutti', jobs = 'Lavori', staff = 'Solo lo staff', job = 'Lavoro o gang', grade = 'dal grado', add = 'Aggiungi un lavoro', drop = 'Togli questo lavoro', exit = 'Da dentro tutti possono alzarla',
    here = 'Sei all\'interno. L\'immagine è dall\'altra parte.', there = 'Sei all\'esterno. L\'immagine è dalla tua parte.', round = 'Girala',
    times = 'Orario di apertura', open = 'Apre alle', shut = 'Chiude alle', clock = 'Orologio', game = 'Ora del gioco', real = 'Ora reale',
    name = 'Nome per altri script', optional = 'facoltativo',
    put = 'Monta', save = 'Salva', place = 'Altro posto', remove = 'Rimuovi', sure = 'Rimuovi davvero', close = 'Chiudi',
    hangs = 'È montata. Avvicinati e premi E per abbassarla.', hangs_eye = 'È montata. Apri l\'occhio di target per abbassarla.',
    no_right = 'Non hai il permesso.', not_now = 'Adesso non puoi farlo.', too_far = 'Troppo lontano', in_vehicle = 'Prima scendi dal veicolo', quick = 'Un momento, per favore.',
    full = 'Ci sono già troppe serrande su questo server.', gone = 'Questa serranda non c\'è più.', moving = 'Si sta muovendo.', size = 'Questa misura non è possibile.', who = 'Scegli almeno un lavoro.',
    hours = 'Controlla l\'orario: due ore diverse, per esempio 08:00 e 22:00.', too_long = 'Questo testo è troppo lungo.', no_file = 'Questa immagine non è nella cartella «pictures».',
    taken = 'Qui c\'è già un\'altra serranda', name_taken = 'Un\'altra serranda ha già questo nome.', failed = 'Non ha funzionato. Riprova.',
    broken = 'Mancano gli oggetti 3D. Usa lo ZIP della pagina Releases, non il codice sorgente.',
}

Texts.nl = {
    down = 'Omlaag trekken', up = 'Omhoog duwen', help = 'Staff: een rolluik ophangen, of het rolluik aanpassen waar je voor staat',
    next = 'Verder', moves = 'Verplaatsen', sizes = 'Maat', turns = 'Draaien', fits = 'Passend maken', depth = 'In de opening', cancel = 'Annuleren', size_now = '%.2f m breed, %.2f m hoog',
    title = 'Rolluik', look = 'Op het staal', colour = 'Kleur', steel = 'Kaal staal', picture = 'Afbeelding', none = 'Geen afbeelding', label = 'Naam erop', example = 'JOUW WINKEL',
    own = 'Eigen afbeeldingen: PNG-bestanden in de map "pictures"',
    may = 'Wie het mag gebruiken', all = 'Iedereen', jobs = 'Beroepen', staff = 'Alleen staff', job = 'Beroep of gang', grade = 'vanaf rang', add = 'Beroep toevoegen', drop = 'Dit beroep weghalen', exit = 'Van binnen kan iedereen het omhoog duwen',
    here = 'Je staat binnen. De afbeelding zit aan de andere kant.', there = 'Je staat buiten. De afbeelding zit aan jouw kant.', round = 'Omdraaien',
    times = 'Openingstijden', open = 'Open om', shut = 'Dicht om', clock = 'Klok', game = 'Tijd in het spel', real = 'Echte tijd',
    name = 'Naam voor andere scripts', optional = 'niet nodig',
    put = 'Ophangen', save = 'Opslaan', place = 'Andere plek', remove = 'Weghalen', sure = 'Echt weghalen', close = 'Sluiten',
    hangs = 'Het hangt. Ga ervoor staan en druk op E om het omlaag te trekken.', hangs_eye = 'Het hangt. Open het target-oog om het omlaag te trekken.',
    no_right = 'Dat mag je niet.', not_now = 'Dat kan nu niet.', too_far = 'Te ver weg', in_vehicle = 'Stap eerst uit het voertuig', quick = 'Een moment, alsjeblieft.',
    full = 'Er hangen al te veel rolluiken op deze server.', gone = 'Dit rolluik is er niet meer.', moving = 'Het beweegt nu.', size = 'Deze maat kan niet.', who = 'Kies minstens één beroep.',
    hours = 'Kijk naar de openingstijden: twee verschillende tijden, bijvoorbeeld 08:00 en 22:00.', too_long = 'Deze tekst is te lang.', no_file = 'Deze afbeelding staat niet in de map "pictures".',
    taken = 'Hier hangt al een rolluik', name_taken = 'Een ander rolluik heet al zo.', failed = 'Dat is niet gelukt. Probeer het nog eens.',
    broken = 'De 3D-objecten ontbreken. Neem de ZIP van de pagina Releases, niet de broncode.',
}

Texts.pl = {
    down = 'Opuść roletę', up = 'Podnieś roletę', help = 'Administracja: zamontuj roletę albo zmień tę, przy której stoisz',
    next = 'Dalej', moves = 'Przesuń', sizes = 'Rozmiar', turns = 'Obróć', fits = 'Dopasuj do otworu', depth = 'W otworze', cancel = 'Anuluj', size_now = 'Szerokość %.2f m, wysokość %.2f m',
    title = 'Roleta', look = 'Na stali', colour = 'Kolor', steel = 'Goła stal', picture = 'Obraz', none = 'Bez obrazu', label = 'Nazwa na rolecie', example = 'TWÓJ SKLEP',
    own = 'Własne obrazy: pliki PNG w folderze „pictures”',
    may = 'Kto może jej używać', all = 'Wszyscy', jobs = 'Prace', staff = 'Tylko administracja', job = 'Praca lub gang', grade = 'od stopnia', add = 'Dodaj pracę', drop = 'Usuń tę pracę', exit = 'Od środka każdy może ją podnieść',
    here = 'Stoisz w środku. Obraz jest po drugiej stronie.', there = 'Stoisz na zewnątrz. Obraz jest po twojej stronie.', round = 'Odwróć',
    times = 'Godziny otwarcia', open = 'Otwarcie', shut = 'Zamknięcie', clock = 'Zegar', game = 'Czas w grze', real = 'Czas rzeczywisty',
    name = 'Nazwa dla innych skryptów', optional = 'niewymagane',
    put = 'Zamontuj', save = 'Zapisz', place = 'Inne miejsce', remove = 'Usuń', sure = 'Na pewno usuń', close = 'Zamknij',
    hangs = 'Roleta wisi. Podejdź i naciśnij E, aby ją opuścić.', hangs_eye = 'Roleta wisi. Otwórz oko target, aby ją opuścić.',
    no_right = 'Nie masz do tego uprawnień.', not_now = 'Teraz nie możesz tego zrobić.', too_far = 'Za daleko', in_vehicle = 'Najpierw wysiądź z pojazdu', quick = 'Chwileczkę.',
    full = 'Na tym serwerze jest już za dużo rolet.', gone = 'Tej rolety już nie ma.', moving = 'Właśnie się porusza.', size = 'Taki rozmiar jest niemożliwy.', who = 'Wybierz co najmniej jedną pracę.',
    hours = 'Sprawdź godziny otwarcia: dwie różne godziny, na przykład 08:00 i 22:00.', too_long = 'Ten tekst jest za długi.', no_file = 'Tego obrazu nie ma w folderze „pictures”.',
    taken = 'Tu wisi już inna roleta', name_taken = 'Inna roleta ma już taką nazwę.', failed = 'Nie udało się. Spróbuj jeszcze raz.',
    broken = 'Brakuje obiektów 3D. Weź ZIP ze strony Releases, a nie kod źródłowy.',
}

Texts.tr = {
    down = 'Kepengi indir', up = 'Kepengi it', help = 'Yetkililer: kepenk takar ya da önünde durduğunuz kepengi değiştirir',
    next = 'Devam', moves = 'Konum', sizes = 'Boyut', turns = 'Döndür', fits = 'Otomatik ölçü', depth = 'Duvar içi', cancel = 'Vazgeç', size_now = 'En %.2f m, boy %.2f m',
    title = 'Kepenk', look = 'Çeliğin üzerinde', colour = 'Renk', steel = 'Boyasız çelik', picture = 'Resim', none = 'Resim yok', label = 'Üzerindeki ad', example = 'DÜKKANINIZ',
    own = 'Kendi resimleriniz: "pictures" klasöründeki PNG dosyaları',
    may = 'Kimler kullanabilir', all = 'Herkes', jobs = 'Meslekler', staff = 'Sadece yetkililer', job = 'Meslek ya da çete', grade = 'en az rütbe', add = 'Meslek ekle', drop = 'Bu mesleği çıkar', exit = 'İçeriden herkes kaldırabilir',
    here = 'İçeride duruyorsunuz. Resim diğer tarafta.', there = 'Dışarıda duruyorsunuz. Resim sizin tarafınızda.', round = 'Ters çevir',
    times = 'Çalışma saatleri', open = 'Açılış', shut = 'Kapanış', clock = 'Saat', game = 'Oyun saati', real = 'Gerçek saat',
    name = 'Diğer scriptler için ad', optional = 'gerekli değil',
    put = 'Tak', save = 'Kaydet', place = 'Başka yer', remove = 'Sök', sure = 'Gerçekten sök', close = 'Kapat',
    hangs = 'Kepenk yerinde. Önüne gelip E ile indirin.', hangs_eye = 'Kepenk yerinde. Hedef gözü ile indirin.',
    no_right = 'Buna yetkiniz yok.', not_now = 'Bu durumda olmaz.', too_far = 'Çok uzak', in_vehicle = 'Önce araçtan inin', quick = 'Bir saniye.',
    full = 'Bu sunucuda çok fazla kepenk var.', gone = 'Bu kepenk yok oldu.', moving = 'Hareket ediyor.', size = 'Bu boyut mümkün değil.', who = 'En az bir meslek seçin.',
    hours = 'Çalışma saatlerine bakın: iki farklı saat, örneğin 08:00 ve 22:00.', too_long = 'Bu metin çok uzun.', no_file = 'Bu resim "pictures" klasöründe yok.',
    taken = 'Burada zaten bir kepenk var', name_taken = 'Başka bir kepengin adı zaten bu.', failed = 'Hata oldu. Tekrar deneyin.',
    broken = '3D nesneler yok. Kaynak kodu yerine Releases içindeki ZIP gerekli.',
}
