-- The names on the signs and the words of the hints. For another language copy one block, change the two letters to those of txAdmin (Settings, General,
-- Language) and translate it. A language without a block of its own shows English, and so does a line that is missing.
-- A name on a sign can also stand in config.lua, for every line on its own: name = 'SUPER E10'.
Texts = {}

Texts.en = {
    regular = 'REGULAR', plus = 'PLUS', premium = 'PREMIUM', diesel = 'DIESEL', electric = 'ELECTRIC', kerosene = 'KEROSENE',
    -- the hints. %s is a key, or the name of a script
    change = 'Change the prices', pack = 'Pack up', hold = 'Hold %s to pack up', from = 'The prices come from %s.',
    locked = 'The pumps of %s do not take their price from this sign.',
    put = 'Put it up', turn = 'Turn', size = 'Tall or small', stop = 'Cancel',
    line = 'Line', price = 'Price', normal = 'Normal price', done = 'Done',
    -- what is wrong
    no_right = 'You are not allowed to do that.', gone = 'This sign is gone.', quick = 'One moment, please.', not_now = 'You cannot do that now.', failed = 'That did not work. Try again.',
    broken = 'The price signs are not installed completely. Please tell the staff.',
    too_far = 'Too far away', too_steep = 'Too steep here', in_water = 'Not in the water', in_vehicle = 'Get out of the vehicle first', no_ground = 'No ground here', taken = 'Another sign is in the way', blocked = 'Something is in the way',
    cleared = 'Signs taken away: %d', help = 'Staff: put up a price sign', help_more = 'small, clear, set, reset or list',
}

Texts.fr = {
    regular = 'SP95', plus = 'SP98', premium = 'PREMIUM', diesel = 'GAZOLE', electric = 'ÉLECTRIQUE', kerosene = 'KÉROSÈNE',
    change = 'Changer les prix', pack = 'Ranger', hold = 'Maintenez %s pour ranger', from = 'Les prix viennent de %s.',
    locked = 'Les pompes de %s ne prennent pas leur prix sur ce panneau.',
    put = 'Installer', turn = 'Tourner', size = 'Grand ou petit', stop = 'Annuler',
    line = 'Ligne', price = 'Prix', normal = 'Prix normal', done = 'Terminé',
    no_right = 'Vous n\'avez pas le droit de faire cela.', gone = 'Ce panneau n\'est plus là.', quick = 'Un instant, s\'il vous plaît.', not_now = 'Impossible pour le moment.', failed = 'Cela n\'a pas marché. Réessayez.',
    broken = 'Les panneaux de prix ne sont pas installés complètement. Prévenez le staff.',
    too_far = 'Trop loin', too_steep = 'Trop en pente ici', in_water = 'Pas dans l\'eau', in_vehicle = 'Descendez d\'abord du véhicule', no_ground = 'Pas de sol ici', taken = 'Un autre panneau est au même endroit', blocked = 'Il y a quelque chose à cet endroit',
    cleared = 'Panneaux retirés : %d', help = 'Staff : installer un panneau de prix', help_more = 'small, clear, set, reset ou list',
}

Texts.de = {
    regular = 'SUPER', plus = 'SUPER PLUS', premium = 'PREMIUM', diesel = 'DIESEL', electric = 'STROM', kerosene = 'KEROSIN',
    change = 'Preise ändern', pack = 'Abbauen', hold = '%s halten zum Abbauen', from = 'Die Preise kommen von %s.',
    locked = 'Die Zapfsäulen von %s nehmen ihren Preis nicht von diesem Schild.',
    put = 'Aufstellen', turn = 'Drehen', size = 'Groß oder klein', stop = 'Abbrechen',
    line = 'Zeile', price = 'Preis', normal = 'Normaler Preis', done = 'Fertig',
    no_right = 'Das darfst du nicht.', gone = 'Dieses Schild gibt es nicht mehr.', quick = 'Einen Moment, bitte.', not_now = 'Das geht gerade nicht.', failed = 'Das hat nicht geklappt. Versuch es noch einmal.',
    broken = 'Die Preisschilder sind nicht vollständig installiert. Bitte sag dem Team Bescheid.',
    too_far = 'Zu weit weg', too_steep = 'Hier ist es zu steil', in_water = 'Nicht im Wasser', in_vehicle = 'Steig erst aus dem Fahrzeug aus', no_ground = 'Hier ist kein Boden', taken = 'Hier steht schon ein Schild', blocked = 'Hier steht etwas im Weg',
    cleared = 'Abgebaute Schilder: %d', help = 'Team: ein Preisschild aufstellen', help_more = 'small, clear, set, reset oder list',
}

Texts.es = {
    regular = 'REGULAR', plus = 'SÚPER', premium = 'PREMIUM', diesel = 'DIÉSEL', electric = 'ELÉCTRICO', kerosene = 'QUEROSENO',
    change = 'Cambiar los precios', pack = 'Recoger', hold = 'Mantén %s para recoger', from = 'Los precios vienen de %s.',
    locked = 'Los surtidores de %s no toman su precio de este panel.',
    put = 'Colocar', turn = 'Girar', size = 'Grande o pequeño', stop = 'Cancelar',
    line = 'Línea', price = 'Precio', normal = 'Precio normal', done = 'Listo',
    no_right = 'No tienes permiso para hacer eso.', gone = 'Este panel ya no está.', quick = 'Un momento, por favor.', not_now = 'Ahora no puedes hacerlo.', failed = 'No ha funcionado. Inténtalo otra vez.',
    broken = 'Los paneles de precios no están instalados por completo. Avisa al staff.',
    too_far = 'Demasiado lejos', too_steep = 'Demasiada pendiente', in_water = 'En el agua no', in_vehicle = 'Baja primero del vehículo', no_ground = 'Aquí no hay suelo', taken = 'Ya hay otro panel aquí', blocked = 'Hay algo en medio',
    cleared = 'Paneles retirados: %d', help = 'Staff: colocar un panel de precios', help_more = 'small, clear, set, reset o list',
}

Texts.pt = {
    regular = 'COMUM', plus = 'ADITIVADA', premium = 'PREMIUM', diesel = 'DIESEL', electric = 'ELÉTRICO', kerosene = 'QUEROSENE',
    change = 'Alterar os preços', pack = 'Recolher', hold = 'Segure %s para recolher', from = 'Os preços vêm de %s.',
    locked = 'As bombas de %s não usam o preço deste painel.',
    put = 'Colocar', turn = 'Girar', size = 'Grande ou pequeno', stop = 'Cancelar',
    line = 'Linha', price = 'Preço', normal = 'Preço normal', done = 'Pronto',
    no_right = 'Você não tem permissão para isso.', gone = 'Este painel não está mais aqui.', quick = 'Um momento, por favor.', not_now = 'Você não pode fazer isso agora.', failed = 'Não deu certo. Tente de novo.',
    broken = 'Os painéis de preços não estão instalados por completo. Avise a staff.',
    too_far = 'Longe demais', too_steep = 'Inclinado demais aqui', in_water = 'Na água não', in_vehicle = 'Saia do veículo primeiro', no_ground = 'Aqui não há chão', taken = 'Já existe outro painel aqui', blocked = 'Há algo no caminho',
    cleared = 'Painéis retirados: %d', help = 'Staff: colocar um painel de preços', help_more = 'small, clear, set, reset ou list',
}

Texts.it = {
    regular = 'BENZINA', plus = 'SUPER', premium = 'PREMIUM', diesel = 'GASOLIO', electric = 'ELETTRICO', kerosene = 'CHEROSENE',
    change = 'Cambia i prezzi', pack = 'Smonta', hold = 'Tieni premuto %s per smontare', from = 'I prezzi vengono da %s.',
    locked = 'Le pompe di %s non prendono il prezzo da questo pannello.',
    put = 'Monta', turn = 'Gira', size = 'Grande o piccolo', stop = 'Annulla',
    line = 'Riga', price = 'Prezzo', normal = 'Prezzo normale', done = 'Fatto',
    no_right = 'Non hai il permesso di farlo.', gone = 'Questo pannello non c\'è più.', quick = 'Un momento, per favore.', not_now = 'Adesso non puoi farlo.', failed = 'Non ha funzionato. Riprova.',
    broken = 'I pannelli dei prezzi non sono installati completamente. Avvisa lo staff.',
    too_far = 'Troppo lontano', too_steep = 'Troppo ripido qui', in_water = 'Non in acqua', in_vehicle = 'Prima scendi dal veicolo', no_ground = 'Qui non c\'è terreno', taken = 'Qui c\'è già un altro pannello', blocked = 'C\'è qualcosa in mezzo',
    cleared = 'Pannelli tolti: %d', help = 'Staff: monta un pannello dei prezzi', help_more = 'small, clear, set, reset o list',
}

Texts.nl = {
    regular = 'EURO 95', plus = 'SUPER PLUS', premium = 'PREMIUM', diesel = 'DIESEL', electric = 'STROOM', kerosene = 'KEROSINE',
    change = 'Prijzen wijzigen', pack = 'Opruimen', hold = 'Houd %s ingedrukt om op te ruimen', from = 'De prijzen komen van %s.',
    locked = 'De pompen van %s nemen hun prijs niet van dit bord.',
    put = 'Neerzetten', turn = 'Draaien', size = 'Groot of klein', stop = 'Annuleren',
    line = 'Regel', price = 'Prijs', normal = 'Normale prijs', done = 'Klaar',
    no_right = 'Dat mag je niet doen.', gone = 'Dit bord is er niet meer.', quick = 'Een moment, alsjeblieft.', not_now = 'Dat kan nu niet.', failed = 'Dat is niet gelukt. Probeer het nog eens.',
    broken = 'De prijsborden zijn niet volledig geïnstalleerd. Meld het bij de staff.',
    too_far = 'Te ver weg', too_steep = 'Te steil hier', in_water = 'Niet in het water', in_vehicle = 'Stap eerst uit het voertuig', no_ground = 'Hier is geen grond', taken = 'Hier staat al een bord', blocked = 'Er staat iets in de weg',
    cleared = 'Borden weggehaald: %d', help = 'Staff: een prijsbord neerzetten', help_more = 'small, clear, set, reset of list',
}

Texts.pl = {
    regular = 'PB95', plus = 'PB98', premium = 'PREMIUM', diesel = 'DIESEL', electric = 'PRĄD', kerosene = 'NAFTA',
    change = 'Zmień ceny', pack = 'Zwiń', hold = 'Przytrzymaj %s, aby zwinąć', from = 'Ceny pochodzą z %s.',
    locked = 'Dystrybutory %s nie biorą ceny z tej tablicy.',
    put = 'Postaw', turn = 'Obróć', size = 'Duża lub mała', stop = 'Anuluj',
    line = 'Wiersz', price = 'Cena', normal = 'Zwykła cena', done = 'Gotowe',
    no_right = 'Nie wolno ci tego robić.', gone = 'Tej tablicy już nie ma.', quick = 'Chwileczkę.', not_now = 'Teraz nie możesz tego zrobić.', failed = 'Nie udało się. Spróbuj jeszcze raz.',
    broken = 'Tablice z cenami nie są w pełni zainstalowane. Powiadom administrację.',
    too_far = 'Za daleko', too_steep = 'Tu jest za stromo', in_water = 'Nie w wodzie', in_vehicle = 'Najpierw wysiądź z pojazdu', no_ground = 'Tu nie ma podłoża', taken = 'Tu stoi już inna tablica', blocked = 'Coś tu stoi na drodze',
    cleared = 'Zabrane tablice: %d', help = 'Administracja: postaw tablicę z cenami', help_more = 'small, clear, set, reset lub list',
}

Texts.tr = {
    regular = 'KURŞUNSUZ', plus = 'SÜPER', premium = 'PREMIUM', diesel = 'MOTORİN', electric = 'ELEKTRİK', kerosene = 'GAZYAĞI',
    change = 'Fiyatları değiştir', pack = 'Kaldır', hold = 'Kaldırmak için %s basılı tutun', from = 'Fiyatlar %s betiğinden geliyor.',
    locked = '%s pompaları fiyatı bu tabeladan almıyor.',
    put = 'Yerleştir', turn = 'Döndür', size = 'Büyük veya küçük', stop = 'İptal',
    line = 'Satır', price = 'Fiyat', normal = 'Normal fiyat', done = 'Tamam',
    no_right = 'Bunu yapma izniniz yok.', gone = 'Bu tabela yok oldu.', quick = 'Bir saniye.', not_now = 'Bu durumda olmaz.', failed = 'Hata oldu. Tekrar deneyin.',
    broken = 'Fiyat tabelaları tam kurulmamış. Lütfen yetkililere haber verin.',
    too_far = 'Çok uzak', too_steep = 'Zemin çok dik', in_water = 'Suda olmaz', in_vehicle = 'Önce araçtan inin', no_ground = 'Burada zemin yok', taken = 'Burada zaten bir tabela var', blocked = 'Burada bir engel var',
    cleared = 'Kaldırılan tabela: %d', help = 'Yetkili: fiyat tabelası yerleştir', help_more = 'small, clear, set, reset veya list',
}
