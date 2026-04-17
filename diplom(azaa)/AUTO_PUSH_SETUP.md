# Auto Push Setup for diplom(azaa)

This folder now includes `auto-push.ps1`.

The script does this:
- checks for git changes every N seconds
- commits new changes with timestamp
- pushes to `origin/<branch>`

## 1) Initialize git (first time only)

Run in `diplom(azaa)`:

```powershell
git init
git config user.name "Your Name"
git config user.email "you@example.com"
```

## 2) Connect your GitHub repository

```powershell
git remote add origin <YOUR_GITHUB_REPO_URL>
```

Example URL formats:
- `https://github.com/<username>/<repo>.git`
- `git@github.com:<username>/<repo>.git`

## 3) First push

```powershell
git add -A
git commit -m "init: thesis source"
git branch -M main
git push -u origin main
```

## 4) Start auto push watcher

```powershell
powershell -ExecutionPolicy Bypass -File .\auto-push.ps1 -Branch main -IntervalSeconds 30
```

## 5) Optional one-time run (no loop)

```powershell
powershell -ExecutionPolicy Bypass -File .\auto-push.ps1 -RunOnce
```

## 6) Stop watcher

Press `Ctrl + C` in the terminal running the script.

## Notes

- If `origin` is missing, the script still commits locally but warns and skips push.
- If branch is not specified, the script uses current branch or `main`.
- Keep this script running in one terminal while you edit files.
