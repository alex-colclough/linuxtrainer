```
  ██╗     ██╗███╗   ██╗██╗   ██╗██╗  ██╗
  ██║     ██║████╗  ██║██║   ██║╚██╗██╔╝
  ██║     ██║██╔██╗ ██║██║   ██║ ╚███╔╝
  ██║     ██║██║╚██╗██║██║   ██║ ██╔██╗
  ███████╗██║██║ ╚████║╚██████╔╝██╔╝ ██╗
  ╚══════╝╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚═╝  ╚═╝
  ████████╗██████╗  █████╗ ██╗███╗   ██╗███████╗██████╗
  ╚══██╔══╝██╔══██╗██╔══██╗██║████╗  ██║██╔════╝██╔══██╗
     ██║   ██████╔╝███████║██║██╔██╗ ██║█████╗  ██████╔╝
     ██║   ██╔══██╗██╔══██║██║██║╚██╗██║██╔══╝  ██╔══██╗
     ██║   ██║  ██║██║  ██║██║██║ ╚████║███████╗██║  ██║
     ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝
  ```
  > *Master the command line, one challenge at a time.*

  ---

  ## What is Linux Trainer?

  Linux Trainer is an interactive terminal game that teaches you real Linux commands by putting you in realistic scenarios and asking you to solve them. No GUIs, no
  hand-holding — just you, a prompt, and your growing command-line knowledge.

  Whether you're brand new to the terminal or brushing up on forgotten commands, Linux Trainer gives you a fun, structured way to build muscle memory for the tools you'll
   actually use.

  ---

  ## Features

  - **5 progressive levels** covering a wide range of Linux skills
  - **25 scenario-based challenges** — type real commands to solve real problems
  - **Hint system** — get a nudge when you're stuck (costs 3 points)
  - **Scoring with bonuses** — first-try bonuses and streak multipliers reward sharp play
  - **Practice Mode** — drill any individual level as many times as you like
  - **Local high score leaderboard** — compete against yourself (or your teammates)
  - **Rank system** — rise from *Padawan* to *Linux Master* based on your accuracy

  ---

  ## Levels

  | Level | Theme                         | Topics Covered                            |
  |-------|-------------------------------|-------------------------------------------|
  | 1     | Beginner — File Basics        | `ls`, `pwd`, `mkdir`, `cp`, `cat`         |
  | 2     | Novice — Text & Navigation    | `grep`, `wc`, `sort`, `diff`, `head`      |
  | 3     | Intermediate — Permissions & Processes | `chmod`, `chown`, `ps`, `kill`, `crontab` |
  | 4     | Advanced — Networking & System | `ping`, `ip`, `scp`, `df`, `top`         |
  | 5     | Expert — Scripting & Piping   | pipes, redirection, `awk`, `sed`, `find`  |

  ---

  ## Getting Started

  ### Requirements

  - Bash 4.0 or later
  - A Unix-like system (Linux, macOS, WSL)

  ### Installation

  ```bash
  git clone https://github.com/alex-colclough/linuxtrainer.git
  cd linuxtrainer
  chmod +x linuxtrainer.sh
  ./linuxtrainer.sh
  ```

  ---

  ## How to Play

  When you start the game, you'll see a scenario describing a task — your job is to type the Linux command that solves it.

  ```
    SCENARIO:
    You need to see all files and directories in your current
    location, including hidden ones.

    $ _
  ```

  - Type the command and press **Enter** to submit
  - Type **`hint`** to reveal a hint (-3 points)
  - Type **`skip`** to skip the challenge and see the answer

  ### Scoring

  | Event                        | Points         |
  |------------------------------|----------------|
  | Correct answer               | +10            |
  | First-try bonus (no hint)    | +5             |
  | Streak bonus (3+ in a row)   | +streak x 2    |
  | Using a hint                 | -3             |

  ### Ranks

  | Accuracy | Rank          |
  |----------|---------------|
  | 90%+     | Linux Master  |
  | 70–89%   | Power User    |
  | 50–69%   | Getting There |
  | < 50%    | Padawan       |

  ---

  ## Score Storage

  Your scores are saved locally to `~/.linux-trainer-scores`. The in-game leaderboard shows the top 10 scores from that file.

  ---

  ## License

  [MIT](LICENSE)
