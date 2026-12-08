# Saved progress

`arena_tracker.db` is a backup of my champion progress (played, top 4 and won counts for each champion).

## Restore on another PC

1. Install Docker Desktop and start it.
2. Clone the repo: `git clone https://github.com/luisaga215/lol_champion_tracker`
3. Optional: copy your `.env` with `RIOT_API_KEY` into the repo folder.
4. Double-click `saved_data\restore_progress.bat`.
   It builds and starts the app, copies `arena_tracker.db` into it and opens http://localhost:3000.

> **Note:** the script **replaces** whatever progress the app already has on that PC. It asks before doing it.

## Update this backup (from the original PC)

```
docker cp lol-arena-tracker:/app/data/arena_tracker.db saved_data\arena_tracker.db
```

Then commit and push.
