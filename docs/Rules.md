## RUN

A run is based on 21 levels alternating between duels and shops

## GLOSSARY

- HAND VALUE = sum of values of cards in hand

- MAX CAP = maximum limit of HAND VALUE - 11 by default. If a player exceeds it before STAND, they lose the round

- SCORE = total value including gains from lucky chips etc. with the base being the HAND VALUE.

- SET = a pool of cards from the deck chosen for one round (base of 11 cards)

- DECK = each card a player has. At the beginning it consists of 20 basic cards.

- THROW OUT = discard a card, it will not be used again this turn

## DUEL

## Duel with a Croupier - Best-of-three Rounds Match

ROUND SETUP:

- 1. Choose your SET. It is created by adding 11 random cards from the player's deck from which each can be rerolled once.

- 2. Begin the round by drawing one card from your SET.

GOAL: Casino has a score - X depending on the level. A player needs to beat that score in order to win the round.

ACTIONS: 

- HIT: Draw a card from SET

- STAND: End the round

ROUND SUMMARY:

1. If the player STANDS while having exceded the MAX CAP they lose.
2. If not then a SCORE is calculated based on HAND VALUE and chips.
3. When a player has higher SCORE than the Croupier, they win. Otherwise, they lose the round.

DUEL SUMMARY:

- For winning a DUEL a player receives -> 3 + ⎣ summed 𝑆𝐶𝑂𝑅𝐸 for all rounds / 3𝑋 ⎦  Gold

- For winning a DUEL without losing a ROUND -> 3 + ⎣2 * summed 𝑆𝐶𝑂𝑅𝐸 for all rounds / 3𝑋 ⎦  Gold

- If a player loses a DUEL, the run is ended in a loss.

DUEL UI

![[UI.png|442]]

## SHOP

The shop presents four categories of purchasable items

- Cards

- Lucky Chips

- One Time Use Items

- General Upgrades

Each item has a separate price with a description of their functionality. After purchasing an item the shop is not restocked

Special Cards: After purchasing a card it is added to the DECK

Lucky Chips: After purchasing they are added to the player's chip collection. They are displayed at the top of a screen outside of a DUEL. There is a maximum of 5 chips a player can have. If a player has 5 chips they need to sell one before purchasing another.

One Time Use Items: After purchase they are added to player's items

General Upgrades: There are two upgrades available in one shop. They provide a fundamental change to the gameplay. A player can only buy one of them.

Examples of General Upgrades:
- Remove two cards from the DECK

- A player's SET size is increased/decreased by 1

- MAX CAP is increased by 1


SHOP UI

![[ShopUI.png|440]]

## LUCKY CHIPS

- 1. Small lucky chip: For each card with a value of 1 or 2, gain 3 SCORE 

- 2. Big lucky chip: For each card with a value of 4 or 5, gain 2 SCORE 

- 3. Triforce lucky chip: If a player has two or more cards with value 3, gain 3 SCORE for each one  (ZELDA)

- 4. Red lucky chip: For each card with a suit of hearts or diamonds, gain 3 SCORE

- 5. Black lucky chip: For each card with a suit of spades or clubs, gain 2 SCORE

- 6. Pride lucky chip: If each suit is in your hand, multiply SCORE by 4

- 7. Bing Bong lucky chip: A player can check if the next card drawn will exceed MAX CAP (PEAK)

- 8. Companion lucky chip: Multiply SCORE by 5. It is removed after one DUEL (PORTAL)

- 9. Gamblers lucky chip: Transforms into a random chip (missing reference)

- 10. Minä lucky chip: Swap additive and multiplicative modifiers of other chips (NOITA)

- 11. Keke lucky chip: Each chip affecting suits now affects all cards (BABA IS YOU) 

- 12. Unusual lucky chip: For each special card in the hand, gain 1 SCORE ##!!CHANGEDINGAME!!##

- 13. Robot lucky chip: If you match the HAND VALUE with MAX CAP, gain +5 SCORE (dicy dungeons)

- 14. The one chip: Multiply SCORE by the amount of cards with value 1 (does nothing if none are present) (LOTR)

- 15. Lucky cat chip: If the hand contains two pairs, multiply SCORE by 2. A pair consists of two cards with the same values (clover pit)

- 16. Placeholder lucky chip: Aces now have a value of 6

- 17. Cabbage lucky chip: For each elemental card, gain +2 SCORE (ATLA)

- 18. Absolute lucky chip: All card values are converted to positive values (absolute)

- 19. Oceans lucky chip: If there exactly are 11 cards in hand, multiply SCORE by 11 (Ocean 11)

- 20. Broken lucky chip: All non-integer cards have their value multiplied by 3

- 21. Royal promise lucky chip: If you have at least three cards in one suit, multiply SCORE by 2 (Root)

- 22. Prismatic Shard lucky chip: For each card played, a global score multiplier of +0.25 is added (stardew valley)

- 23. Flurry of Knives lucky chip: For each card in hand, a global score multiplier of +0.1 is added

- 24. Growing lucky chip: For each card with a value of 1 or 2, gain 3 SCORE

- 25. Greedy lucky chip: For every three cards in your hand, gain 1 Gold

- 26. Chunky lucky chip: Gain SCORE equal to the value of the card with the highest value from your hand / Value of the card with the highest value is doubled

- 27. Powerful lucky chip: Gain SCORE equal to twice the value of the card with the highest value from your SET

- 28. Millionaire lucky chip: Select a card in your hand. Gain Gold equal to the card's value -1

## SPECIAL CARDS

- UNO +2 cards: This counts as 2 diamond. When drawn, draw one card from the most common suit in SET (uno)

- Water card : Swap 2 cards from hand (wartość 1) (avatar last airbender)

- Earth card : Decrease two chosen card values in your hand by 1 (avatar last airbender)

- Fire card : THROW OUT two cards from hand (wartość 1) (avatar last airbender)

- Air card : Increase two chosen card values in your hand by 1 (avatar last airbender)

- basic cards : 6 7 8 (normal)

- basic cards : -ace -2 -3 -4 -5 (antimatter)

- basic cards :½ ⅓ ¼ (normal)

- Jimbo: A random chip is triggered twice this round (wartość 0) (balatro)

- The Moon -> 18 : Decreases its value by 4 for each heart in DECK (tarrot)

- The Devil-> -15 : Increases its value by 4 for each diamond in DECK (tarrot)

- Bird Card -> 2 : Counts as every suit (Root)

- Scrape -> 2: Draw three cards, THROW OUT any of them that have a value above 1 (slay the spire) 

- Pie: has a value of π + e

- Pi: has a value of π

## ONE TIME USE ITEMS

1. Golden YAP-ple - Increase MAX CAP by 2 this round  (minecraft)

2. Queen of Spades - Decrease HAND VALUE by 2 this round **!!NIE RYSOWAĆ!!**

3. King of Hearts - THROW OUT a chosen card from hand (shrug) **!!NIE RYSOWAĆ!!**

4. One in a bottle - Draw a random card with a value 1 (Inscryption)

5. Sokka's spreadsheet - Draw a chosen card from SET (ATLA)

6. Scrying Eye - View the next three cards from SET and THROW OUT any of them. (slay the spire)

7. Gambler's brew - Choose up to three cards. THROW OUT them and draw the same amount (slay the spire)

8. The Roots - Select any amount of cards from your hand. Take a square root of their values. (Peak)

9. Taxes - Decrease each card's value by -0.2 (turnip boy commits tax evasion)

10. Alter the Future - Add 5 random cards from deck to SET (Exploding Kittens)

11. Neuralyzer - THROW OUT 5 random cards from SET (Men In Black)

12. Kaleidoscope - Select any amount of cards from your hand. Change their suit to a chosen suit. (Slay the spire)

13. Moses - Split two cards into two identical cards with half the value (Pięcioksiąg Mojżesza [Tora])

14. Transcendent Embryo - Merge any amount of cards into pR1m0rdI&l cHa0s. It has the value of the sum of all selected cards. (Hades II)

15. Nomai Statue - Revert one of your loses this DUEL. (Outer Wilds)


## DUEL GIMMICKS

There are 11 levels. The gimmicks are introduced from level 3.
In each duel there is only one gimmick.

- You can use only one active item per round

- You begin with two cards in hand

- Every second card you draw has it's value inverted

- Everytime you draw a diamond card you draw another card

- Every card has -1 value

- Every card has +1 value

- SET size is lowered by 5

- You can't lose ANY round this duel

- You have to win 3 rounds to win this duel. It lasts 5 rounds

- Everytime you draw a club card increase GOAL by 3

- One of the poker chips will randomly not trigger each round

- All special cards have their base value set to 0

- You can't choose your set this DUEL

- Immidietly after you STAND one of your cards in hand will be randomly THROWN OUT

- Immidietly after you STAND your chips will be schuflled randomly.
