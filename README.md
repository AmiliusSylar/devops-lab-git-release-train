<p align="center"><img src="assets/banner.svg" alt="Git Flow: The Release Train" width="100%"></p>

| | |
|-|-|
| **Time** | 90 min |
| **Cost** | free |
| **You need** | Git in your Ubuntu environment |

## How this lab works

1. **Fork** this repository to your own GitHub account (button at the top right).
2. Clone **your fork** in your Ubuntu environment (WSL on Windows, your OrbStack machine on Mac).
3. Read the lab below (the same text is in [`LAB.md`](LAB.md)) and follow the mission.
4. Answer the questions in [`SUBMISSION.md`](SUBMISSION.md). Where a question asks for output, paste it in a code block. No screenshots needed.
5. Commit and push. Open the **Actions** tab of your fork (click *I understand my workflows, go ahead and enable them* the first time). The **Lab check** shows what is still missing.
6. When the check is green, **submit the URL of your fork** in the course platform.

> [!NOTE]
> The check only looks at your answers and any files the lab asks you to commit. Your instructor reads your work and may ask you to explain any line.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## 🎬 The situation

<p align="center"><img src="assets/gifs/situation.gif?v=266715fe" width="300" alt="Feature branches merging into develop and a release branch going to main"></p>

```text
DEPARTURES                                                   Clippy 1.1.0
TRAIN              FROM        TO          STATUS
feature/*          develop     develop     keeps arriving (Priya and Tomas)
release/1.1.0      develop     main        you are the driver
hotfix/*           main        main + develop   only if something burns
Rule of the line   : do not lose anyone's work, do not ship anything unfinished
```

Maya, the lead, has handed you the keys: *"This week you ship Clippy 1.1.0. We use Git Flow: `develop` for work in progress, `main` for what customers run, and feature, release and hotfix branches in between. Priya and Tomas keep pushing while you work."* Everything runs on your machine: a local `origin` plays the part of GitHub, and a script plays your teammates.

> [!IMPORTANT]
> **Your mission**
> - Build a feature on its own branch and keep up with a `develop` that keeps moving
> - Cut **release 1.1.0**, tag it, and merge it back
> - Survive a production bug: ship **hotfix 1.1.1** without shipping unfinished work
> - Understand the history you made, not just run the commands

**Time:** 90 min | **Cost:** free | **You need:** Git in your Ubuntu environment

> [!NOTE]
> **New to Git or to the terminal?** Every step below gives you the command, what you should see and what it means. Type the commands yourself and read each output: Git always tells you what it did and often what to do next. Your hashes (the 7-character codes like `acac801`) and dates will differ from the examples; everything else should look the same.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Before you start: the words, and the map

| Word | What it means |
|------|---------------|
| **repository** (repo) | a project folder whose whole history Git remembers |
| **commit** | one saved snapshot, with a message saying what changed and why |
| **branch** | a named line of commits. You can switch between branches |
| **merge** | bring the commits of one branch into another |
| **origin** | the shared copy everybody pushes to (here it plays GitHub) |
| **push / fetch / pull** | send your commits to origin / download others' commits without touching your files / download **and** merge them |
| **tag** | a permanent name on one commit, like `v1.1.0` |

**Git Flow**, the way this team works, is just a set of rules about branches:

```text
main     ●──────────────●─────────────────●        what customers run (only releases and hotfixes land here)
          \            / \               /
develop    ●──●──●────●───●──●──────────●──        work in progress (features land here)
               \    /     \  /
feature/*       ●──●   release/1.1.0
```

Three commands tell you where you are, at any time. Use them often:

```bash
pwd                               # which folder am I in?
git status                        # which branch, and what changed?
git log --oneline --graph --all   # the whole map, newest commit first
```

**Two terminals.** You work in two folders: **terminal A** in this lab repository (for the helper scripts), **terminal B** in the team repository that `setup.sh` creates. Open a second tab now (Windows Terminal `Ctrl+Shift+T`, Mac Terminal `Cmd+T`, then go into your Ubuntu environment as usual).

**Set your name once**, if you never did (Git writes it into every commit):

```bash
git config --global user.name "Your Name"
git config --global user.email you@example.com
```

> [!TIP]
> Every `git commit` and `git merge` below has `-m "message"`. Without it, Git opens a text editor for the message. If you ever land in a strange full-screen editor: in **nano** press `Ctrl+O`, `Enter`, `Ctrl+X`; in **vim** (the screen shows `~` on the left) press `Esc`, type `:wq` and press `Enter`.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Part 0 - Set the scene

In **terminal A**, go into your clone of this lab and build the team's world:

```bash
cd devops-lab-git-release-train
./setup.sh
```

It ends with:

```text
Ready. Your working copy is: /home/you/git-lab/clippy   (origin is /home/you/git-lab/origin.git)
```

In **terminal B**, go to the team's working copy. **Do all Git work in terminal B.**

```bash
cd ~/git-lab/clippy
pwd
```

`~` is your home folder, so `pwd` prints something like `/home/you/git-lab/clippy`.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Part 1 - Recon: read the history before you touch it

<p align="center"><img src="assets/gifs/recon.gif?v=eb539200" width="640" alt="Terminal recording: the branches and the short history of the Clippy repository before the release"></p>

In terminal B:

**Step 1. The map.**

```bash
git log --oneline --graph --all --decorate
```

You should see three commits. The names in brackets are branches and tags pointing at a commit:

```text
* acac801 (origin/develop, develop) Document how to run Clippy
* 1d3c370 Add /stats endpoint
* 815a5ae (HEAD -> main, tag: v1.0.0, origin/main, origin/HEAD) Initial Clippy service
```

`HEAD -> main` means "you are on `main`". Who wrote what?

```bash
git shortlog -sn --all
```

**Step 2. Branches and tags.**

```bash
git branch -a      # -a also shows the branches on origin (remotes/origin/...)
git tag -n         # tags with their message
```

Which branch is the "customers run this" branch, which is the "work in progress" one?

**Step 3. The version.** `cat VERSION` prints the version `main` says it is.

**Step 4. What is on develop but not yet on main?**

```bash
git log main..develop --oneline
```

`main..develop` means "commits in `develop` that `main` does not have". You should see two: `Document how to run Clippy` and `Add /stats endpoint`.

> [!NOTE]
> **Think** Why does Git Flow keep two long-lived branches instead of one? What does `main` promise to everybody?

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Part 2 - A feature, while the world moves

**Step 1. Create the feature branch from `develop`.**

```bash
git switch -c feature/qr-codes develop
git status
```

`switch -c NAME develop` creates a new branch called NAME, starting from `develop`, and moves you onto it. You should see `Switched to a new branch 'feature/qr-codes'` and `On branch feature/qr-codes`.

**Step 2. Two commits.** Create a file `qr.py` with a tiny function. You can use your editor, or this command (`printf` writes the text into the file):

```bash
printf 'def qr(code):\n    return code\n' > qr.py
git add qr.py
git commit -m "Add QR code helper"
```

`git add` chooses what goes into the next commit; `git commit` saves it. Now a second commit (`>>` adds a line at the end of the file; `-a` adds every changed file that Git already knows):

```bash
echo "# Returns the text to encode in a QR code" >> qr.py
git commit -am "Document QR helper"
```

**Step 3. Push the branch to origin**, and link it (`-u`) so later a plain `git push` knows where to go:

```bash
git push -u origin feature/qr-codes
```

**Step 4. Your teammate acts.** In **terminal A**:

```bash
./teammate.sh feature
```

It prints `Priya just merged 'Add rate limiting' into develop.`

> [!NOTE]
> **Predict** Priya just changed `develop` on the remote. You have not pulled. What does `git status` say? What does `git log --oneline --graph --all` look like after `git fetch`? Write down your prediction, then look.

Back in **terminal B**:

```bash
git status
git fetch
git log --oneline --graph --all
```

`git status` still says `up to date`: Git only knows what it last downloaded. After `git fetch` the map shows the fork in the road, your two commits on one side and Priya's on the other:

```text
* 195db94 Document QR helper
* 357e21a Add QR code helper
| * e6aa7cf Add rate limiting
|/
* acac801 Document how to run Clippy
```

**Step 5. Bring your branch up to date.** There are two ways. Pick one and be ready to say why:

- **Rebase** replays your two commits on top of Priya's: a straight line, but your commits get new hashes. `git rebase origin/develop`
- **Merge** keeps both lines and joins them with a merge commit: honest history, a little noisier. `git merge origin/develop -m "Merge develop into feature/qr-codes"`

Run `git log --oneline --graph --all` again and compare.

**Step 6. Push again.** If you merged, `git push` just works. If you rebased, try `git push` and read the answer:

```text
 ! [rejected]        feature/qr-codes -> feature/qr-codes (non-fast-forward)
hint: Updates were rejected because the tip of your current branch is behind
```

Your old commits are on origin, your new ones are only here. Push safely with:

```bash
git push --force-with-lease
```

> [!WARNING]
> **Break it** Read what `git push --force` would do compared with `--force-with-lease` (look it up). Imagine Priya had pushed to **your** feature branch an hour ago. What does each command do to her commit?

**Step 7. Merge the feature into `develop`.** `--no-ff` ("no fast-forward") always creates a merge commit, so your feature stays visible as one group:

```bash
git switch develop
git pull
git merge --no-ff feature/qr-codes -m "Merge feature/qr-codes into develop"
git push origin develop
```

> [!TIP]
> **Checkpoint** `git log --oneline --graph develop` shows a merge commit that groups your two commits, and Priya's "Add rate limiting" is still there:
>
> ```text
> *   12b5019 (HEAD -> develop, origin/develop) Merge feature/qr-codes into develop
> |\
> | * 8694fcd Document QR helper
> | * 70fe2c5 Add QR code helper
> |/
> * e6aa7cf Add rate limiting
> ```

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Part 3 - The release train: 1.1.0

On a release branch you only polish (version number, changelog), never add features.

**Step 1. Cut the release branch and bump the version.**

```bash
git switch -c release/1.1.0 develop
echo 1.1.0 > VERSION
git commit -am "Bump version to 1.1.0"
```

**Step 2. Ship it to `main`.**

```bash
git switch main
git merge --no-ff release/1.1.0 -m "Release 1.1.0"
```

**Step 3. Tag it** with an **annotated** tag (`-a`): it stores who tagged, when, and a message.

```bash
git tag -a v1.1.0 -m "Release 1.1.0"
git show v1.1.0
git show v1.0.0
```

`git show v1.1.0` starts with `tag v1.1.0`, `Tagger: ...`, the date and the message, then the commit. Compare with `v1.0.0`. What extra information does an annotated tag carry?

**Step 4. Bring the release back into `develop`** (otherwise `develop` would still say version 1.0.0), then push everything:

```bash
git switch develop
git merge --no-ff release/1.1.0 -m "Merge release/1.1.0 back into develop"
git push origin main develop --tags
```

> [!NOTE]
> **Think** Why `--no-ff` for the release? What would `git log main` look like with a fast-forward instead?

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Part 4 - Saturday, 07:12: the incident

In **terminal A**:

```bash
./teammate.sh bug
```

It prints the incident report and also has Tomas push an unfinished experiment into `develop`. In **terminal B**, look at it:

```bash
git fetch
git log --oneline origin/develop
```

The newest line is `WIP: premium plans experiment`: unfinished work, now on `develop`.

> [!NOTE]
> **Predict** You need a fix in production **now**. Which branch do you start the fix from: `main` or `develop`? What goes wrong if you pick the other one?

**Step 1. Start the hotfix from `main`** (what customers run, without Tomas's experiment):

```bash
git switch -c hotfix/1.1.1 main
```

**Step 2. Fix the bug.** Open `app.py` in your editor. `healthz()` always answers `"ok"`. Make it depend on a check, and add that check as a new function **at the end of the file**:

- in `healthz()`, change `"ok"` to `"ok" if storage_ok() else "degraded"`
- at the very end of `app.py`, add:

```python
def storage_ok():
    return True
```

Then bump the version and commit:

```bash
echo 1.1.1 > VERSION
git commit -am "Fix /healthz always reporting ok"
```

**Step 3. Ship the hotfix to `main` and tag it.**

```bash
git switch main
git merge --no-ff hotfix/1.1.1 -m "Hotfix 1.1.1"
git tag -a v1.1.1 -m "Hotfix 1.1.1"
git push origin main --tags
```

**Step 4. Now the step everybody forgets.** Is the fix in `develop`?

```bash
git log develop..main --no-merges --oneline
```

It prints `Fix /healthz always reporting ok`: a commit that `main` has and `develop` does not. If nobody merges it, the next release (made from `develop`) brings the bug back.

**Step 5. Merge the hotfix into `develop` too. Expect a conflict:** Tomas's experiment and your fix both added lines at the end of `app.py`.

```bash
git switch develop
git pull
git merge --no-ff hotfix/1.1.1 -m "Merge hotfix/1.1.1 into develop"
```

You should see:

```text
Auto-merging app.py
CONFLICT (content): Merge conflict in app.py
Automatic merge failed; fix conflicts and then commit the result.
```

Nothing is broken: Git stopped and asks you to decide. Open `app.py`. At the end you see:

```text
<<<<<<< HEAD
# WIP: experimental premium plans, NOT ready
PREMIUM_ENABLED = True
=======
def storage_ok():
    return True
>>>>>>> hotfix/1.1.1
```

Between `<<<<<<< HEAD` and `=======` is what `develop` has (Tomas's lines). Between `=======` and `>>>>>>>` is what your hotfix brings. You want **both**: delete only the three marker lines, keep the four lines of code, save. Then tell Git it is resolved and finish the merge:

```bash
git add app.py
git commit -m "Merge hotfix/1.1.1 into develop"
git push origin develop
git log develop..main --no-merges --oneline
```

The last command now prints nothing: `develop` has every fix that `main` has.

> [!WARNING]
> **Break it** Before you resolve it (or on a second try), explain what each side of the markers is. What would happen if you committed the file with the markers still in it? (Hint: try `python3 app.py` on a file with markers.)

> [!TIP]
> **Stuck?**
>
> | You see | It means | Do this |
> |---------|----------|---------|
> | `fatal: not a git repository` | you are in the wrong folder | `cd ~/git-lab/clippy` (terminal B) |
> | `./teammate.sh: No such file or directory` | you are in the team repo, not the lab repo | use terminal A |
> | `error: Your local changes ... would be overwritten` | you have unsaved work on this branch | `git status`, then commit it (or ask for help before deleting anything) |
> | `fatal: a branch named '...' already exists` | you created it before | `git switch NAME` instead of `git switch -c NAME` |
> | a merge went wrong and you want to start it again | | `git merge --abort` puts everything back as it was before the merge |

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Part 5 - Prove it

<p align="center"><img src="assets/gifs/verify.gif?v=0871a745" width="640" alt="Terminal recording: verify.sh ending with ALL CHECKS PASSED 15 of 15"></p>

In **terminal A**:

```bash
./verify.sh
```

It reads the shared `origin` and checks the shape of the history, not exact commands, so there is more than one correct way to get there. Each line starts with `PASS` or `FAIL` and says what must be true, for example `FAIL  tag v1.1.0 exists and is annotated`. Fix what is red (in terminal B), push, and run it again until it ends with **ALL CHECKS PASSED (15/15)**.

For your submission, also copy the output of `git log --oneline --graph --all` (terminal B): the fork check looks for a graph.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"></p>

## Level up (optional)

- **Undo safely.** On a scratch branch, make a bad commit and compare `git revert` with `git reset --hard`. When is each acceptable on a shared branch?
- **Squash.** Redo the feature as one commit with `git merge --squash`. What do you gain and lose in history?
- **Aliases.** Add a Git alias `lg` for the graph log you have typed ten times.

<!-- teardown:start (generated by labs.py, do not edit) -->
## Tear down (mandatory)

<p align="center"><img src="assets/gifs/teardown.gif?v=f4647b88" width="640" alt="Terminal recording: teardown.sh then verify-teardown.sh ending with TEARDOWN VERIFIED 1 of 1"></p>

Resources left behind cost money, keep doors open and pollute the next lab. Removing what you created is part of the job, so it is part of the submission: **you must prove it is gone**.

Do this **last**, after you have pasted your `verify` output into `SUBMISSION.md` (once you tear down, the lab can no longer be verified).

1. Run `./teardown.sh`. It deletes `~/git-lab` (the fake origin and your working copy).
2. Make sure everything you want to keep is already committed in **this** repository.

Then run the proof:

```bash
./verify-teardown.sh
```

It prints a list of checks and must end with **TEARDOWN VERIFIED**. If it reports leftovers, remove them and run it again. Paste the full output in your submission.
<!-- teardown:end -->

<!-- submission:start (generated by labs.py, do not edit) -->
## 📬 Submission

Answer the questions in `SUBMISSION.md` in **your fork** (paste output in code blocks where asked), push, then submit the **URL of your fork**.

**Questions to answer**

1. Paste `git log --oneline --graph --all` of your finished repo. Point out one merge commit, one tag and the commit where Priya's work arrived while you were working.
2. When Priya pushed to `develop` while your feature was open, what did you do and why (rebase or merge)? What would `git push --force` have done to Priya's work, and why is `--force-with-lease` safer?
3. Why do release and hotfix branches have to be merged back into `develop`? Show what `git log develop..main` printed before and after you did it.
4. Explain the difference between a fast-forward merge and `--no-ff`. When did you want each one?
5. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.
6. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.
<!-- submission:end -->
