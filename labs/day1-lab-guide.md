# DevOps Foundations: Lab Guide

**Covers:** Overview of SDLC · DevOps Process & Culture with CI/CD · Version Control with Git & GitHub

**Before you start**
- You have your own lab VM (Ubuntu 24.04) with Git and VS Code installed.
- You have a personal GitHub account and know its username and password.
- You have a browser, on your laptop or on the lab VM.
- Type each command exactly as shown. Replace anything in `<angle brackets>` with your own value, and leave out the brackets.
- `status-service` is the practice project name used in every lab. **[Placeholder — replace with real lab data: capstone app name]**

## Module 1: Overview of SDLC

### Exercise 1: Map your delivery path
**Objective:**
Draw how one real change reaches production in your team today, and find the slowest hand-over. This is a group discussion. You do not need the lab VM.

**Prerequisites for this exercise:**
- A group of 3–4 people, and a whiteboard or a sheet of paper.

**Steps:**
1. Agree as a group on one real change your team delivered recently, such as a bug fix or a small feature. You are done when everyone can name the change in one sentence.
2. Write each step from "request arrives" to "running in production" in order, on one line across the page. You should have at least five steps.
3. Write next to each step who does it: a person or a team.
4. Label each step with its SDLC phase: Requirements, Design, Development, Testing, Deployment or Maintenance. Every step should now have a phase label.
5. Circle every place where the work passes from one person or team to another. Each circle is a hand-over.
6. Write next to each circle about how long the change waited there, such as "2 days".
7. Mark the one step that is manual and slowest with a star.
8. Choose one person to present your path to the room in 2 minutes.

**Expected Result:**
One line on paper that shows the steps of a real change, with an owner and a phase for each step, circled hand-overs with waiting times, and one starred slowest manual step. Keep the paper. You will use it again in the Module 2 exercise.

**Troubleshooting:**
- The group starts describing how the process should work → Stop and go back to one real change and what actually happened to it.
- The discussion runs past 15 minutes → Skip the waiting times and go straight to the slowest step.

## Module 2: DevOps Process & Culture with CI/CD Explanation

### Exercise 1: Design your team's pipeline on paper
**Objective:**
Turn the delivery path from the Module 1 exercise into a CI/CD pipeline sketch, with tools, two quality gates and a release decision. This is a group discussion. You do not need the lab VM.

**Prerequisites for this exercise:**
- The delivery path your group drew in Module 1, Exercise 1 ("Map your delivery path").
- The same group of 3–4 people.

**Steps:**
1. Write the eight DevOps lifecycle stages across the top of a new sheet: Plan, Code, Build, Test, Release, Deploy, Operate, Monitor.
2. Copy each step of your Module 1 delivery path into the column of the stage it belongs to. Every step should now sit under one stage.
3. Find every manual step on the sheet.
4. Write next to each manual step one course tool that could automate it: Git, Maven, Docker, Kubernetes, Ansible or Jenkins.
5. Draw a gate symbol before the merge into the main code line, and write the rule for passing it. Example: "build passes and one reviewer approved".
6. Draw a gate symbol before production, and write the rule for passing it. Example: "all tests pass".
7. Decide as a group: Continuous Delivery (a person approves each production release) or Continuous Deployment (every passing change goes to production automatically).
8. Write one sentence on the sheet explaining why you chose it.
9. Choose one person to present your pipeline in 2 minutes.

**Expected Result:**
A pipeline sketch with the eight stages across the top, your real steps placed under them, a course tool next to each manual step, two quality gates with written rules, and a Continuous Delivery or Continuous Deployment decision with a one-sentence reason. Keep the sketch. It is used again in the capstone.

**Troubleshooting:**
- The group picks Continuous Deployment because it "sounds more advanced" → Ask what the manual approval protects in your team. Choose based on risk, not on which sounds more modern.
- A step does not fit any stage → Put it under the nearest stage and mark it with a question mark. Raise it during the presentation.

## Module 3: Version Control System — Git & GitHub

### Exercise 1: Lab 3.1: Your first repository
**Objective:**
Create a local Git repository with your identity set, a `.gitignore` file, and four commits whose history you can read. You will also use the staging area to commit only one of two changes.

**Prerequisites for this exercise:**
- None beyond the course prerequisites.

**Steps:**
1. Open a terminal on the lab VM. You will see a prompt that ends in `$`.
2. Run `git --version` to check Git is installed. The output starts with `git version 2`.
3. Run `git config --global user.name "Your Name"`, using your real name. No output means it worked.
4. Run `git config --global user.email "<email on your GitHub account>"`. No output means it worked. Use the same email as your GitHub account, so your commits link to your profile.
5. Run `git config --global init.defaultBranch main`. No output means it worked. This makes new repositories start on a branch called `main`, the same name GitHub uses.
6. Run `git config --list | grep -E 'user|init'` to check your settings. You will see three lines: `user.name=...`, `user.email=...` and `init.defaultbranch=main`.
7. Run `mkdir -p ~/labs/status-service` to create the project folder. No output means it worked.
8. Run `cd ~/labs/status-service` to move into the folder. The prompt now ends in `status-service$`.
9. Run `git init` to turn the folder into a repository. You will see `Initialized empty Git repository in /home/<your-user>/labs/status-service/.git/`.
10. Run `git status`. You will see `On branch main` and `No commits yet`.
11. Run `echo "# status-service" > README.md` to create a README file. No output means it worked.
12. Run `git status`. `README.md` is listed under `Untracked files`. This means Git sees the file but is not tracking it yet.
13. Run `git add README.md` to stage the file. No output means it worked.
14. Run `git status`. `new file: README.md` is now listed under `Changes to be committed`.
15. Run `git commit -m "Add README"`. You will see a line with `(root-commit)` and `Add README`, then `1 file changed`.
16. Run `printf 'target/\n*.log\n.vscode/\n' > .gitignore` to create the ignore file. No output means it worked. It tells Git never to track Maven build output, log files or VS Code settings.
17. Run `printf 'service:\n  name: status-service\n  timeout: 30\n' > app-config.yml` to create a configuration file. No output means it worked.
18. Run `git add .gitignore` to stage only the ignore file. No output means it worked.
19. Run `git commit -m "Ignore build output and logs"`. You will see `1 file changed`.
20. Run `git add app-config.yml` to stage the configuration file. No output means it worked.
21. Run `git commit -m "Add service configuration"`. You will see `1 file changed`.
22. Run `echo "Shows the status of open orders." >> README.md` to add a line to the README. No output means it worked.
23. Run `echo "debug run" > run.log` to create a log file. No output means it worked.
24. Run `git status`. `README.md` is listed as `modified`. `run.log` is not listed at all, because `.gitignore` hides it.
25. Run `git diff` to see the unstaged change. You will see the new README line with a `+` in front of it.
26. Run `git add README.md` to stage only the README change. No output means it worked.
27. Run `git diff --staged` to see exactly what will be committed. You will see the same `+` line.
28. Run `git commit -m "Describe the service in README"`. You will see `1 file changed`.
29. Run `git log --oneline` to read your history. You will see four lines, newest first, each starting with a short commit ID.
30. Run `git show HEAD` to look at the latest commit. You will see your name and email, the date, the message and the change to `README.md`. Press `q` to leave the view if it does not return to the prompt.

**Expected Result:**
`git log --oneline` shows four commits: "Describe the service in README", "Add service configuration", "Ignore build output and logs" and "Add README". `git status` never lists `run.log`. `git config --list` shows your name, your GitHub email and `init.defaultbranch=main`.

**Troubleshooting:**
- `git commit` says `nothing added to commit` → You skipped `git add`. Run `git add <file>`, then commit again.
- You typed `git commit` without `-m` and an editor opened → In nano, type a message, press Ctrl+O, then Enter, then Ctrl+X. Next time add `-m "message"`.
- `git commit` says `Please tell me who you are` → Steps 3 and 4 were skipped or mistyped. Run them again.
- `git status` says `fatal: not a git repository` → You are in the wrong folder. Run `cd ~/labs/status-service`.
- Your email is not the one on your GitHub account → Run step 4 again with the right email. Commits you already made keep the old email, which is fine for this lab.

### Exercise 2: Lab 3.2: Branch, merge, resolve a conflict, tag
**Objective:**
Create a feature branch and merge it with a fast-forward, cause a merge conflict on purpose and resolve it by hand, then tag the result as release `v1.0`.

**Prerequisites for this exercise:**
- The `~/labs/status-service` repository from Lab 3.1, with its four commits.

**Steps:**
1. Run `cd ~/labs/status-service` to move into your repository. The prompt ends in `status-service$`.
2. Run `git status`. You will see `On branch main` and `nothing to commit, working tree clean`. If not, finish Lab 3.1 first.
3. Run `git switch -c feature/health-check` to create a branch and move to it. You will see `Switched to a new branch 'feature/health-check'`.
4. Run `printf '  health_path: /health\n' >> app-config.yml` to add a line. No output means it worked.
5. Run `git commit -am "Add health check path"`. You will see `1 file changed, 1 insertion(+)`. The `-a` option stages changes to files Git already tracks.
6. Run `git switch main` to go back to `main`. You will see `Switched to branch 'main'`.
7. Run `git merge feature/health-check`. The output includes the word `Fast-forward`. Git only moved the `main` pointer forward, because `main` had no new commits.
8. Run `git branch -d feature/health-check` to delete the merged branch. You will see `Deleted branch feature/health-check`.
9. Run `git switch -c feature/longer-timeout` to start a second branch. You will see `Switched to a new branch 'feature/longer-timeout'`.
10. Run `sed -i 's/timeout: 30/timeout: 60/' app-config.yml` to change the timeout to 60. No output means it worked.
11. Run `git commit -am "Increase timeout to 60"`. You will see `1 file changed`.
12. Run `git switch main`. You will see `Switched to branch 'main'`.
13. Run `sed -i 's/timeout: 30/timeout: 45/' app-config.yml` to change the same line to 45 on `main`. No output means it worked.
14. Run `git commit -am "Set timeout to 45"`. You will see `1 file changed`. Both branches have now changed the same line in different ways.
15. Run `git merge feature/longer-timeout`. You will see `CONFLICT (content): Merge conflict in app-config.yml` and `Automatic merge failed`. This is expected.
16. Run `git status`. You will see `both modified: app-config.yml`.
17. Run `cat app-config.yml`. You will see `<<<<<<< HEAD`, then `timeout: 45`, then `=======`, then `timeout: 60`, then `>>>>>>> feature/longer-timeout`.
18. Run `code app-config.yml` to open the file in VS Code. The file opens with the conflict highlighted.
19. Edit the file so the timeout line reads `  timeout: 60`, with two spaces in front, and delete the three marker lines (`<<<<<<<`, `=======` and `>>>>>>>`). Resolve it by typing, not with the VS Code buttons, the first time.
20. Save the file with Ctrl+S. The dot on the editor tab disappears.
21. Run `grep -n '<<<<<<<' app-config.yml` in the terminal to check no markers are left. No output means the file is clean.
22. Run `git add app-config.yml` to mark the conflict as resolved. No output means it worked.
23. Run `git commit -m "Merge longer timeout"`. You will see a line with `Merge longer timeout`.
24. Run `git log --oneline --graph --all` to see the history. You will see two lines of commits joining at your merge commit.
25. Run `git tag -a v1.0 -m "First release"` to tag this commit as a release. No output means it worked.
26. Run `git tag` to list tags. You will see `v1.0`.
27. Run `git show v1.0` to view the tag. You will see `tag v1.0`, your name, the message `First release` and the merge commit. Press `q` if the view does not return to the prompt.

**Expected Result:**
`git log --oneline --graph --all` shows the two branches joining at a merge commit, which has two parents. `app-config.yml` contains `timeout: 60` and no conflict markers. `git tag` lists `v1.0`.

**Troubleshooting:**
- You committed with conflict markers still in the file → Edit the file again, remove the markers, then run `git commit -am "Remove conflict markers"`.
- `git switch` says `Your local changes would be overwritten` → Commit your changes first, then switch.
- `git branch -d` says the branch is `not fully merged` → Git is protecting unmerged work. Check that step 7 printed `Fast-forward` before deleting.
- `code` says `command not found` → Open the file with `nano app-config.yml` instead. Save with Ctrl+O, Enter, then Ctrl+X.
- Step 15 merged with no conflict → Steps 10 or 13 did not change the line. Run `cat app-config.yml` on each branch to check, and redo the missing `sed` command.

### Exercise 3: Lab 3.3: GitHub — push, clone, pull and a pull request
**Objective:**
Put your repository on GitHub, review and merge a pull request from your partner, open one on your partner's repository, and pull the merged result back to your machine.

**Prerequisites for this exercise:**
- The `~/labs/status-service` repository from Lab 3.2, with the `v1.0` tag.
- A partner from the room. You each own one repository and contribute to the other's.
- github.com opens in your browser, and you are signed in.

**Steps:**
1. Agree with your partner who is Partner A and who is Partner B, and write down your partner's GitHub username.
2. On github.com, click **+** in the upper-right corner, then click **New repository**. The "Create a new repository" page opens.
3. Type `status-service` as the repository name. A green check appears if the name is free.
4. Choose **Public** visibility. This repository holds only practice files. Never put company code in it.
5. Leave the README, .gitignore and license options off. The repository must start empty, or your first push is rejected.
6. Click **Create repository**. A setup page opens and shows the repository's HTTPS address, ending in `/status-service.git`.
7. Click your profile picture in the upper-right corner, then click **Settings**. Your profile settings open.
8. Click **Developer settings** at the bottom of the left sidebar.
9. Under **Personal access tokens**, click **Tokens (classic)**. **[Verified current: a classic token is used, not a fine-grained one. GitHub lists contributing to a repository where you are a collaborator as not yet supported by fine-grained tokens, and step 38 pushes to your partner's repository.]**
10. Click **Generate new token**, then click **Generate new token (classic)**. If GitHub asks for your password or a 2FA code, enter it.
11. Type `devops-lab` in the **Note** field.
12. Choose `7 days` under **Expiration**.
13. Tick the **repo** scope checkbox. Its sub-items are ticked with it.
14. Click **Generate token** at the bottom of the page. A new token appears at the top of the page.
15. Copy the token and keep it somewhere private, such as a password manager. GitHub will not show it again after you leave the page. Never paste it into a file in the repository.
16. In the VM terminal, run `cd ~/labs/status-service`. The prompt ends in `status-service$`.
17. Run `git remote add origin https://github.com/<your-username>/status-service.git` to connect your repository to GitHub. No output means it worked.
18. Run `git remote -v`. You will see two lines for `origin`, one ending in `(fetch)` and one in `(push)`.
19. Optional: run `git config --global credential.helper 'cache --timeout=3600'` so Git remembers your token for one hour. Without this you type it at every push.
20. Run `git push -u origin main`. Git asks `Username for 'https://github.com':`.
21. Type your GitHub username and press Enter. Git asks for a password.
22. Paste your token and press Enter. Nothing appears on screen while you paste, which is normal. The output ends with `branch 'main' set up to track 'origin/main'`.
23. Run `git push origin --tags`. You will see `* [new tag] v1.0 -> v1.0`.
24. Refresh your repository page on github.com. You will see `README.md`, `app-config.yml`, `.gitignore`, your commits and the `v1.0` tag.
25. On your repository page, click the **Settings** tab. If you cannot see it, open the **...** menu and click **Settings**.
26. In the left sidebar, under **Access**, click **Collaborators**. GitHub may ask for your password or a 2FA code.
27. Click **Add people**. A search box opens.
28. Type your partner's GitHub username and click their name in the results.
29. Click the button **Add <partner> to status-service**. Your partner appears in the list with a pending invitation.
30. Open the invitation your partner sent you, from your email or your github.com notifications, and accept it. You now have collaborator access to your partner's repository.
31. In the terminal, run `cd ~/labs`. The prompt ends in `labs$`.
32. Run `git clone https://github.com/<partner-username>/status-service.git partner-repo`. You will see `Cloning into 'partner-repo'...`.
33. Run `cd partner-repo`. The prompt ends in `partner-repo$`.
34. Run `git log --oneline -3`. You will see your partner's latest commits, not yours.
35. Run `git switch -c feature/add-owner`. You will see `Switched to a new branch 'feature/add-owner'`.
36. Run `printf '  owner: <your name>\n' >> app-config.yml` to add yourself as the service owner. No output means it worked.
37. Run `git commit -am "Add service owner"`. You will see `1 file changed, 1 insertion(+)`.
38. Run `git push -u origin feature/add-owner`. If Git asks, enter your own username and token. You will see `* [new branch] feature/add-owner -> feature/add-owner`.
39. Open your partner's repository in the browser: `https://github.com/<partner-username>/status-service`. A yellow banner mentions your recent push to `feature/add-owner`.
40. Click **Compare & pull request** in the banner. The "Open a pull request" page appears.
41. Check that the base branch is `main` and the compare branch is `feature/add-owner`. You will see one commit, "Add service owner".
42. Type one sentence in the description box explaining the change.
43. Click **Create pull request**. The pull request page opens with an **Open** label.
44. Wait until your partner has also opened a pull request on your repository. Then open your own repository and click the **Pull requests** tab. Your partner's pull request is listed.
45. Click your partner's pull request to open it.
46. Click the **Files changed** tab. You will see the new `owner:` line in green.
47. Hover over the `owner:` line and click the blue comment icon that appears. A comment box opens under the line.
48. Type a short comment, such as "Looks good", and click **Start a review**. The comment shows as "Pending".
49. Click **Review changes** above the changed code. A small review panel opens.
50. Select **Approve**.
51. Click **Submit review**. The pull request now shows that you approved the changes.
52. Click the **Conversation** tab and scroll to the bottom.
53. Click **Merge pull request**. A confirmation box appears.
54. Click **Confirm merge**. The pull request label changes from **Open** to **Merged**.
55. Click **Delete branch**. The `feature/add-owner` branch is removed from your repository.
56. In the terminal, run `cd ~/labs/status-service`. The prompt ends in `status-service$`.
57. Run `git fetch` to download the new commits. You will see `main -> origin/main`. Your files have not changed yet.
58. Run `git status`. You will see `Your branch is behind 'origin/main' by 2 commits`.
59. Run `git pull` to bring the commits into your branch. You will see `Fast-forward` and `app-config.yml` in the list of changed files.
60. Run `git log --oneline -5`. The top two lines are your partner's merge commit and "Add service owner".
61. Run `cat app-config.yml`. You will see the `owner:` line with your partner's name.

**Expected Result:**
Your GitHub repository shows a merged pull request from your partner, with your approving review. `git log --oneline` on your machine shows your partner's "Add service owner" commit and the merge commit. Your partner's repository shows a merged pull request from you. After the course, delete the token: **Settings** → **Developer settings** → **Tokens (classic)** → **Delete**.

**Troubleshooting:**
- Push fails with an authentication error after you typed your GitHub password → GitHub no longer accepts passwords for Git over HTTPS. Push again and paste the token at the password prompt.
- First push says `rejected` and `fetch first` → The repository was created with a README. Run `git pull --rebase origin main`, then `git push -u origin main`. Or delete the repository and create it again empty.
- Push to your partner's repository returns `403` or `Permission denied` → You have not accepted the invitation yet (step 30), or your token is missing the **repo** scope (step 13).
- `remote origin already exists` → Run `git remote -v` to check the address. If it is wrong, run `git remote set-url origin https://github.com/<your-username>/status-service.git`.
- No **Compare & pull request** banner → Click the **Pull requests** tab, click **New pull request**, then choose `feature/add-owner` as the compare branch.
- `git clone` or `git push` hangs or cannot connect → The network may block github.com. Run `git ls-remote https://github.com/git/git.git HEAD`. If that fails too, tell the trainer.

### Exercise 4: Stretch: Resolve a conflict on GitHub and protect main
**Objective:**
Optional, if you finish early. Resolve a pull request conflict in the GitHub web editor, then protect `main` so nobody can push to it directly.

**Prerequisites for this exercise:**
- Lab 3.3 is complete. You and your partner are collaborators on each other's repositories.
- Your repository is public. **[Verified current: GitHub's plan comparison lists protected branches for private repositories under GitHub Pro, not GitHub Free. Public repositories on GitHub Free can use them.]**

**Steps:**
1. Agree with your partner to work on Partner A's repository for this whole exercise.
2. Each partner runs `git pull` in their local copy of Partner A's repository, so both start from the same commit. You will see `Already up to date` or `Fast-forward`.
3. Partner A runs `git switch -c readme-a`. Partner B runs `git switch -c readme-b`. Each sees `Switched to a new branch`.
4. Each partner changes the first line of `README.md` to a different title, such as `# Status Service by A` or `# Status Service by B`, and saves the file.
5. Each partner runs `git commit -am "Change README title"`. Each sees `1 file changed`.
6. Each partner pushes their branch with `git push -u origin <your-branch>`. Each sees `* [new branch]`.
7. Each partner opens a pull request for their branch into `main` on Partner A's repository. Two open pull requests appear in the **Pull requests** tab.
8. Partner A merges Partner B's pull request with **Merge pull request**, then **Confirm merge**. It shows **Merged**.
9. Open Partner A's own pull request. GitHub reports that the branch has conflicts that must be resolved.
10. Click **Resolve conflicts**. The web editor opens with the conflict markers.
11. Edit the title line to the version you both agree on and delete the marker lines.
12. Click **Mark as resolved**, then **Commit merge**. The conflict message disappears and **Merge pull request** is available again.
13. Click **Merge pull request**, then **Confirm merge**. The pull request shows **Merged**.
14. On your own repository, click **Settings**, then **Branches** in the left sidebar.
15. Click **Add classic branch protection rule**.
16. Type `main` in the **Branch name pattern** field.
17. Tick **Require a pull request before merging**.
18. Click **Create** at the bottom of the page. A rule for `main` appears in the list.
19. In your local `status-service` repository, run `git switch main`, then `git pull`, so you are up to date.
20. Run `echo "direct push test" >> README.md`, then `git commit -am "Direct push test"`. You will see `1 file changed`.
21. Run `git push origin main`. The push is rejected. The message mentions a protected branch and says changes must be made through a pull request.
22. Run `git reset --hard HEAD~1` to undo the test commit. You will see `HEAD is now at` and the previous commit.

**Expected Result:**
Partner A's repository shows two merged pull requests, one of them resolved in the web editor. Your repository has a protection rule on `main`, and a direct `git push origin main` is rejected.

**Troubleshooting:**
- **Resolve conflicts** is greyed out → The conflict is too complex for the web editor. Resolve it locally instead: switch to your branch, run `git pull origin main`, fix the file, run `git add README.md` and `git commit`, then push.
- The direct push in step 21 is accepted → Check that the rule's pattern is exactly `main`. As the repository owner you may also be allowed to bypass rules unless the rule says otherwise. Ask your partner to try the push instead.
- Branch protection options are missing → The repository is private. Change it to public, or skip steps 14–22.
