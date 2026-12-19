# Game Drop

A website where people post HTML5 games, game links, or games they make in the built-in editor, then play them in the browser.

- `index.html`: the whole site
- `config.js`: your Supabase project URL and publishable key
- `setup.sql`: run once in the Supabase SQL Editor to create the database

## Looking after it

- To remove any game, open Supabase > Table Editor > `games` and delete its row.
  The game's file stays in Storage > `game-files` until you delete it there too.
- People can remove their own games from the browser they posted them from.
- Anyone with the link can post, so check the shelf now and then.
