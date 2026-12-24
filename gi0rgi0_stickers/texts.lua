-- What the player reads. For another language copy one block, change the two letters to those of txAdmin (Settings, General, Language) and translate it.
-- A language without a block of its own shows English, and so does a line that is missing. %d = a number.
Texts = {}

Texts.en = {
    -- what is wrong, one line
    no_car = 'Stand beside a car and look at it.', in_car = 'Get out first.', too_far = 'Too far away.', moving = 'The car has to stand still.', not_now = 'You cannot do that now.',
    no_right = 'You may not put stickers on cars.', not_yours = 'This is not your car.', full = 'No room: a car can have %d stickers.',
    no_picture = 'This picture is no longer there.', size = 'This size is not allowed.', failed = 'That did not work. Try again.', cleared = 'Stickers taken off: %d',
    broken = 'There are no stickers on this server yet. Please tell the staff.',
    -- while he aims
    aim = 'Look at the car', glass = 'It does not hold on glass', doors = 'Shut the doors first', edge = 'Not enough metal here', far = 'Go closer',
    -- the keys at the bottom
    put = 'Put it on', done = 'Done', size_key = 'Size', turn = 'Turn', picture = 'Picture', set = 'Set', mirror = 'Mirror', take = 'Take off',
    other = 'Other side', other_off = 'off', other_same = 'the same', other_mirror = 'mirrored',
    -- the folders in pictures: own = the files that lie in it directly. Folders that have no word here show their own name
    own = 'This server', numbers = 'Numbers', stripes = 'Stripes', flames = 'Flames', shapes = 'Shapes', words = 'Words',
    key = 'Car stickers', help = 'Put stickers on the car in front of you', help_clear = 'clear = take all stickers off this car',
}

Texts.fr = {
    no_car = 'Mettez-vous à côté d\'une voiture et regardez-la.', in_car = 'Descendez d\'abord.', too_far = 'Trop loin.', moving = 'La voiture doit être à l\'arrêt.', not_now = 'Impossible pour le moment.',
    no_right = 'Vous ne pouvez pas coller d\'autocollants.', not_yours = 'Ce n\'est pas votre voiture.', full = 'Plus de place : %d autocollants par voiture.',
    no_picture = 'Cette image n\'existe plus.', size = 'Cette taille n\'est pas permise.', failed = 'Cela n\'a pas marché. Réessayez.', cleared = 'Autocollants retirés : %d',
    broken = 'Il n\'y a pas encore d\'autocollants sur ce serveur. Prévenez le staff.',
    aim = 'Regardez la voiture', glass = 'Cela ne tient pas sur les vitres', doors = 'Fermez d\'abord les portes', edge = 'Pas assez de tôle ici', far = 'Approchez-vous',
    put = 'Coller', done = 'Terminé', size_key = 'Taille', turn = 'Tourner', picture = 'Image', set = 'Série', mirror = 'Miroir', take = 'Décoller',
    other = 'Autre côté', other_off = 'non', other_same = 'la même', other_mirror = 'en miroir',
    own = 'Ce serveur', numbers = 'Chiffres', stripes = 'Bandes', flames = 'Flammes', shapes = 'Formes', words = 'Mots',
    key = 'Autocollants pour voitures', help = 'Coller des autocollants sur la voiture devant vous', help_clear = 'clear = retirer tous les autocollants de cette voiture',
}

Texts.de = {
    no_car = 'Stell dich neben ein Auto und sieh es an.', in_car = 'Steig erst aus.', too_far = 'Zu weit weg.', moving = 'Das Auto muss stehen.', not_now = 'Das geht gerade nicht.',
    no_right = 'Du darfst keine Sticker anbringen.', not_yours = 'Das ist nicht dein Auto.', full = 'Kein Platz: ein Auto kann %d Sticker haben.',
    no_picture = 'Dieses Bild gibt es nicht mehr.', size = 'Diese Größe ist nicht erlaubt.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.', cleared = 'Entfernte Sticker: %d',
    broken = 'Auf diesem Server gibt es noch keine Sticker. Bitte sag dem Team Bescheid.',
    aim = 'Sieh das Auto an', glass = 'Auf Glas hält er nicht', doors = 'Mach erst die Türen zu', edge = 'Hier ist zu wenig Blech', far = 'Geh näher heran',
    put = 'Aufkleben', done = 'Fertig', size_key = 'Größe', turn = 'Drehen', picture = 'Bild', set = 'Serie', mirror = 'Spiegeln', take = 'Abziehen',
    other = 'Andere Seite', other_off = 'aus', other_same = 'gleich', other_mirror = 'gespiegelt',
    own = 'Dieser Server', numbers = 'Zahlen', stripes = 'Streifen', flames = 'Flammen', shapes = 'Formen', words = 'Wörter',
    key = 'Autosticker', help = 'Sticker auf das Auto vor dir kleben', help_clear = 'clear = alle Sticker von diesem Auto abziehen',
}

Texts.es = {
    no_car = 'Ponte al lado de un coche y míralo.', in_car = 'Primero sal del coche.', too_far = 'Demasiado lejos.', moving = 'El coche tiene que estar parado.', not_now = 'Ahora no puedes hacer eso.',
    no_right = 'No puedes poner pegatinas en los coches.', not_yours = 'Este no es tu coche.', full = 'No hay sitio: un coche puede llevar %d pegatinas.',
    no_picture = 'Esta imagen ya no existe.', size = 'Este tamaño no está permitido.', failed = 'No ha funcionado. Inténtalo otra vez.', cleared = 'Pegatinas quitadas: %d',
    broken = 'Todavía no hay pegatinas en este servidor. Avisa al staff.',
    aim = 'Mira el coche', glass = 'En el cristal no se pega', doors = 'Primero cierra las puertas', edge = 'Aquí hay poca chapa', far = 'Acércate',
    put = 'Pegar', done = 'Listo', size_key = 'Tamaño', turn = 'Girar', picture = 'Imagen', set = 'Serie', mirror = 'Espejo', take = 'Quitar',
    other = 'Otro lado', other_off = 'no', other_same = 'igual', other_mirror = 'en espejo',
    own = 'Este servidor', numbers = 'Números', stripes = 'Franjas', flames = 'Llamas', shapes = 'Formas', words = 'Palabras',
    key = 'Pegatinas para coches', help = 'Poner pegatinas en el coche que tienes delante', help_clear = 'clear = quitar todas las pegatinas de este coche',
}

Texts.pt = {
    no_car = 'Fique ao lado de um carro e olhe para ele.', in_car = 'Saia primeiro do carro.', too_far = 'Longe demais.', moving = 'O carro tem de estar parado.', not_now = 'Agora não é possível.',
    no_right = 'Você não pode colar adesivos em carros.', not_yours = 'Este carro não é seu.', full = 'Sem espaço: um carro pode ter %d adesivos.',
    no_picture = 'Esta imagem já não existe.', size = 'Este tamanho não é permitido.', failed = 'Não funcionou. Tente de novo.', cleared = 'Adesivos retirados: %d',
    broken = 'Ainda não há adesivos neste servidor. Avise a equipe.',
    aim = 'Olhe para o carro', glass = 'No vidro não cola', doors = 'Feche primeiro as portas', edge = 'Aqui há pouca chapa', far = 'Chegue mais perto',
    put = 'Colar', done = 'Pronto', size_key = 'Tamanho', turn = 'Girar', picture = 'Imagem', set = 'Série', mirror = 'Espelhar', take = 'Descolar',
    other = 'Outro lado', other_off = 'não', other_same = 'igual', other_mirror = 'espelhado',
    own = 'Este servidor', numbers = 'Números', stripes = 'Faixas', flames = 'Chamas', shapes = 'Formas', words = 'Palavras',
    key = 'Adesivos para carros', help = 'Colar adesivos no carro à sua frente', help_clear = 'clear = retirar todos os adesivos deste carro',
}

Texts.it = {
    no_car = 'Mettiti accanto a un\'auto e guardala.', in_car = 'Prima scendi.', too_far = 'Troppo lontano.', moving = 'L\'auto deve essere ferma.', not_now = 'Ora non puoi farlo.',
    no_right = 'Non puoi mettere adesivi sulle auto.', not_yours = 'Questa non è la tua auto.', full = 'Non c\'è posto: un\'auto può avere %d adesivi.',
    no_picture = 'Questa immagine non c\'è più.', size = 'Questa misura non è permessa.', failed = 'Non ha funzionato. Riprova.', cleared = 'Adesivi tolti: %d',
    broken = 'Su questo server non ci sono ancora adesivi. Avvisa lo staff.',
    aim = 'Guarda l\'auto', glass = 'Sul vetro non tiene', doors = 'Prima chiudi le portiere', edge = 'Qui c\'è poca lamiera', far = 'Avvicinati',
    put = 'Attacca', done = 'Fatto', size_key = 'Misura', turn = 'Gira', picture = 'Immagine', set = 'Serie', mirror = 'Specchia', take = 'Stacca',
    other = 'Altro lato', other_off = 'no', other_same = 'uguale', other_mirror = 'a specchio',
    own = 'Questo server', numbers = 'Numeri', stripes = 'Strisce', flames = 'Fiamme', shapes = 'Forme', words = 'Parole',
    key = 'Adesivi per auto', help = 'Metti adesivi sull\'auto davanti a te', help_clear = 'clear = togliere tutti gli adesivi da questa auto',
}

Texts.nl = {
    no_car = 'Ga naast een auto staan en kijk ernaar.', in_car = 'Stap eerst uit.', too_far = 'Te ver weg.', moving = 'De auto moet stilstaan.', not_now = 'Dat kan nu niet.',
    no_right = 'Je mag geen stickers op auto\'s plakken.', not_yours = 'Dit is niet jouw auto.', full = 'Geen plaats: een auto kan %d stickers hebben.',
    no_picture = 'Deze afbeelding is er niet meer.', size = 'Dit formaat mag niet.', failed = 'Dat is niet gelukt. Probeer het opnieuw.', cleared = 'Stickers verwijderd: %d',
    broken = 'Er zijn nog geen stickers op deze server. Meld het aan het team.',
    aim = 'Kijk naar de auto', glass = 'Op glas blijft hij niet zitten', doors = 'Doe eerst de deuren dicht', edge = 'Hier is te weinig plaatwerk', far = 'Kom dichterbij',
    put = 'Plakken', done = 'Klaar', size_key = 'Formaat', turn = 'Draaien', picture = 'Afbeelding', set = 'Serie', mirror = 'Spiegelen', take = 'Eraf halen',
    other = 'Andere kant', other_off = 'uit', other_same = 'hetzelfde', other_mirror = 'gespiegeld',
    own = 'Deze server', numbers = 'Cijfers', stripes = 'Strepen', flames = 'Vlammen', shapes = 'Vormen', words = 'Woorden',
    key = 'Autostickers', help = 'Stickers plakken op de auto voor je', help_clear = 'clear = alle stickers van deze auto halen',
}

Texts.pl = {
    no_car = 'Stań obok samochodu i spójrz na niego.', in_car = 'Najpierw wysiądź.', too_far = 'Za daleko.', moving = 'Samochód musi stać.', not_now = 'Teraz nie możesz tego zrobić.',
    no_right = 'Nie możesz naklejać naklejek na samochody.', not_yours = 'To nie jest twój samochód.', full = 'Brak miejsca: samochód może mieć %d naklejek.',
    no_picture = 'Tego obrazka już nie ma.', size = 'Ten rozmiar nie jest dozwolony.', failed = 'Nie udało się. Spróbuj ponownie.', cleared = 'Usunięte naklejki: %d',
    broken = 'Na tym serwerze nie ma jeszcze naklejek. Powiadom administrację.',
    aim = 'Spójrz na samochód', glass = 'Na szybie się nie trzyma', doors = 'Najpierw zamknij drzwi', edge = 'Tu jest za mało blachy', far = 'Podejdź bliżej',
    put = 'Naklej', done = 'Gotowe', size_key = 'Rozmiar', turn = 'Obrót', picture = 'Obrazek', set = 'Zestaw', mirror = 'Odbicie', take = 'Odklej',
    other = 'Druga strona', other_off = 'nie', other_same = 'taka sama', other_mirror = 'odbita',
    own = 'Ten serwer', numbers = 'Cyfry', stripes = 'Pasy', flames = 'Płomienie', shapes = 'Kształty', words = 'Słowa',
    key = 'Naklejki na samochód', help = 'Naklej naklejki na samochód przed tobą', help_clear = 'clear = usuń wszystkie naklejki z tego samochodu',
}

Texts.tr = {
    no_car = 'Bir aracın yanında dur ve ona bak.', in_car = 'Önce araçtan in.', too_far = 'Çok uzak.', moving = 'Araç hareketsiz olmalı.', not_now = 'Şu anda bunu yapamazsın.',
    no_right = 'Araçlara çıkartma yapıştıramazsın.', not_yours = 'Bu senin aracın değil.', full = 'Yer yok: bir araçta en fazla %d çıkartma olabilir.',
    no_picture = 'Bu resim artık yok.', size = 'Bu boyuta izin yok.', failed = 'Olmadı. Tekrar dene.', cleared = 'Çıkarılan çıkartmalar: %d',
    broken = 'Bu sunucuda henüz çıkartma yok. Yetkililere haber ver.',
    aim = 'Araca bak', glass = 'Cama yapışmaz', doors = 'Önce kapıları kapat', edge = 'Burada yeterli yüzey yok', far = 'Yaklaş',
    put = 'Yapıştır', done = 'Bitti', size_key = 'Boyut', turn = 'Döndür', picture = 'Resim', set = 'Seri', mirror = 'Aynala', take = 'Çıkar',
    other = 'Diğer taraf', other_off = 'yok', other_same = 'aynı', other_mirror = 'aynalı',
    own = 'Bu sunucu', numbers = 'Sayılar', stripes = 'Şeritler', flames = 'Alevler', shapes = 'Şekiller', words = 'Kelimeler',
    key = 'Araç çıkartmaları', help = 'Önündeki araca çıkartma yapıştır', help_clear = 'clear = bu araçtaki tüm çıkartmaları çıkar',
}
