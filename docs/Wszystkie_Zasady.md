## RUN

run się składa z 21 “pokoi” na zmianę sklep/walka zaczynając od walki

## Słowniczek pojęć

- SCORE = suma wartości wszystkich kart, po standzie JUŻ NIE JEST OGRANICZONA MAX CAP-EM

- MAX CAP = maksymalny cap po przebiciu którego gracz przegrywa (bazowo 11)

- SET = talia na 1 rundę (bazowo z 11 kart)

## Walka

## Walka z krupierem do 2 wygranych rund

POCZĄTEK RUNDY:

losuje ci się n z 20(twoich) kart (n zależne od pasywek, bazowo 11)

- 2. wybierasz dowolną (m) liczbę kart z n wył. kart

- 3. wybrane karty sie usuwają z tej rundy (zostają w puli 20)

- 4. dobierasz (losowo) m kart (do SETA n-m) z całej swojej talii

- 5. z SETEM kart grasz rundę

- 6. dostajesz 1 kartę na rękę

RUNDA: kasyno ma score const (temp) = X

Akcje: HIT: dobierasz z setu kartę

STAND: zakończ rundę

- jak SCORE gracza > MAX CAP PRZEGRYWASZ RUNDĘ

- jak SCORE gracza <= MAX CAP > X WYGRYWASZ RUNDE

Jeśli wygrywasz rundę to naliczają się wszystkie chipy po koleji w wybranej kolejności przez gracza. Po tym

- jak SCORE gracza > X WYGRYWASZ RUNDĘ jak nie to PRZEGRYWASZ RUNDĘ

Jeżeli gracz wygrywa walkę dostaje kasę = 3 + ⎣ 𝑠𝑢𝑚𝑚𝑎 𝑆𝐶𝑂𝑅𝐸 𝑧𝑎 𝑤𝑠𝑧𝑦𝑡𝑘𝑖𝑒 𝑟𝑢𝑛𝑑𝑦 / 3𝑋 ⎦ 

ALBO 

3 + ⎣2 * 𝑠𝑢𝑚𝑚𝑎 𝑆𝐶𝑂𝑅𝐸 𝑧𝑎 𝑤𝑠𝑧𝑦𝑡𝑘𝑖𝑒 𝑟𝑢𝑛𝑑𝑦 / 3𝑋 ⎦ (jeżeli nie przegrałeś ani jednej rundy)

Jeżeli gracz przegrywa walkę, run się kończy

UI WALKI

![[UI.png|442]]

## Sklep

W sklepie znajdują się 4 kategorie przedmiotów:

- Karty (do wsadzenia w nasz deck bazowo 20 kart)

- Gamblers Chipy (nasze pasywne bonusy)

- Itemy jednorazowego użytku

- General Upgrade-y

Każdy przedmiot pod sobą ma napisane ile kosztuje. Jak się na jego najedzie to pisze co robi. Po jego zakupie w jego miejsce nic nowego się nie pojawia.

Karty: Po zakupie karty ta wpada do naszego decku, który bazowo ma 20 kart.

Lucky Chipy: Po zakupie wpadają one do naszych chipów. Ich display poza walką znajduje się na środku górnego paska. Można ich mieć maksymalnie 5. Zanim gracz, który ma pełno chipów może kupić kolejnego musi jakiegoś sprzedać.

Itemy jednorazowego użytku: Po zakupie wpadają do display-a. Display jest w sklepie niewidoczny albo można zrobić wysuwany UI.

General Upgrade-y: W sklepie znajdują się do wyboru dwa upgarde-y które fundamentalnie wpływają na rozgrywkę.

Gracz może kupić tylko jedno. Przykłady:

- Usuń 2 karty z talii

- Twoja talia jednej rundy zwiększa się o +1 lub -1 kartę

- MAX CAP się zwiększa o 1


UI SKLEPU

![[ShopUI.png|440]]

## LUCKY CHIPY

- 1. small lucky chip: +3 score do asów i 2

- 2. big lucky chip: *2 score dla 4 i 5

- 3. triforce lucky chip: gdy na rece >= 2 trójki ich score *3 (ZELDA)

- 4. red lucky chip: +3 score dla kier i karo

- 5. black lucky chip: *2 score dla pik i trefl

- 6. pride lucky chip: *4 score jeżeli na ręce są wszytkie 4 kolory

- 7. bing bong lucky chip: raz na walkę możesz się zapytać czy następna karta wybije poza CAP (PEAK)

- 8. companion lucky chip: *5 score ale po jednej walce się usuwa (PORTAL)

- 9. gamblers lucky chip: na początku walki zamienia się w przypadkowy chip <- tu reference wkleić

- 10. minä lucky chip: modifiery adytywne i multyplikatywne się zamieniają (NOITA)

- 11. keke lucky chip: wszystkie modifiery wpływają na wszytkie karty <-tu balance wkleić (BABA IS YOU)

- 12. unusual lucky chip: wszystkie karty z poza bazowego decka score +1

- 13. robot lucky chip: jeżeli dokładnie dobijasz do CAP+ 5 do score (dicy dungeons)

- 14. The one chip: score * ilość 1 w ręce (1 jeżeli nie ma w ręce) (LOTR)

- 15. lucky cat chip: jeżeli w ręce conajmniej 2 pary score *2 (clover pit)

- 16. placeholder lucky chip: asy liczą się jako 6

- 17. cabbage lucky chip: elementalne karty +2 do score (ATLA)

- 18. Absoulte lucky chip: score z kart to wartość bezwzględna

- 19. Oceans lucky chip: Jeśli masz zagrane DOKŁADNIE 11 kart to score * 11

- 20. broken lucky chip: liczby niecałkowite * 3

- 21. Royal promise: W tej rundzie zdobądź *2 score jeżeli masz co najmniej 3 karty w jednym kolorze (root)

- 22. Prismatic Shard: Za każdą kartę kier dodaje się globalny mnożnik score +0.25 (stardew valley)

## Karty Specjalne

- KARTY uno +2 : liczy się karo 2 ale dobiera kartę koloru najczęstszego w SET (uno)

- water card : wymień 2 karty z ręki (wartość 1) (avatar last airbender)

- earth card : nakłada dampen na 1 karte w ręce (-1 do wartośći) (wartość 1) (avatar last airbender)

- fire card : odrzuć 2 karty z ręki (wartość 1) (avatar last airbender)

- air card : nakłada elevate na 1 karte w ręce (+1 do wartośći) (wartość 1) (avatar last airbender)

- karty : 6 7 8 (zwykłe)

- karty : -as -2 -3 -4 -5 (takie antimatter)

- karty :½ ⅓ ¼ (zwykłe)

- Jimbo: przypadkowy chip w tej rundzie triggeruje się 2 razy (balatro)

- The Moon -> 18 : zmniejsza swoją wartość o 4 za każdą kartę karo w talii (tarrot)

- The Devil-> -15 : zwiększa swoją o 4 wartość za każdą karte kier w talii (tarrot)

- Bird Card -> 2 : liczy się jako każdy symbol kart (Root)

- Scrape -> 2: dobierz 3 karty, odrzuc wszystkie powyzej 1 (#kreatywnosc) (slay the spire) 

- Pie: ma wartość π + e

- Pi: ma wartość π

## One Time Use Itemy

1. Złote YAPko - Zwiększa MAX CAP o 2 na tę rundę (minecraft)

2. Dama pik - Zmniejsza score w tej rundzie o 2 

3. King of Hearts - Wyrzuć kartę z ręki (shrug)

4. Jedynka w butelce - Po użyciu dobierz kartę o losową nominale 1 (Inscryption)

5. Sokka's spreadsheet - Dobierz wybraną kartę z SET (ATLA)

6. Scrying Eye - Podejrzyj następne 3 karty które dobierzesz. Możesz wyrzucić dowolną ich ilość. (slay the spire)

7. Gambler's brew - wybierz do 3 kart. odrzuć je i dobierz tyle samo w ich miejsce (slay the spire) 

8. The Roots - Wybierz dowolną ilość kart w ręce. Ich wartość zostaje zpierwiastkowana. (Peak)

9. Taxes - Do każdej kart score -0.2 (turnip boy commits tax evasion)

10. Alter the Future - Do SET dołóż 5 losowych kart z talii (Exploding Kittens)

11. Neuralyzer - Z SET wyrzuć 5 losowych kart (Men In Black)

12. Kaleidoscope - Wybierz dowolną ilość kart z ręki. Zmienia się im suit na wybrany standardowy suit. (Slay the spire)

13. Mojrzesz - Rozdziel jedną kartę na dwie jej identyczne kopie z połową swojego score (Pięcioksiąg Mojrzesza - Tora)

14. Transcendent Embryo - Złącz wybraną ilość kart w NiEOp&n0WaN/ ChA05. Ma on taką wartość co suma wszystkich wybranych kart. (Hades II)

15. Nomai Statue - Usuń jedną ze swoich porażek w tej walce. (Outer Wilds)

## Gimicki na walki

Leveli jest jedenaście. Na pewno pierwszy level jest najbardziej plain. Drugi pewnie też będzie bez gimicku, zaczynają się one więc od lvl3.
W jednej walce występuje tylko jeden gimick.

- You can use only one active item per round

- You begin with two cards in hand

- Every second card you draw has it's value inverted

- Everytime you draw a {karo} card you draw another card

- Every card has dampen (-1 do wartośći)

- Every card has elevate (+1 do wartości)

- SET size is lowered by 5

- You can't lose ANY round this duel

- You have to win 3 rounds to win this duel. It lasts 5 rounds
