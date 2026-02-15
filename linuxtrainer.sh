#!/usr/bin/env bash
# ============================================================================
# Linux Trainer - An interactive command-line game to learn Linux
# ============================================================================

set -euo pipefail

# --- Colors & Formatting ---------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

SCORE_FILE="$HOME/.linux-trainer-scores"

# --- Global State -----------------------------------------------------------
SCORE=0
STREAK=0
BEST_STREAK=0
TOTAL_CORRECT=0
TOTAL_ANSWERED=0
HINTS_USED=0

# --- UI Helpers -------------------------------------------------------------

clear_screen() {
    printf '\033[2J\033[H'
}

print_banner() {
    clear_screen
    echo -e "${CYAN}${BOLD}"
    cat << 'EOF'
    __    _                     ______           _
   / /   (_)___  __  ___  __  /_  __/________ _(_)___  ___  _____
  / /   / / __ \/ / / / |/_/   / / / ___/ __ `/ / __ \/ _ \/ ___/
 / /___/ / / / / /_/ />  <    / / / /  / /_/ / / / / /  __/ /
/_____/_/_/ /_/\__,_/_/|_|   /_/ /_/   \__,_/_/_/ /_/\___/_/
EOF
    echo -e "${RESET}"
    echo -e "${DIM}  Master the command line, one challenge at a time${RESET}"
    echo ""
}

print_separator() {
    echo -e "${DIM}$(printf '%.0s─' {1..60})${RESET}"
}

print_progress_bar() {
    local current=$1
    local total=$2
    local width=30
    local filled=0
    local empty=$width
    if [[ $current -gt 0 ]]; then
        filled=$(( current * width / total ))
        empty=$(( width - filled ))
    fi
    printf "  ${CYAN}["
    for (( p=0; p<filled; p++ )); do printf '█'; done
    for (( p=0; p<empty; p++ )); do printf '░'; done
    printf "]${RESET} %d/%d\n" "$current" "$total"
}

print_score_bar() {
    echo -e "  ${YELLOW}Score: ${BOLD}$SCORE${RESET}  ${GREEN}Streak: ${BOLD}$STREAK${RESET}  ${MAGENTA}Correct: ${TOTAL_CORRECT}/${TOTAL_ANSWERED}${RESET}"
}

wait_for_key() {
    echo ""
    echo -e "  ${DIM}Press Enter to continue...${RESET}"
    read -r
}

# --- Level & Challenge Names ------------------------------------------------

LEVEL_NAMES=(
    "Beginner - File Basics"
    "Novice - Text & Navigation"
    "Intermediate - Permissions & Processes"
    "Advanced - Networking & System"
    "Expert - Scripting & Piping"
)

# --- Challenge Data ---------------------------------------------------------
# Each challenge uses 5 parallel arrays: scenario, hint, pattern, answer, explanation

declare -a C_SCENARIO C_HINT C_PATTERN C_ANSWER C_EXPLAIN

load_challenges() {
    # --- Level 1: Beginner (File Basics) ---
    C_SCENARIO[0]="You need to see all files and directories in your current location, including hidden ones."
    C_HINT[0]="Think about the 'list' command and the flag for 'all'"
    C_PATTERN[0]='^ls\s+-(la|al|a)\b'
    C_ANSWER[0]="ls -a"
    C_EXPLAIN[0]="'ls -a' lists all files including hidden ones (those starting with a dot). Add '-l' for detailed info."

    C_SCENARIO[1]="You're lost in the filesystem. What command shows your current directory path?"
    C_HINT[1]="It 'prints' the 'working directory'"
    C_PATTERN[1]='^pwd(\s|$)'
    C_ANSWER[1]="pwd"
    C_EXPLAIN[1]="'pwd' stands for Print Working Directory. It outputs the absolute path of where you currently are."

    C_SCENARIO[2]="Create a new directory called 'projects' inside your home folder."
    C_HINT[2]="The command to 'make directories' takes a name argument"
    C_PATTERN[2]='^mkdir\s+.*projects'
    C_ANSWER[2]="mkdir projects"
    C_EXPLAIN[2]="'mkdir' creates new directories. Use 'mkdir -p path/to/nested' to create parent directories too."

    C_SCENARIO[3]="Copy the file 'report.txt' to a backup called 'report.txt.bak'."
    C_HINT[3]="The command abbreviates 'copy' to two letters"
    C_PATTERN[3]='^cp\s+report\.txt\s+report\.txt\.bak'
    C_ANSWER[3]="cp report.txt report.txt.bak"
    C_EXPLAIN[3]="'cp' copies files. Use 'cp -r' to copy directories recursively."

    C_SCENARIO[4]="Display the entire contents of a file called 'notes.txt' in the terminal."
    C_HINT[4]="Think of a small animal that's also a command"
    C_PATTERN[4]='^cat\s+notes\.txt'
    C_ANSWER[4]="cat notes.txt"
    C_EXPLAIN[4]="'cat' concatenates and displays file contents. For large files, consider 'less' or 'more' for pagination."

    # --- Level 2: Novice (Text & Navigation) ---
    C_SCENARIO[5]="Search for the word 'error' inside a file called 'server.log'."
    C_HINT[5]="This command's name is short for 'Global Regular Expression Print'"
    C_PATTERN[5]='^grep\s+.*error.*\s+server\.log'
    C_ANSWER[5]="grep 'error' server.log"
    C_EXPLAIN[5]="'grep' searches for text patterns in files. Add '-i' for case-insensitive, '-r' for recursive directory search."

    C_SCENARIO[6]="Count the number of lines in a file called 'data.csv'."
    C_HINT[6]="The command counts 'words' but has a flag for lines"
    C_PATTERN[6]='^wc\s+-l\s+data\.csv'
    C_ANSWER[6]="wc -l data.csv"
    C_EXPLAIN[6]="'wc -l' counts lines. Without flags, 'wc' shows lines, words, and bytes. Use '-w' for words only."

    C_SCENARIO[7]="Sort the contents of 'names.txt' in alphabetical order."
    C_HINT[7]="The command is exactly what it sounds like"
    C_PATTERN[7]='^sort\s+names\.txt'
    C_ANSWER[7]="sort names.txt"
    C_EXPLAIN[7]="'sort' orders lines alphabetically by default. Use '-n' for numeric sort, '-r' for reverse, '-u' for unique."

    C_SCENARIO[8]="Find the differences between 'old.conf' and 'new.conf'."
    C_HINT[8]="The command shows 'differences' between files"
    C_PATTERN[8]='^diff\s+old\.conf\s+new\.conf'
    C_ANSWER[8]="diff old.conf new.conf"
    C_EXPLAIN[8]="'diff' compares files line by line. Lines with '<' are from file 1, '>' from file 2. Use '-u' for unified format."

    C_SCENARIO[9]="Show only the first 20 lines of a large file called 'access.log'."
    C_HINT[9]="The command refers to the top part of something"
    C_PATTERN[9]='^head\s+(-n\s+)?20\s+access\.log'
    C_ANSWER[9]="head -n 20 access.log"
    C_EXPLAIN[9]="'head' shows the beginning of files (default 10 lines). Use '-n N' to specify the count. 'tail' does the opposite."

    # --- Level 3: Intermediate (Permissions & Processes) ---
    C_SCENARIO[10]="Make a script called 'deploy.sh' executable by the owner."
    C_HINT[10]="You need to 'change mode' and add execute permission"
    C_PATTERN[10]='^chmod\s+(u\+x|\+x|7[0-7][0-9])\s+deploy\.sh'
    C_ANSWER[10]="chmod u+x deploy.sh"
    C_EXPLAIN[10]="'chmod' changes file permissions. 'u+x' adds execute for owner. Numeric: 755 = rwxr-xr-x. Use 'ls -l' to check."

    C_SCENARIO[11]="Change the owner of 'website/' directory and all its contents to user 'www-data'."
    C_HINT[11]="You need to 'change ownership' recursively"
    C_PATTERN[11]='^(sudo\s+)?chown\s+-[rR]\s+www-data\s+website\/?'
    C_ANSWER[11]="chown -R www-data website/"
    C_EXPLAIN[11]="'chown' changes file ownership. '-R' applies recursively. Format: 'chown user:group file'. Often needs sudo."

    C_SCENARIO[12]="List all currently running processes with full details."
    C_HINT[12]="This command shows a 'process snapshot'"
    C_PATTERN[12]='^ps\s+(aux|ef|-ef|-aux)\b'
    C_ANSWER[12]="ps aux"
    C_EXPLAIN[12]="'ps aux' shows all processes with details. 'a'=all users, 'u'=user format, 'x'=without terminal. Pipe to grep to filter."

    C_SCENARIO[13]="Forcefully terminate a stuck process with PID 4523."
    C_HINT[13]="You need to send signal 9 (SIGKILL)"
    C_PATTERN[13]='^kill\s+-9\s+4523'
    C_ANSWER[13]="kill -9 4523"
    C_EXPLAIN[13]="'kill -9' sends SIGKILL, forcing immediate termination. Try 'kill PID' (SIGTERM) first for graceful shutdown."

    C_SCENARIO[14]="Edit the crontab to schedule tasks for the current user."
    C_HINT[14]="You need to use crontab with an 'edit' flag"
    C_PATTERN[14]='^crontab\s+-e'
    C_ANSWER[14]="crontab -e"
    C_EXPLAIN[14]="'crontab -e' opens the cron editor. Format: 'min hour day month weekday command'. Use 'crontab -l' to list jobs."

    # --- Level 4: Advanced (Networking & System) ---
    C_SCENARIO[15]="Send 4 ping requests to google.com to check connectivity."
    C_HINT[15]="The flag to limit count is '-c'"
    C_PATTERN[15]='^ping\s+-c\s+4\s+google\.com'
    C_ANSWER[15]="ping -c 4 google.com"
    C_EXPLAIN[15]="'ping -c 4' sends exactly 4 ICMP packets. Without '-c' on Linux, ping runs forever."

    C_SCENARIO[16]="Display all network interfaces and their IP addresses."
    C_HINT[16]="The modern command uses 'ip' with an 'address' subcommand"
    C_PATTERN[16]='^ip\s+a(ddr(ess)?)?(\s+show)?$'
    C_ANSWER[16]="ip addr show"
    C_EXPLAIN[16]="'ip addr' (or 'ip a') shows all interfaces. It replaces the older 'ifconfig'. Use 'ip route' for routing tables."

    C_SCENARIO[17]="Securely copy 'backup.tar.gz' to user 'admin' on server 192.168.1.10 at '/tmp/'."
    C_HINT[17]="Think 'secure copy' - it works like cp but over SSH"
    C_PATTERN[17]='^scp\s+backup\.tar\.gz\s+admin@192\.168\.1\.10:/tmp\/?'
    C_ANSWER[17]="scp backup.tar.gz admin@192.168.1.10:/tmp/"
    C_EXPLAIN[17]="'scp' copies files over SSH. Format: 'scp file user@host:/path'. Use '-r' for directories."

    C_SCENARIO[18]="Check how much disk space is used on all mounted filesystems, in human-readable format."
    C_HINT[18]="Think 'disk free' with a 'human' flag"
    C_PATTERN[18]='^df\s+-h'
    C_ANSWER[18]="df -h"
    C_EXPLAIN[18]="'df -h' shows filesystem disk usage in human units (KB/MB/GB). Use 'du -sh dir/' for a directory's size."

    C_SCENARIO[19]="Launch the interactive process monitor to view system resource usage in real time."
    C_HINT[19]="This is a 'table of processes'"
    C_PATTERN[19]='^(top|htop)$'
    C_ANSWER[19]="top"
    C_EXPLAIN[19]="'top' shows real-time process and resource info. Press 'q' to quit, 'M' to sort by memory. 'htop' is friendlier."

    # --- Level 5: Expert (Scripting & Piping) ---
    C_SCENARIO[20]="List all running processes and filter to show only lines containing 'nginx'."
    C_HINT[20]="Pipe the process list into a text search command"
    C_PATTERN[20]='^ps\s+(aux|ef|-ef)\s*\|\s*grep\s+.*nginx'
    C_ANSWER[20]="ps aux | grep nginx"
    C_EXPLAIN[20]="Piping '|' sends output of one command as input to another. 'ps aux | grep nginx' is a classic pattern."

    C_SCENARIO[21]="Redirect the output of 'ls -la' into a new file called 'listing.txt'."
    C_HINT[21]="The '>' symbol sends output to a file"
    C_PATTERN[21]='^ls\s+-la\s*>\s*listing\.txt'
    C_ANSWER[21]="ls -la > listing.txt"
    C_EXPLAIN[21]="'>' redirects stdout to a file (overwrites). '>>' appends. '2>' redirects stderr. '&>' redirects both."

    C_SCENARIO[22]='Using awk, print only the first column of /etc/passwd using ":" as the field separator.'
    C_HINT[22]='awk uses -F to set the delimiter and {print $1} for the first field'
    C_PATTERN[22]='^awk\s+-F[: ]*['"'"'"]?:?['"'"'"]?\s+.*\{?\s*print\s+\$1'
    C_ANSWER[22]="awk -F: '{print \$1}' /etc/passwd"
    C_EXPLAIN[22]='awk -F: "{print $1}" splits each line by ":" and prints field 1. awk is powerful for columnar data.'

    C_SCENARIO[23]="Using sed, replace all occurrences of 'http' with 'https' in 'config.yml'."
    C_HINT[23]="sed uses 's/old/new/g' for global substitution"
    C_PATTERN[23]='^sed\s+(-i\s+)?.*s.http.https.g'
    C_ANSWER[23]="sed 's/http/https/g' config.yml"
    C_EXPLAIN[23]="sed 's/old/new/g' does find-and-replace. 'g' means global (all occurrences). Add '-i' to edit in-place."

    C_SCENARIO[24]="Find all '.log' files under '/var/log' and count the total number of lines across all of them."
    C_HINT[24]="Combine 'find' with 'xargs' and 'wc'"
    C_PATTERN[24]='^find\s+/var/log\s+.*\.log.*\|\s*xargs\s+wc\s+-l'
    C_ANSWER[24]="find /var/log -name '*.log' | xargs wc -l"
    C_EXPLAIN[24]="'find ... | xargs cmd' applies a command to found files. Use '-print0' / 'xargs -0' for filenames with spaces."
}

# --- Game Logic -------------------------------------------------------------

run_challenge() {
    local idx=$1
    local scenario="${C_SCENARIO[$idx]}"
    local hint="${C_HINT[$idx]}"
    local pattern="${C_PATTERN[$idx]}"
    local answer_display="${C_ANSWER[$idx]}"
    local explanation="${C_EXPLAIN[$idx]}"

    local level=$(( idx / 5 ))
    local cnum=$(( idx % 5 + 1 ))
    local hint_shown=0
    local attempts=0

    clear_screen
    echo -e "  ${BOLD}${CYAN}Level $(( level + 1 )): ${LEVEL_NAMES[$level]}${RESET}"
    echo -e "  ${DIM}Challenge $cnum of 5${RESET}"
    print_separator
    print_score_bar
    print_separator
    echo ""
    echo -e "  ${BOLD}SCENARIO:${RESET}"
    echo -e "  $scenario"
    echo ""
    echo -e "  ${DIM}Type 'hint' for a hint (-3 pts) or 'skip' to skip${RESET}"
    echo ""

    while true; do
        printf "  ${GREEN}\$ ${RESET}"
        read -r user_input

        # Trim whitespace
        user_input="$(echo "$user_input" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

        if [[ -z "$user_input" ]]; then
            continue
        fi

        if [[ "$user_input" == "hint" ]]; then
            if [[ $hint_shown -eq 0 ]]; then
                hint_shown=1
                HINTS_USED=$(( HINTS_USED + 1 ))
                SCORE=$(( SCORE - 3 ))
                [[ $SCORE -lt 0 ]] && SCORE=0
                echo ""
                echo -e "  ${YELLOW}HINT: $hint${RESET}"
                echo -e "  ${DIM}(-3 points)${RESET}"
                echo ""
            else
                echo -e "  ${DIM}Hint already shown above.${RESET}"
            fi
            continue
        fi

        if [[ "$user_input" == "skip" ]]; then
            TOTAL_ANSWERED=$(( TOTAL_ANSWERED + 1 ))
            STREAK=0
            echo ""
            echo -e "  ${RED}SKIPPED${RESET}"
            echo -e "  ${BOLD}Answer:${RESET} ${CYAN}$answer_display${RESET}"
            echo -e "  ${BOLD}Learn:${RESET} $explanation"
            wait_for_key
            return 1
        fi

        attempts=$(( attempts + 1 ))

        if echo "$user_input" | grep -qE "$pattern"; then
            # Correct!
            TOTAL_ANSWERED=$(( TOTAL_ANSWERED + 1 ))
            local points=10
            local bonus_msg=""
            if [[ $attempts -eq 1 && $hint_shown -eq 0 ]]; then
                points=$(( points + 5 ))
                bonus_msg=" ${MAGENTA}(+5 first try bonus!)${RESET}"
            fi
            STREAK=$(( STREAK + 1 ))
            if [[ $STREAK -gt $BEST_STREAK ]]; then
                BEST_STREAK=$STREAK
            fi
            if [[ $STREAK -ge 3 ]]; then
                local streak_bonus=$(( STREAK * 2 ))
                points=$(( points + streak_bonus ))
                bonus_msg="${bonus_msg} ${YELLOW}(+$streak_bonus streak x$STREAK!)${RESET}"
            fi
            SCORE=$(( SCORE + points ))
            TOTAL_CORRECT=$(( TOTAL_CORRECT + 1 ))
            echo ""
            echo -e "  ${GREEN}${BOLD}CORRECT! +${points} points${RESET}${bonus_msg}"
            echo -e "  ${BOLD}Learn:${RESET} $explanation"
            wait_for_key
            return 0
        else
            echo ""
            echo -e "  ${RED}Not quite. Try again!${RESET}"
            echo -e "  ${DIM}Type 'hint' for help or 'skip' to see the answer${RESET}"
            echo ""
        fi
    done
}

run_level() {
    local level=$1
    local start=$(( level * 5 ))
    local end=$(( start + 5 ))
    local level_correct=0

    clear_screen
    echo ""
    echo -e "  ${BOLD}${MAGENTA}══════════════════════════════${RESET}"
    echo -e "  ${BOLD}${MAGENTA}       LEVEL $(( level + 1 ))${RESET}"
    echo -e "  ${BOLD}${MAGENTA}══════════════════════════════${RESET}"
    echo ""
    echo -e "  ${BOLD}${LEVEL_NAMES[$level]}${RESET}"
    echo ""
    print_separator
    echo ""
    echo -e "  You'll face 5 challenges. Type the Linux command to solve each one."
    echo -e "  Good luck!"
    wait_for_key

    for (( i=start; i<end; i++ )); do
        if run_challenge "$i"; then
            level_correct=$(( level_correct + 1 ))
        fi
    done

    # Level summary
    clear_screen
    echo ""
    echo -e "  ${BOLD}${CYAN}Level $(( level + 1 )) Complete!${RESET}"
    print_separator
    echo ""
    echo -e "  ${GREEN}Correct: $level_correct / 5${RESET}"
    echo -e "  ${YELLOW}Current Score: $SCORE${RESET}"
    echo ""
    print_progress_bar $(( level + 1 )) 5
    echo ""

    if [[ $level_correct -ge 4 ]]; then
        echo -e "  ${GREEN}${BOLD}Excellent work!${RESET}"
    elif [[ $level_correct -ge 2 ]]; then
        echo -e "  ${YELLOW}${BOLD}Good effort! Keep practicing.${RESET}"
    else
        echo -e "  ${RED}${BOLD}This level needs more practice. Try Practice Mode!${RESET}"
    fi

    wait_for_key
}

# --- Game Modes -------------------------------------------------------------

start_game() {
    SCORE=0
    STREAK=0
    BEST_STREAK=0
    TOTAL_CORRECT=0
    TOTAL_ANSWERED=0
    HINTS_USED=0

    for (( level=0; level<5; level++ )); do
        run_level "$level"
    done

    show_final_results
}

practice_mode() {
    while true; do
        clear_screen
        echo ""
        echo -e "  ${BOLD}${MAGENTA}PRACTICE MODE${RESET}"
        echo -e "  ${DIM}Pick a category to practice${RESET}"
        print_separator
        echo ""

        for i in "${!LEVEL_NAMES[@]}"; do
            echo -e "  ${CYAN}$(( i + 1 ))${RESET}) ${LEVEL_NAMES[$i]}"
        done
        echo ""
        echo -e "  ${CYAN}0${RESET}) Back to Main Menu"
        echo ""

        printf "  ${BOLD}Choose: ${RESET}"
        read -r choice

        case "$choice" in
            [1-5])
                SCORE=0
                STREAK=0
                BEST_STREAK=0
                TOTAL_CORRECT=0
                TOTAL_ANSWERED=0
                HINTS_USED=0
                run_level $(( choice - 1 ))
                show_final_results
                ;;
            0) return ;;
            *) echo -e "  ${RED}Invalid choice${RESET}"; sleep 1 ;;
        esac
    done
}

show_final_results() {
    local pct=0
    if [[ $TOTAL_ANSWERED -gt 0 ]]; then
        pct=$(( TOTAL_CORRECT * 100 / TOTAL_ANSWERED ))
    fi

    clear_screen
    echo ""
    echo -e "  ${BOLD}${CYAN}╔══════════════════════════════════╗${RESET}"
    echo -e "  ${BOLD}${CYAN}║        GAME COMPLETE!            ║${RESET}"
    echo -e "  ${BOLD}${CYAN}╚══════════════════════════════════╝${RESET}"
    echo ""
    print_separator
    echo ""
    echo -e "  ${BOLD}Final Score:      ${YELLOW}$SCORE${RESET}"
    echo -e "  ${BOLD}Correct Answers:  ${GREEN}$TOTAL_CORRECT / $TOTAL_ANSWERED ($pct%)${RESET}"
    echo -e "  ${BOLD}Hints Used:       ${MAGENTA}$HINTS_USED${RESET}"
    echo -e "  ${BOLD}Best Streak:      ${CYAN}$BEST_STREAK${RESET}"
    echo ""

    if [[ $pct -ge 90 ]]; then
        echo -e "  ${GREEN}${BOLD}RANK: Linux Master${RESET}"
    elif [[ $pct -ge 70 ]]; then
        echo -e "  ${CYAN}${BOLD}RANK: Power User${RESET}"
    elif [[ $pct -ge 50 ]]; then
        echo -e "  ${YELLOW}${BOLD}RANK: Getting There${RESET}"
    else
        echo -e "  ${RED}${BOLD}RANK: Padawan${RESET}"
    fi

    echo ""
    print_separator
    printf "  ${BOLD}Enter your name for the scoreboard: ${RESET}"
    read -r player_name
    player_name="${player_name:-Anonymous}"

    echo "$(date '+%Y-%m-%d %H:%M') | $player_name | Score: $SCORE | Correct: $TOTAL_CORRECT/$TOTAL_ANSWERED ($pct%) | Hints: $HINTS_USED" >> "$SCORE_FILE"
    echo ""
    echo -e "  ${GREEN}Score saved!${RESET}"
    wait_for_key
}

view_high_scores() {
    clear_screen
    echo ""
    echo -e "  ${BOLD}${YELLOW}╔══════════════════════════════════╗${RESET}"
    echo -e "  ${BOLD}${YELLOW}║          HIGH SCORES             ║${RESET}"
    echo -e "  ${BOLD}${YELLOW}╚══════════════════════════════════╝${RESET}"
    echo ""
    print_separator
    echo ""

    if [[ -f "$SCORE_FILE" ]]; then
        local rank=1
        sort -t':' -k2 -rn "$SCORE_FILE" | head -10 | while IFS= read -r line; do
            echo -e "  ${CYAN}#$rank${RESET}  $line"
            rank=$(( rank + 1 ))
        done
    else
        echo -e "  ${DIM}No scores yet. Play a game first!${RESET}"
    fi

    echo ""
    wait_for_key
}

# --- Main Menu --------------------------------------------------------------

main_menu() {
    load_challenges

    while true; do
        print_banner
        echo -e "  ${BOLD}MAIN MENU${RESET}"
        print_separator
        echo ""
        echo -e "  ${CYAN}1${RESET}) Start Game      ${DIM}(play all 5 levels)${RESET}"
        echo -e "  ${CYAN}2${RESET}) Practice Mode    ${DIM}(pick a category)${RESET}"
        echo -e "  ${CYAN}3${RESET}) High Scores"
        echo -e "  ${CYAN}4${RESET}) Quit"
        echo ""

        printf "  ${BOLD}Choose [1-4]: ${RESET}"
        read -r choice

        case "$choice" in
            1) start_game ;;
            2) practice_mode ;;
            3) view_high_scores ;;
            4)
                clear_screen
                echo ""
                echo -e "  ${CYAN}Thanks for training! Keep practicing those commands.${RESET}"
                echo ""
                exit 0
                ;;
            *) echo -e "  ${RED}Invalid choice${RESET}"; sleep 1 ;;
        esac
    done
}

# --- Entry Point ------------------------------------------------------------
main_menu
