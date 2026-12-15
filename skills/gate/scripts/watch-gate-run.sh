#!/usr/bin/env bash
# Watches the no-mistakes gate run of the current branch and prints one line per event plus live step logs,
# so an agent or a person learns at once when the run needs a decision, ends, goes quiet, or how far it got.
#
# Lines it prints:
#   step changed     a step started, finished, parked or failed
#   [step] ...       new formatted lines from `no-mistakes axi logs` for each active/completed/parked step
#   progress         every 2 minutes: steps done, the active step, how long it runs, the last agent output
#   quiet            the active step had no agent output for 3 minutes, then every 3 minutes of new silence;
#                    "waiting for tests" when a test command runs under the gate agent, else
#                    "the agent may be stuck"
#   status error     `no-mistakes axi status` failed or gave no answer within 30 seconds; watching goes on
#   gate waiting     a step waits for a decision (approve, fix or skip); the script stops with exit 0
#   run ended        the run passed, failed or was cancelled; the script stops with exit 0
#   no active run    the branch has no run; the script stops with exit 0
#   gave up          5 status errors in a row; the script stops with exit 1
#
# A parked run still reports "status: running"; only the gate block shows "awaiting_approval".
# Usage: bash <gate-skill-dir>/scripts/watch-gate-run.sh   (run it from the branch's worktree)
# The WATCH_* variables below exist so a test can make the script fast; the defaults are for real runs.
set -uo pipefail

poll_seconds="${WATCH_POLL_SECONDS:-15}"
progress_seconds="${WATCH_PROGRESS_SECONDS:-120}"
status_timeout_seconds="${WATCH_STATUS_TIMEOUT_SECONDS:-30}"
max_status_errors="${WATCH_MAX_STATUS_ERRORS:-5}"
quiet_report_seconds=180
test_command_pattern="surefire|maven|mvnw|mvn |pytest|vitest|playwright|npm (run|test|ci)|npx (vitest|playwright|tsc)"

if [[ "$#" -gt 0 ]]; then
  echo "Usage: $0" >&2
  exit 1
fi

# Prints one timestamped line to stdout.
print_line() {
  echo "$(date +%H:%M:%S) $*"
}

# Runs a command with a process-group timeout so a hanging CLI call never stalls the watcher.
# Returns 142 on timeout, otherwise the command's exit code.
run_with_timeout() {
  perl -e '
    my $limit_seconds = shift;
    my $child_pid = fork();
    if ($child_pid == 0) { setpgrp(0, 0); exec @ARGV; exit 127; }
    $SIG{ALRM} = sub { kill "KILL", -$child_pid; exit 142; };
    alarm $limit_seconds;
    waitpid($child_pid, 0);
    exit($? >> 8);
  ' "$status_timeout_seconds" "$@" 2>&1 \
    | grep -v -E 'new version of no-mistakes|no-mistakes update'
  return "${PIPESTATUS[0]}"
}

# Runs `no-mistakes axi status` under the shared timeout guard.
read_gate_status() {
  run_with_timeout no-mistakes axi status
}

# Prints the run id from the status output (e.g. "01M92..." -> 01M92...).
read_run_id() {
  printf '%s\n' "$1" | awk '/^  id:/ {gsub(/"/, "", $2); print $2; exit}'
}

# Formats any new log lines after already_printed from `no-mistakes axi logs` output.
# Emits LINE:[step] ... for each line and COUNT:<total> when a log section was present.
format_new_step_log_lines() {
  local already_printed="$1"
  local step_name="$2"
  python3 -c '
import json, sys

def extract_log_lines(lines):
    log_lines, in_log = [], False
    for line in lines:
        if line.startswith("log[") and line.endswith(":"):
            in_log = True
            continue
        if not in_log:
            continue
        if line.startswith("  "):
            log_lines.append(line[2:])
        else:
            break
    return in_log, log_lines

def format_log_entry(raw_line):
    text = raw_line
    if len(text) >= 2 and text[0] == chr(34) and text[-1] == chr(34):
        try:
            text = json.loads(text)
        except Exception:
            pass
    formatted = str(text)
    if not (formatted.startswith("{") and formatted.endswith("}")):
        return formatted
    try:
        parsed_entry = json.loads(formatted)
    except Exception:
        return formatted
    if not isinstance(parsed_entry, dict):
        return formatted
    if "CommandLine" in parsed_entry:
        return "Command: " + str(parsed_entry["CommandLine"])
    if "Path" in parsed_entry:
        return "Read: " + str(parsed_entry["Path"])
    return json.dumps(parsed_entry, ensure_ascii=False, separators=(",", ":"))

already_printed = int(sys.argv[1])
step_name = sys.argv[2]
in_log, log_lines = extract_log_lines(sys.stdin.read().splitlines())
if not in_log:
    sys.exit(0)

for raw_line in log_lines[already_printed:]:
    for subline in format_log_entry(raw_line).splitlines():
        if subline.strip():
            print(f"LINE:[{step_name}] {subline}")
print(f"COUNT:{len(log_lines)}")
' "$already_printed" "$step_name"
}

# Streams any new log lines for the given step and updates printed_log_line_count.
flush_step_logs() {
  local run_id="$1"
  local step_name="$2"
  [[ -n "$run_id" && -n "$step_name" ]] || return 0

  local log_output
  log_output="$(run_with_timeout no-mistakes axi logs --run "$run_id" --step "$step_name" --full)" || return 0

  local parsed_output
  parsed_output="$(printf '%s\n' "$log_output" | format_new_step_log_lines "$printed_log_line_count" "$step_name")"

  while IFS= read -r entry; do
    if [[ "$entry" == LINE:* ]]; then
      print_line "${entry#LINE:}"
    elif [[ "$entry" == COUNT:* ]]; then
      printed_log_line_count="${entry#COUNT:}"
    fi
  done <<< "$parsed_output"
}

# Turns a duration like "9m50s", "1h2m" or "42s" into seconds.
convert_duration_to_seconds() {
  local duration="$1"
  local total_seconds=0
  local number unit
  while [[ "$duration" =~ ^([0-9]+)([hms])(.*)$ ]]; do
    number="${BASH_REMATCH[1]}"
    unit="${BASH_REMATCH[2]}"
    duration="${BASH_REMATCH[3]}"
    case "$unit" in
      h) total_seconds=$((total_seconds + number * 3600)) ;;
      m) total_seconds=$((total_seconds + number * 60)) ;;
      s) total_seconds=$((total_seconds + number)) ;;
    esac
  done
  echo "$total_seconds"
}

# Prints the rows of the "steps" table as "name,status", one per line.
read_step_rows() {
  printf '%s\n' "$1" \
    | awk '/^  steps\[/ {in_steps=1; next} in_steps && !/^    / {in_steps=0} in_steps' \
    | sed 's/^ *//' | cut -d, -f1,2
}

# Prints the row of the active step, for example: test,running,7m12s,7m12s,"25s ago: ...","26034",starting
read_active_step_row() {
  printf '%s\n' "$1" \
    | awk '/^  active_steps\[/ {in_active=1; next} in_active && !/^    / {in_active=0} in_active' \
    | sed 's/^ *//' | head -1
}

# Prints "yes" when a test command runs anywhere under the given process, else "no".
find_test_process_under() {
  local parent_pid="$1"
  local child_pid
  [[ "$parent_pid" =~ ^[0-9]+$ ]] || { echo "no"; return; }
  for child_pid in $(pgrep -P "$parent_pid"); do
    if ps -o command= -p "$child_pid" | grep -q -E "$test_command_pattern"; then
      echo "yes"
      return
    fi
    if [[ "$(find_test_process_under "$child_pid")" == "yes" ]]; then
      echo "yes"
      return
    fi
  done
  echo "no"
}

# Describes why the active step has been quiet by checking if a test process is running under the agent.
describe_quiet_step() {
  local agent_pid="$1"
  if [[ "$(find_test_process_under "$agent_pid")" == "yes" ]]; then
    echo "waiting for tests (a test command runs under the gate agent)"
  else
    echo "the agent may be stuck (no test command runs under the gate agent)"
  fi
}

previous_steps=""
previous_active_step=""
printed_log_line_count=0
status_errors_in_a_row=0
last_quiet_report_seconds=0
last_progress_time=0

# Flush gate logs and exit when a gate pauses for human approval.
handle_gate_pause() {
  local run_id="$1"
  local gate_block="$2"
  local gate_step
  gate_step="$(printf '%s\n' "$gate_block" | awk '/^  step:/ {print $2; exit}')"

  if [[ -n "$gate_step" ]]; then
    if [[ "$gate_step" != "$previous_active_step" ]]; then
      if [[ -n "$previous_active_step" ]]; then
        flush_step_logs "$run_id" "$previous_active_step"
      fi
      printed_log_line_count=0
    fi
    flush_step_logs "$run_id" "$gate_step"
  fi
  print_line "gate waiting: $(printf '%s\n' "$gate_block" | grep -E '^  (step|summary):' | tr '\n' ' ')"
  exit 0
}

# Print active step logs, periodic progress updates, and quiet-step warnings.
report_active_step() {
  local run_id="$1"
  local steps="$2"
  local active_row="$3"
  local active_step="$4"
  local active_for quiet_duration agent_pid quiet_seconds done_count step_count

  previous_active_step="$active_step"
  flush_step_logs "$run_id" "$active_step"
  active_for="$(echo "$active_row" | cut -d, -f3)"
  quiet_duration="$(echo "$active_row" | grep -o -E '"[0-9hms]+ ago:' | tr -d '"' | sed 's/ ago://')"
  agent_pid="$(echo "$active_row" | grep -o -E '"[0-9]+"' | tail -1 | tr -d '"')"
  quiet_seconds="$(convert_duration_to_seconds "${quiet_duration:-0s}")"

  if (( $(date +%s) - last_progress_time >= progress_seconds )); then
    done_count="$(printf '%s\n' "$steps" | grep -c -E ',(completed|skipped)$')"
    step_count="$(printf '%s\n' "$steps" | grep -c ',')"
    print_line "progress: $done_count/$step_count steps done; $active_step running for $active_for; last agent output ${quiet_duration:-unknown} ago"
    last_progress_time="$(date +%s)"
  fi

  # New output from the agent starts a new silence, so the next warning comes 3 minutes after it.
  if (( quiet_seconds < last_quiet_report_seconds )); then
    last_quiet_report_seconds=0
  fi
  if (( quiet_seconds >= last_quiet_report_seconds + quiet_report_seconds )); then
    print_line "quiet: no agent output for $quiet_duration; $(describe_quiet_step "$agent_pid")"
    last_quiet_report_seconds=$((quiet_seconds - quiet_seconds % quiet_report_seconds))
  fi
}

while true; do
  report="$(read_gate_status)"
  status_exit_code=$?

  if [[ "$status_exit_code" == 142 ]]; then
    status_errors_in_a_row=$((status_errors_in_a_row + 1))
    print_line "status error: no answer within ${status_timeout_seconds} s ($status_errors_in_a_row in a row)"
  elif printf '%s\n' "$report" | grep -q '^run:'; then
    status_errors_in_a_row=0
  elif printf '%s\n' "$report" | grep -q 'runs_on_current_branch: 0'; then
    print_line "no active run for this branch"
    exit 0
  else
    status_errors_in_a_row=$((status_errors_in_a_row + 1))
    print_line "status error: $(printf '%s\n' "$report" | grep -v '^$' | head -1) ($status_errors_in_a_row in a row)"
  fi

  if (( status_errors_in_a_row >= max_status_errors )); then
    print_line "gave up after $max_status_errors status errors in a row; check the daemon with: no-mistakes daemon status"
    exit 1
  fi
  if (( status_errors_in_a_row > 0 )); then
    sleep "$poll_seconds"
    continue
  fi

  steps="$(read_step_rows "$report")"
  if [[ "$steps" != "$previous_steps" ]]; then
    changed_steps="$(diff <(printf '%s\n' "$previous_steps") <(printf '%s\n' "$steps") | grep '^>' | cut -c3- | tr '\n' ' ')"
    print_line "step changed: $changed_steps"
    previous_steps="$steps"
    last_quiet_report_seconds=0
  fi

  run_id="$(read_run_id "$report")"
  active_row="$(read_active_step_row "$report")"
  active_step=""
  if [[ -n "$active_row" ]]; then
    active_step="$(echo "$active_row" | cut -d, -f1)"
  fi

  gate_block="$(printf '%s\n' "$report" | sed -n '/^gate:/,/^help/p')"
  if printf '%s\n' "$gate_block" | grep -q 'awaiting_approval'; then
    handle_gate_pause "$run_id" "$gate_block"
  fi

  if [[ -n "$previous_active_step" && "$active_step" != "$previous_active_step" ]]; then
    flush_step_logs "$run_id" "$previous_active_step"
    printed_log_line_count=0
    previous_active_step=""
  fi

  if ! printf '%s\n' "$report" | grep -q '^  status: running'; then
    print_line "run ended: $(printf '%s\n' "$report" | grep -E '^  (status|pr):|^outcome:' | tr '\n' ' ')"
    exit 0
  fi

  if [[ -n "$active_row" ]]; then
    report_active_step "$run_id" "$steps" "$active_row" "$active_step"
  fi

  sleep "$poll_seconds"
done
