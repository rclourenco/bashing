```markdown
tetris.sh
```

```markdown
Co-pilote just used for this description, nothing else
I don't let A.I. take all the fun
```

# Current description

`tetris.sh` is a work-in-progress terminal Tetris implementation written in Bash.

- Displays a 10×20 playfield using ANSI cursor positioning.
- Contains data for 7 tetromino shapes and 4 rotations.
- Draws the active piece and merged stack using different terminal characters.
- Moves pieces down automatically every 500 ms.
- Supports horizontal movement with `a` and `d`, rotation with `k`, and quit with `q`.
- Detects collisions with the stack and playfield bottom.
- Merges landed pieces into the stack.
- Removes a full row when detected and shifts rows above it downward.
- Cycles through all blocks and rotations after each piece lands.
- Uses raw terminal input and restores terminal settings on exit.

The implementation is incomplete and has debug output and experimental logic, particularly around block scanlines, collision detection, row clearing, and newly added row-combination behavior.
