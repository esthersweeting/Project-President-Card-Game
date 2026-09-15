# President

A graphical implementation of the card game President, developed as a follow-up to my first Solitaire project.

## Overview

President is a turn-based card game where players attempt to get rid of all the cards in their hand.

I built this project after Solitaire, with more thought given to the design of the game, the structure of the code and the overall user experience. It was still an early project and was created around two years ago, but it represents an important step in my development because I was starting to think about how a larger program should be broken into different components.

The game supports both human and computer-controlled players, with the program managing turns, card selection, valid plays, passing and scoring.

## Features

* Configurable number of players
* Human players
* Computer-controlled players
* Player name setup
* Automatic deck creation
* Deck shuffling
* Card dealing
* Automatic hand sorting
* Turn management
* Card selection
* Legal move validation
* Passing
* Multiple rounds
* Player finishing order
* Scoring
* Configurable game rules
* In-game "How To Play" guide

## Technologies

* **Godot Engine**
* **GDScript**
* Godot 2D scenes and UI
* Event/signal-driven interactions
* Object-oriented-style class organisation

## Architecture

I made a more deliberate effort to split the application into different components compared with my earlier Solitaire project.

Some of the main components include:

* `Game/Game.gd` — coordinates game state, turns, validation, scoring and rounds.
* `Deck/Deck.gd` — creates, shuffles and distributes the deck.
* `Card/Card.gd` — represents an individual playing card.
* `Player/Player.gd` — stores player information such as name, score and hand.
* `Constructors/` — creates card and player objects.
* `PlaySpace/PlaySpace.gd` — represents areas where cards can be played.
* `HowToPlay/HowToPlay.gd` — provides an in-game explanation of the rules.

## Game Logic

One of the main challenges was representing the rules of President as program logic.

When a player attempts to make a move, the program needs to consider things such as:

* How many cards are being played.
* Whether the selected cards have the same value.
* Whether the play is strong enough to beat the previous play.
* Whether the number of cards matches the previous play.
* Whether special rules apply.
* Whether the player has passed.
* Whether a new sequence needs to be started.

The game also manages the transition between turns and rounds, meaning that the program has to maintain and update a significant amount of state.

## Algorithms

The project includes an insertion-sort-style algorithm for ordering cards in players' hands.

The deck also contains logic for distributing 52 cards between different numbers of players while keeping the distribution as even as possible.

Computer-controlled players use the same underlying card and player structures as human players, with additional logic for deciding which cards to play.

## What I Learned

This project helped me move from simply making a UI work towards thinking more about the structure of a larger application.

I gained experience with:

* Breaking a program into classes and components.
* Managing mutable game state.
* Designing interactions between objects.
* Implementing non-trivial rules.
* Turn-based state management.
* Sorting and distributing data.
* Working with events/signals.
* Designing behaviour for both human and computer players.
* Considering edge cases in game logic.

## Reflection

This project was created around two years ago, so there are several things I would approach differently today.

In particular, I would separate the game logic from the Godot UI more strongly so that the rules could be tested independently. I would also make the different rules and player strategies more modular instead of having as much behaviour coordinated by the main game script.

Even so, this project represents an important stage in my development. Compared with Solitaire, I was beginning to think more deliberately about software structure and how multiple interacting objects can work together to create a complete application.

