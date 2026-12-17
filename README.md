# SideQuest

One small real-world adventure a day. Pick a vibe (Explore, Create, Connect, Learn, Chill, Bold), get a quest that fits the time of day, do it, log photo proof, earn XP and build your quest journal.

## Features
- Daily quest picked from your vibe and time of day, with no repeats for 3 weeks
- Accept, reroll (1 a day free, 3 with any pack), complete with camera or library photo
- XP with streak and photo bonuses, levels and rank titles, 10 badges
- Quest journal with photos and notes
- StoreKit 2 quest packs: Urban Explorer, Night Owl, Social Courage, Polyglot & Brain, plus an All Packs bundle

Product IDs: `com.mabram12.sidequest.pack.{urban,nightowl,courage,polyglot}` and `com.mabram12.sidequest.allpacks` (non-consumable).

## Sideloading
CI builds an unsigned `.ipa` on every push to `main` and publishes it to the `latest` release. Install it with Sideloadly.
Sideloaded builds can't make purchases, so they include a tester unlock: Profile > gear > tap **Version** 7 times.

## Building locally
```
brew install xcodegen
xcodegen generate
open SideQuest.xcodeproj
```
