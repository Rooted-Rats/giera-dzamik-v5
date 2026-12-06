# **RUN** 

run się składa z 21 “pokoi” na zmianę sklep/walka zaczynając od walki 

### **Słowniczek pojęć** 

- CAP = suma wartości kart na ręce 
- SCORE = pasywki(CAP) 
- MAX CAP = maksymalny cap po przebiciu którego gracz przegrywa (bazowo 11) 
- SET = talia na 1 rundę (bazowo z 11 kart) 

## **Walka** 

## Walka z krupierem do 2 wygranych rund 

##### POCZĄTEK RUNDY: 

losuje ci się n z 20(twoich) kart (n zależne od pasywek, bazowo 11) 

2. wybierasz dowolną (m) liczbę kart z n wył. kart 

3. wybrane karty sie usuwają z tej rundy (zostają w puli 20) 

4. dobierasz (losowo) m kart (do SETA n-m) z całej swojej talii 

5. z SETEM kart grasz rundę

6. dostajesz 1 kartę na rękę 

##### RUNDA: 

kasyno ma score const (temp) = X 

Akcje: HIT: dobierasz z setu kartę 

STAND: zakończ rundę

- jak CAP gracza > MAX CAP PRZEGRYWASZ RUNDĘ 

- jak cap gracza <= MAX CAP i SCORE > X WYGRYWASZ RUNDE 

Jeżeli gracz wygrywa walkę dostaje kasę = 
3 + ⎣ 𝑠𝑢𝑚𝑚𝑎 𝑆𝐶𝑂𝑅𝐸 𝑧𝑎 𝑤𝑠𝑧𝑦𝑡𝑘𝑖𝑒 𝑟𝑢𝑛𝑑𝑦 / 3𝑋 ⎦ 
ALBO
3 + ⎣2 \* 𝑠𝑢𝑚𝑚𝑎 𝑆𝐶𝑂𝑅𝐸 𝑧𝑎 𝑤𝑠𝑧𝑦𝑡𝑘𝑖𝑒 𝑟𝑢𝑛𝑑𝑦 / 3𝑋 ⎦ (jeżeli nie przegrałeś ani jednej rundy)


$$
\text{Kasa} =
\begin{cases}
3 + \left\lfloor \dfrac{2 \cdot \sum \text{SCORE}}{3X} \right\rfloor, & \text{jeżeli nie przegrał ani jednej rundy} \\[8pt]
3 + \left\lfloor \dfrac{\sum \text{SCORE}}{3X} \right\rfloor, & \text{w przeciwnym przypadku}
\end{cases}
$$
*z jakiegos powodu github czasem nie radzi sobie z renderowaniem tego*

Jeżeli gracz przegrywa walkę, run się kończy 

#### **UI WALKI** 

![](UI.png)
## **Sklep** 

W sklepie znajdują się 4 kategorie przedmiotów:

- Karty (do wsadzenia w nasz deck bazowo 20 kart)
- Gamblers Chipy (nasze pasywne bonusy)
- Itemy jednorazowego użytku
- General Upgrade-y

Każdy przedmiot pod sobą ma napisane ile kosztuje. Jak się na jego najedzie to pisze co robi. Po jego zakupie w jego miejsce nic nowego się nie pojawia.
##### Karty:

Po zakupie karty ta wpada do naszego decku, który bazowo ma 20 kart.

##### Gamblers Chipy:

Po zakupie wpadają one do naszych chipów. Ich display poza walką znajduje się na środku górnego paska. Można ich mieć maksymalnie 5. Zanim gracz, który ma pełno chipów może kupić kolejnego musi jakiegoś sprzedać.

##### Itemy jednorazowego użytku:

Po zakupie wpadają do display-a. Display jest w sklepie niewidoczny albo można zrobić wysuwany UI. 

##### General Upgrade-y:

W sklepie znajdują się do wyboru dwa upgarde-y które fundamentalnie wpływają na rozgrywkę. Gracz może kupić tylko jedno. Przykłady:
- Usuń 2 karty z talii
- Twoja talia jednej rundy zwiększa się o +1 lub -1 kartę
- MAX CAP się zwiększa o 1

#### **UI SKLEPU** 

![](ShopUI.png)
