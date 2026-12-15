# Git & GitHub Quick Reference

A one-stop sheet for the course: set up Git, sign in to GitHub, and the commands you use every day. Commands work the same in Git Bash (Windows) and in a Linux terminal unless a section says otherwise.

## 1. Git configuration levels

Git reads settings from three places. The closer level wins: **local** beats **global**, and **global** beats **system**.

| Level | Applies to | Flag | File on Linux | File on Windows |
|---|---|---|---|---|
| System | Every user on the machine | `--system` | `/etc/gitconfig` | `C:\Program Files\Git\etc\gitconfig` |
| Global | You, in every repository | `--global` | `~/.gitconfig` | `C:\Users\<you>\.gitconfig` |
| Local | One repository only | `--local` (default) | `<repo>/.git/config` | `<repo>\.git\config` |

### Global setup (do this once per machine)

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global core.editor "nano"
```

- Use `"code --wait"` as the editor if you prefer VS Code.
- Windows only: `git config --global core.autocrlf true` (Linux and macOS: `input`).
- Use the email of your GitHub account so commits link to your profile.

### Local setup (one repository only)

Run inside the repository folder. It overrides the global value for that repository only, for example a work email on a work project.

```bash
cd my-repo
git config --local user.name "Your Name"
git config --local user.email "you@company.com"
```

### View, change and remove settings

| Task | Command |
|---|---|
| Show every setting and the file it comes from | `git config --list --show-origin` |
| Show global settings only | `git config --global --list` |
| Show this repository's settings only | `git config --local --list` |
| Show the value Git will actually use | `git config user.email` |
| Show which file that value comes from | `git config --show-origin user.email` |
| Remove a setting | `git config --global --unset core.editor` |
| Open the global file in your editor | `git config --global --edit` |

## 2. Everyday Git commands

| Task | Command |
|---|---|
| Create a repository | `git init` |
| Copy a repository from GitHub | `git clone https://github.com/<user>/<repo>.git` |
| See what changed | `git status` |
| Stage a file / all changes | `git add <file>` / `git add .` |
| Save a snapshot | `git commit -m "message"` |
| Show history | `git log --oneline --graph --all` |
| Show unstaged changes | `git diff` |
| Create and switch to a branch | `git switch -c <branch>` |
| Switch branch | `git switch <branch>` |
| Merge a branch into the current one | `git merge <branch>` |
| Delete a merged branch | `git branch -d <branch>` |
| Tag a release | `git tag -a v1.0 -m "First release"` |

## 3. Working with GitHub

| Task | Command |
|---|---|
| Connect a local repository to GitHub | `git remote add origin https://github.com/<user>/<repo>.git` |
| Check the remote | `git remote -v` |
| First push of a branch | `git push -u origin main` |
| Later pushes | `git push` |
| Push tags | `git push --tags` |
| Download changes without merging | `git fetch` |
| Download and merge changes | `git pull` |

GitHub no longer accepts your account password for Git over HTTPS. Sign in with **Git Credential Manager** (sections 4 and 5) or with a **personal access token** (section 6).

## 4. Git Credential Manager (GCM) on Windows

### Install

- GCM comes with **Git for Windows** and is the default credential helper in the installer. Keep that option selected.
- To install Git (with GCM) from PowerShell: `winget install --id Git.Git -e --source winget`

### Check

```bash
git credential-manager --version
git config --show-origin --get-all credential.helper
```

The second command should show `manager`.

### Browser-based login (optional, default on Windows)

1. Optional, to always use the browser: `git config --global credential.gitHubAuthModes browser`
2. Run your first `git push` (or `git clone` of a private repository).
3. A GCM sign-in window opens. Choose to sign in with your browser.
4. Your browser opens GitHub. Sign in if asked, then authorise Git Credential Manager.
5. Return to the terminal. The push completes, and Windows Credential Manager remembers you for next time.

## 5. Git Credential Manager (GCM) on Linux (Ubuntu)

### Install (sudo needed for the package steps)

```bash
sudo apt-get update
sudo apt-get install -y git curl ca-certificates
ARCH=$(dpkg --print-architecture); [ "$ARCH" = "amd64" ] && ARCH=x64
URL=$(curl -s https://api.github.com/repos/git-ecosystem/git-credential-manager/releases/latest \
  | grep -o "https://[^\"]*gcm-linux-${ARCH}-[0-9.]*\.deb" | head -1)
curl -fL -o /tmp/gcm.deb "$URL"
sudo apt-get install -y /tmp/gcm.deb
```

The script always downloads the latest stable release.

### Configure (no sudo: these write to your own settings)

```bash
git-credential-manager configure
git config --global credential.credentialStore cache
git config --global credential.cacheOptions "--timeout 3600"
```

Choose the credential store that fits your machine:

| Machine | Store |
|---|---|
| Server or console-only VM | `cache` (in memory, default 15 minutes) |
| Ubuntu desktop with a keyring | `secretservice` |
| Encrypted files, no desktop (needs `gpg` and `pass`) | `gpg` |

### Login without a desktop: device code (recommended on lab VMs)

1. Set the mode: `git config --global credential.gitHubAuthModes device`
2. Run `git push`. GCM shows a code and the address `https://github.com/login/device`.
3. Open that address in any browser, on any computer, and enter the code.
4. Authorise Git Credential Manager. The push in the terminal completes.

### Browser-based login on an Ubuntu desktop (optional)

1. Use the desktop keyring: `git config --global credential.credentialStore secretservice`
2. Set the mode: `git config --global credential.gitHubAuthModes browser`
3. Run `git push`. Your default browser opens GitHub.
4. Sign in if asked, then authorise Git Credential Manager. The push completes.

Browser login needs a graphical desktop. On a console-only machine, use device code instead.

### Uninstall

```bash
git-credential-manager unconfigure
sudo dpkg -r gcm
```

## 6. Without GCM: personal access token

1. On GitHub, open your profile picture, then **Settings → Developer settings → Personal access tokens → Tokens (classic)**.
2. Choose **Generate new token (classic)**, add a note and an expiry date, tick the **repo** scope, then **Generate token**. Copy it now: GitHub shows it only once.
3. Keep it in memory for an hour: `git config --global credential.helper "cache --timeout=3600"`
4. On `git push`, enter your GitHub username, and paste the token as the password.
5. Delete the token on GitHub when you no longer need it.

## 7. Sign out or switch GitHub account

- Any platform: `printf "protocol=https\nhost=github.com\n\n" | git credential reject`
- Windows: **Control Panel → Credential Manager → Windows Credentials**, then remove the entry that starts with `git:https://github.com`.
- The next `git push` asks you to sign in again.

## 8. Quick troubleshooting

| Symptom | Fix |
|---|---|
| `Password authentication is not supported` | Use GCM or a personal access token, not your password. |
| `Author identity unknown` | Set `user.name` and `user.email` (section 1). |
| Commits show the wrong email | Check `git config --show-origin user.email` and fix that level. |
| Linux: GCM says no credential store is configured | `git config --global credential.credentialStore cache` |
| Browser does not open on Linux | No desktop: use `credential.gitHubAuthModes device`. |
| Push signs in as the wrong account | Sign out (section 7), then push again. |
| `rejected ... fetch first` | Run `git pull`, fix any conflicts, then `git push`. |
| `Permission denied` / `403` | Check you are a collaborator, and the token has the **repo** scope. |
