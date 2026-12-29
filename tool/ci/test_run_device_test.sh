#!/bin/sh
# Run with sh tool/ci/test_run_device_test.sh. Pass - to test a runner on stdin.
set -eu

# Use only system utilities during setup, and a narrower PATH for the runner.
PATH=/usr/bin:/bin
export PATH
umask 077
case $# in
  0)
    case $0 in
      */*) runner=${0%/*}/run_device_test.sh ;;
      *) runner=./run_device_test.sh ;;
    esac
    ;;
  1) runner=$1 ;;
  *) printf 'usage: %s [runner | -]\n' "$0" >&2; exit 64 ;;
esac
case $runner in
  - | /*) ;;
  *) runner=$PWD/$runner ;;
esac

temp_error() { printf 'Cannot verify the temporary test directory.\n' >&2; exit 1; }
parent=${TMPDIR:-/tmp}
case $parent in /*) ;; *) parent=./$parent ;; esac
parent=$(CDPATH='' cd -P "$parent" && printf '%s.' "$PWD") || temp_error
parent=${parent%.}
# The temporary bin directory must be a single PATH entry.
case $parent in
  *:*) temp_error ;;
  /*) ;;
  *) temp_error ;;
esac
prefix=${parent%/}/test-run-device.
owner=$(id -u) || temp_error
root=$(mktemp -d "${prefix}XXXXXX") || temp_error
[ -n "$root" ] || temp_error

root_identity() {
  case ${root:?} in "$prefix"*) ;; *) return 1 ;; esac
  suffix=${root#"$prefix"}
  case $suffix in *[!a-zA-Z0-9]*) return 1 ;; esac
  [ "${#suffix}" -eq 6 ] || return 1
  [ ! -L "$root" ] && [ -d "$root" ] || return 1
  [ "$(CDPATH='' cd -P "$root" && pwd -P)" = "$root" ] || return 1
  identity=$(stat -c '%d:%i:%u:%a' "$root" 2>&1) ||
    identity=$(stat -f '%d:%i:%u:%Lp' "$root") || return 1
  case $identity in *:"$owner":700) printf '%s\n' "$identity" ;; *) return 1 ;; esac
}

created_identity=$(root_identity) || temp_error
cleanup() {
  [ "$(root_identity)" = "$created_identity" ] || temp_error
  rm -rf "${root:?}" || temp_error
}
trap 'cleanup' 0
trap 'exit 1' HUP INT TERM
if [ "$runner" = - ]; then
  runner=$root/run_device_test.sh
  cat > "$runner"
fi
[ -f "$runner" ] || exit 1
mkdir "$root/bin"
for utility in cat grep mktemp tail tee tr; do
  ln -s "$(command -v "$utility")" "$root/bin/$utility"
done

# Every simulated command returns immediately. Unexpected calls leave a trace
# that cannot pass a scenario, even if the runner ignores their exit status.
printf '%s\n' '#!/bin/sh
set -eu
event() { printf "%s " "$1" >> "$STATE/trace"; }
next() {
  count=0
  if [ -f "$STATE/$1" ]; then read -r count < "$STATE/$1"; fi
  count=$((count + 1))
  printf "%s\n" "$count" > "$STATE/$1"
}
case ${0##*/} in
  adb)
    case "$*" in
      kill-server | start-server) event "$1"; exit 0 ;;
    esac
    if [ "$#" -ge 2 ] && [ "$1" = -s ] && [ "$2" = fake-device ]; then
      shift 2
      case "$*" in
        "install -r -t build/app/outputs/flutter-apk/app-debug.apk")
          event install
          printf "attempt\n" > "$STATE/stage"
          next installs
          # Inject the bounded install status without hanging a process.
          case $CASE:$count in
            install_timeouts:1 | install_timeouts:2 | mixed_timeout:1) exit 124 ;;
          esac
          exit 0
          ;;
        wait-for-device)
          event wait
          printf "polling\n" > "$STATE/stage"
          if [ "$CASE" = wait_fails ]; then exit 1; fi
          exit 0
          ;;
        "shell getprop sys.boot_completed")
          read -r stage < "$STATE/stage"
          if [ "$stage" = polling ]; then
            event boot
            case $CASE in
              boot_delayed)
                next boot_probes
                if [ "$count" -eq 1 ]; then printf "0\n"; exit 0; fi
                ;;
              boot_incomplete) printf "0\n"; exit 0 ;;
              boot_probe_fails) printf "1\r\n"; exit 1 ;;
              boot_crlf) printf "1\r\n"; exit 0 ;;
            esac
          fi
          printf "1\n"
          exit 0
          ;;
        "uninstall test.app")
          event uninstall
          if [ "$CASE" = uninstall_missing ]; then
            printf "Failure [DELETE_FAILED_INTERNAL_ERROR]\n"
            exit 1
          fi
          exit 0
          ;;
        reboot) event reboot; exit 0 ;;
        "shell pm list packages test.app" | "shell df /data" | "shell ps -A" | "shell ps") exit 0 ;;
        "logcat -d -s PackageManager PackageInstaller installd") event diagnostics; exit 0 ;;
      esac
    fi
    ;;
  flutter)
    if [ "$*" = "test integration_test -d fake-device" ]; then
      event flutter
      next flutter_calls
      case $CASE:$count in
        test_fails:1)
          printf "%s\n" "1 test passed, 1 failed." "example test failed"
          exit 37
          ;;
        boot_crlf:1 | boot_delayed:1 | wait_fails:1 | boot_incomplete:1 | boot_probe_fails:1 | uninstall_missing:1 | non_android_retry:1 | attempts_exhausted:* | mixed_timeout:1)
          printf "%s\n" "loading integration_test/example_test.dart [E]" \
            "TimeoutException after 0:12:00.000000: Test timed out after 12 minutes" \
            "0 tests passed, 1 failed."
          case $CASE in
            wait_fails | boot_incomplete | boot_probe_fails) exit 23 ;;
          esac
          exit 1
          ;;
      esac
      exit 0
    fi
    ;;
  date)
    if [ "$*" = +%s ]; then next ticks; printf "%s\n" "$count"; exit 0; fi
    ;;
  sleep)
    case $CASE:$* in
      boot_delayed:5) event boot_delay; exit 0 ;;
      install_timeouts:10) event reboot_delay; exit 0 ;;
    esac
    ;;
esac
printf "Unexpected stub call: %s %s\n" "${0##*/}" "$*" >&2
event unexpected
exit 99' > "$root/bin/stub"
chmod +x "$root/bin/stub"
for stub in adb flutter date sleep; do
  ln -s stub "$root/bin/$stub"
done

failures=0
run_case() {
  name=$1 expected_status=$2 platform=$3 limit=$4
  shift 4
  expected_trace=$(printf '%s ' "$@")
  state=$root/$name
  mkdir -p "$state/work"
  : > "$state/trace"
  set -- --max-attempts "$limit" fake-device
  if [ "$platform" = android ]; then
    mkdir -p "$state/work/build/app/outputs/flutter-apk"
    : > "$state/work/build/app/outputs/flutter-apk/app-debug.apk"
    set -- --android-app test.app "$@"
  fi

  # Let bounded() wait for the stub and collect its real status without using
  # wall-clock sleeps or sending signals. Simulate timeouts via stub statuses.
  boot_limit=1
  if [ "$name" = boot_delayed ]; then boot_limit=10; fi
  status=0
  (
    cd "$state/work" || exit 125
    env -i PATH="$root/bin" HOME="$state" RUNNER_TEMP="$state" TMPDIR="$state" \
      CASE="$name" STATE="$state" DEVICE_TEST_INSTALL_LIMIT=1 \
      DEVICE_TEST_ADB_LIMIT=1 DEVICE_TEST_BOOT_LIMIT="$boot_limit" \
      /bin/sh -c '
        kill() {
          if [ "$#" -eq 2 ] && [ "$1" = -0 ]; then return 1; fi
          printf "unexpected_signal " >> "$STATE/trace"
          return 99
        }
        runner=$1
        shift
        . "$runner"
      ' sh "$runner" "$@"
  ) > "$state/output" 2>&1 || status=$?
  trace=$(cat "$state/trace")
  if [ "$status" = "$expected_status" ] && [ "$trace" = "$expected_trace" ]; then
    printf 'PASS %s (exit %s)\n' "$name" "$status"
  else
    printf 'FAIL %s: exit %s, expected %s\n  calls: %s\n  expected: %s\n' \
      "$name" "$status" "$expected_status" "$trace" "$expected_trace" >&2
    cat "$state/output" >&2
    failures=$((failures + 1))
  fi
}

run_case android_success 0 android 3 install flutter
run_case boot_crlf 0 android 3 \
  install flutter diagnostics kill-server start-server wait boot uninstall install flutter
run_case boot_delayed 0 android 3 \
  install flutter diagnostics kill-server start-server wait boot boot_delay boot uninstall install flutter
run_case wait_fails 23 android 3 \
  install flutter diagnostics kill-server start-server wait
run_case boot_incomplete 23 android 3 \
  install flutter diagnostics kill-server start-server wait boot
run_case boot_probe_fails 23 android 3 \
  install flutter diagnostics kill-server start-server wait boot
run_case uninstall_missing 0 android 3 \
  install flutter diagnostics kill-server start-server wait boot uninstall install flutter
run_case test_fails 37 android 3 install flutter diagnostics
run_case non_android_retry 0 other 3 flutter flutter
run_case attempts_exhausted 1 other 2 flutter flutter
run_case install_timeouts 0 android 3 \
  install diagnostics kill-server start-server wait boot uninstall \
  install diagnostics kill-server start-server reboot reboot_delay wait boot uninstall install flutter
run_case mixed_timeout 0 android 3 \
  install diagnostics kill-server start-server wait boot uninstall \
  install flutter diagnostics kill-server start-server wait boot uninstall install flutter

[ "$failures" -eq 0 ]
