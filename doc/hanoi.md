This Bash script implements an interactive, text-based Towers of Hanoi game.

- **Level selection:** Accepts 2–7 disks via a command-line argument; defaults to 4.
- **Game state:** Uses three 8-slot arrays to represent the poles and disk sizes.
- **Rendering:** Clears the screen and draws each pole and disk using ASCII/terminal characters.
- **Movement logic:** Validates source/destination poles and ensures a larger disk is never placed on a smaller one.
- **Pointers:** Track the next occupied or available position on each pole.
- **Game loop:** Prompts the player for moves such as `1 3`, counts valid moves, and declares completion when disks 1 and 2 are empty.

No A.I. was violated during the developing, just for this description!
