-- The words in the game. For another language copy one block, change the two letters to those of txAdmin (Settings, General, Language) and translate it.
-- A language without a block of its own shows English, and so does a line that is missing.
Texts = {}

Texts.en = {
    -- the driver
    trapped = 'You are trapped.', call = 'Call for help', free = 'Hold: free yourself', free_in = 'Free yourself in %d s',
    -- whoever helps
    window = 'Break the window', windscreen = 'Break the windscreen', door = 'Bend the door open', frame = 'Bend the window frame open', hit = 'When the ring closes', pull = 'Hold: pull the driver out', let_go = 'Let go',
    -- why not
    no_right = 'You are not allowed to do that.', no_item = 'You need this: %s', not_now = 'You cannot do that now.', busy = 'Somebody else is at it.', too_far = 'Too far away',
    lost = 'You missed too many rings. Begin again.',
    -- the command
    help = 'Staff: trap somebody in the car (me, a player number), let everybody out (off), or try it alone (test)',
    usage = '/%s me, /%s 12, /%s off, /%s test', done = 'Trapped.', let_out = 'Everybody is out.', none = 'Nobody is trapped.', no_player = 'There is no such player.',
    no_driver = 'This player does not sit at the wheel of a car.', already = 'Is trapped already.', test = 'The driver ahead is trapped. Go and help.', no_room = 'There is no room for a car ahead.',
    no_car = 'Your server removes cars that a player\'s game makes. Sit in a car of your own and type /%s me.',
    broken = 'The hammer is missing. Take the ZIP from the Releases page, not the source code.',
}

Texts.fr = {
    trapped = 'Vous êtes coincé.', call = 'Appeler à l\'aide', free = 'Maintenir : se dégager', free_in = 'Se dégager dans %d s',
    window = 'Briser la vitre', windscreen = 'Briser le pare-brise', door = 'Forcer la portière', frame = 'Forcer le cadre du pare-brise', hit = 'Quand l\'anneau se ferme', pull = 'Maintenir : sortir le conducteur', let_go = 'Lâcher',
    no_right = 'Vous n\'en avez pas le droit.', no_item = 'Il vous faut : %s', not_now = 'Impossible pour le moment.', busy = 'Quelqu\'un s\'en occupe déjà.', too_far = 'Trop loin',
    lost = 'Trop d\'anneaux manqués. Recommencez.',
    help = 'Staff : coincer quelqu\'un dans sa voiture (me, un numéro de joueur), libérer tout le monde (off), ou essayer seul (test)',
    usage = '/%s me, /%s 12, /%s off ou /%s test', done = 'Coincé.', let_out = 'Tout le monde est libre.', none = 'Personne n\'est coincé.', no_player = 'Ce joueur n\'existe pas.',
    no_driver = 'Ce joueur n\'est pas au volant d\'une voiture.', already = 'Déjà coincé.', test = 'Le conducteur devant vous est coincé. Allez l\'aider.', no_room = 'Pas de place pour une voiture devant vous.',
    no_car = 'Votre serveur supprime les voitures créées par le jeu d\'un joueur. Montez dans une voiture et tapez /%s me.',
    broken = 'Le marteau manque. Prenez le ZIP de la page Releases, pas le code source.',
}

Texts.de = {
    trapped = 'Du bist eingeklemmt.', call = 'Um Hilfe rufen', free = 'Halten: dich selbst befreien', free_in = 'Dich selbst befreien in %d s',
    window = 'Fenster einschlagen', windscreen = 'Windschutzscheibe einschlagen', door = 'Tür aufbiegen', frame = 'Fensterrahmen aufbiegen', hit = 'Wenn sich der Ring schließt', pull = 'Halten: Fahrer herausziehen', let_go = 'Loslassen',
    no_right = 'Das darfst du nicht.', no_item = 'Das brauchst du dafür: %s', not_now = 'Das geht gerade nicht.', busy = 'Jemand anderes ist schon dabei.', too_far = 'Zu weit weg',
    lost = 'Zu viele Ringe verpasst. Fang noch einmal an.',
    help = 'Team: jemanden im Auto einklemmen (me, eine Spielernummer), alle befreien (off) oder allein ausprobieren (test)',
    usage = '/%s me, /%s 12, /%s off oder /%s test', done = 'Eingeklemmt.', let_out = 'Alle sind befreit.', none = 'Niemand ist eingeklemmt.', no_player = 'Diesen Spieler gibt es nicht.',
    no_driver = 'Dieser Spieler sitzt nicht am Steuer eines Autos.', already = 'Ist schon eingeklemmt.', test = 'Der Fahrer vor dir ist eingeklemmt. Geh hin und hilf.', no_room = 'Vor dir ist kein Platz für ein Auto.',
    no_car = 'Dein Server entfernt Autos, die das Spiel eines Spielers erzeugt. Setz dich in ein Auto und tippe /%s me.',
    broken = 'Der Hammer fehlt. Nimm das ZIP von der Releases-Seite, nicht den Quellcode.',
}

Texts.es = {
    trapped = 'Estás atrapado.', call = 'Pedir ayuda', free = 'Mantén: liberarte', free_in = 'Liberarte en %d s',
    window = 'Romper la ventanilla', windscreen = 'Romper el parabrisas', door = 'Forzar la puerta', frame = 'Forzar el marco del parabrisas', hit = 'Cuando se cierre el anillo', pull = 'Mantén: sacar al conductor', let_go = 'Soltar',
    no_right = 'No tienes permiso para eso.', no_item = 'Necesitas esto: %s', not_now = 'Ahora no puedes hacer eso.', busy = 'Ya hay otra persona en ello.', too_far = 'Demasiado lejos',
    lost = 'Has fallado demasiados anillos. Empieza de nuevo.',
    help = 'Staff: atrapar a alguien en su coche (me, un número de jugador), liberar a todos (off) o probarlo a solas (test)',
    usage = '/%s me, /%s 12, /%s off o /%s test', done = 'Atrapado.', let_out = 'Todos están libres.', none = 'Nadie está atrapado.', no_player = 'Ese jugador no existe.',
    no_driver = 'Ese jugador no está al volante de un coche.', already = 'Ya está atrapado.', test = 'El conductor de delante está atrapado. Ve a ayudar.', no_room = 'No hay sitio para un coche delante de ti.',
    no_car = 'Tu servidor elimina los coches que crea el juego de un jugador. Sube a un coche y escribe /%s me.',
    broken = 'Falta el martillo. Usa el ZIP de la página Releases, no el código fuente.',
}

Texts.pt = {
    trapped = 'Você está preso.', call = 'Pedir ajuda', free = 'Segure: soltar-se', free_in = 'Soltar-se em %d s',
    window = 'Quebrar o vidro', windscreen = 'Quebrar o para-brisa', door = 'Forçar a porta', frame = 'Forçar a moldura do para-brisa', hit = 'Quando o anel fechar', pull = 'Segure: tirar o motorista', let_go = 'Soltar',
    no_right = 'Você não tem permissão para isso.', no_item = 'Você precisa disto: %s', not_now = 'Você não pode fazer isso agora.', busy = 'Outra pessoa já está fazendo isso.', too_far = 'Longe demais',
    lost = 'Você perdeu anéis demais. Comece de novo.',
    help = 'Staff: prender alguém no carro (me, um número de jogador), soltar todos (off) ou testar sozinho (test)',
    usage = '/%s me, /%s 12, /%s off ou /%s test', done = 'Preso.', let_out = 'Todos estão livres.', none = 'Ninguém está preso.', no_player = 'Esse jogador não existe.',
    no_driver = 'Esse jogador não está ao volante de um carro.', already = 'Já está preso.', test = 'O motorista à sua frente está preso. Vá ajudar.', no_room = 'Não há espaço para um carro à sua frente.',
    no_car = 'Seu servidor remove carros criados pelo jogo de um jogador. Entre em um carro e digite /%s me.',
    broken = 'Falta o martelo. Use o ZIP da página Releases, não o código-fonte.',
}

Texts.it = {
    trapped = 'Sei intrappolato.', call = 'Chiedi aiuto', free = 'Tieni premuto: liberati', free_in = 'Ti liberi tra %d s',
    window = 'Rompi il finestrino', windscreen = 'Rompi il parabrezza', door = 'Forza la portiera', frame = 'Forza il telaio del parabrezza', hit = 'Quando si chiude l\'anello', pull = 'Tieni premuto: tira fuori il conducente', let_go = 'Lascia',
    no_right = 'Non hai il permesso.', no_item = 'Ti serve questo: %s', not_now = 'Ora non puoi farlo.', busy = 'Se ne sta già occupando qualcun altro.', too_far = 'Troppo lontano',
    lost = 'Hai mancato troppi anelli. Ricomincia.',
    help = 'Staff: intrappola qualcuno in auto (me, un numero di giocatore), libera tutti (off) o prova da solo (test)',
    usage = '/%s me, /%s 12, /%s off o /%s test', done = 'Intrappolato.', let_out = 'Sono tutti liberi.', none = 'Nessuno è intrappolato.', no_player = 'Questo giocatore non esiste.',
    no_driver = 'Questo giocatore non è al volante di un\'auto.', already = 'È già intrappolato.', test = 'Il conducente davanti a te è intrappolato. Vai ad aiutarlo.', no_room = 'Davanti a te non c\'è posto per un\'auto.',
    no_car = 'Il tuo server elimina le auto create dal gioco di un giocatore. Sali su un\'auto e scrivi /%s me.',
    broken = 'Manca il martelletto. Usa lo ZIP della pagina Releases, non il codice sorgente.',
}

Texts.nl = {
    trapped = 'Je zit vast.', call = 'Om hulp roepen', free = 'Vasthouden: jezelf bevrijden', free_in = 'Jezelf bevrijden over %d s',
    window = 'Ruit inslaan', windscreen = 'Voorruit inslaan', door = 'Deur openbuigen', frame = 'Raamlijst openbuigen', hit = 'Als de ring sluit', pull = 'Vasthouden: bestuurder eruit trekken', let_go = 'Loslaten',
    no_right = 'Dat mag je niet.', no_item = 'Dit heb je nodig: %s', not_now = 'Dat kan nu niet.', busy = 'Iemand anders is al bezig.', too_far = 'Te ver weg',
    lost = 'Te veel ringen gemist. Begin opnieuw.',
    help = 'Staff: iemand in de auto vastzetten (me, een spelernummer), iedereen bevrijden (off) of alleen proberen (test)',
    usage = '/%s me, /%s 12, /%s off of /%s test', done = 'Zit vast.', let_out = 'Iedereen is vrij.', none = 'Er zit niemand vast.', no_player = 'Die speler bestaat niet.',
    no_driver = 'Die speler zit niet achter het stuur van een auto.', already = 'Zit al vast.', test = 'De bestuurder voor je zit vast. Ga helpen.', no_room = 'Voor je is geen plaats voor een auto.',
    no_car = 'Je server verwijdert auto\'s die het spel van een speler maakt. Stap in een auto en typ /%s me.',
    broken = 'De hamer ontbreekt. Neem de ZIP van de pagina Releases, niet de broncode.',
}

Texts.pl = {
    trapped = 'Jesteś uwięziony w aucie.', call = 'Wołaj o pomoc', free = 'Przytrzymaj: uwolnij się', free_in = 'Uwolnisz się za %d s',
    window = 'Wybij szybę', windscreen = 'Wybij przednią szybę', door = 'Wyłam drzwi', frame = 'Odegnij ramę szyby', hit = 'Gdy pierścień się zamknie', pull = 'Przytrzymaj: wyciągnij kierowcę', let_go = 'Puść',
    no_right = 'Nie wolno ci tego robić.', no_item = 'Potrzebujesz tego: %s', not_now = 'Teraz nie możesz tego zrobić.', busy = 'Ktoś inny już to robi.', too_far = 'Za daleko',
    lost = 'Za dużo chybionych pierścieni. Zacznij od nowa.',
    help = 'Obsługa: uwięź kogoś w aucie (me, numer gracza), uwolnij wszystkich (off) albo wypróbuj samemu (test)',
    usage = '/%s me, /%s 12, /%s off lub /%s test', done = 'Uwięziony.', let_out = 'Wszyscy są wolni.', none = 'Nikt nie jest uwięziony.', no_player = 'Nie ma takiego gracza.',
    no_driver = 'Ten gracz nie siedzi za kierownicą auta.', already = 'Jest już uwięziony.', test = 'Kierowca przed tobą jest uwięziony. Idź pomóc.', no_room = 'Przed tobą nie ma miejsca na auto.',
    no_car = 'Twój serwer usuwa auta tworzone przez grę gracza. Wsiądź do auta i wpisz /%s me.',
    broken = 'Brakuje młotka. Pobierz ZIP ze strony Releases, a nie kod źródłowy.',
}

Texts.tr = {
    trapped = 'Araçta sıkıştın.', call = 'Yardım çağır', free = 'Basılı tut: kendini kurtar', free_in = 'Kendini kurtarmaya %d sn',
    window = 'Camı kır', windscreen = 'Ön camı kır', door = 'Kapıyı zorla aç', frame = 'Ön cam çerçevesini zorla aç', hit = 'Halka kapanınca', pull = 'Basılı tut: sürücüyü çıkar', let_go = 'Bırak',
    no_right = 'Buna iznin yok.', no_item = 'Şuna ihtiyacın var: %s', not_now = 'Bunu şimdi yapamazsın.', busy = 'Başka biri zaten uğraşıyor.', too_far = 'Çok uzak',
    lost = 'Çok fazla halka kaçırdın. Baştan başla.',
    help = 'Yetkili: birini aracında sıkıştır (me, oyuncu numarası), herkesi kurtar (off) veya tek başına dene (test)',
    usage = '/%s me, /%s 12, /%s off veya /%s test', done = 'Sıkıştı.', let_out = 'Herkes kurtuldu.', none = 'Sıkışan kimse yok.', no_player = 'Böyle bir oyuncu yok.',
    no_driver = 'Bu oyuncu bir aracın direksiyonunda değil.', already = 'Zaten sıkışmış.', test = 'Önündeki sürücü sıkıştı. Git ve yardım et.', no_room = 'Önünde bir araç için yer yok.',
    no_car = 'Sunucun, oyuncuların oyununun oluşturduğu araçları siliyor. Bir araca bin ve /%s me yaz.',
    broken = 'Çekiç eksik. Kaynak kodu değil, Releases sayfasındaki ZIP dosyasını al.',
}
