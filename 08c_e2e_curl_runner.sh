#!/usr/bin/env bash
# 08c_e2e_curl_runner.sh
# Member 1 - Email Generation: PHASE 2 end-to-end curl runner (WF-1 -> WF-5 real chain).
# Version: test v1.0, 2026-11-21. STATUS: WRITTEN, NOT YET RUN. Static review only (bash -n + dry run in a sandbox).
#
# HOW TO RUN (macOS Terminal, in the folder of this file):   bash 08c_e2e_curl_runner.sh
# DRY RUN (sends NOTHING, only prints the JSON bodies):       DRY_RUN=1 bash 08c_e2e_curl_runner.sh
#
# BEFORE YOU RUN
#   1) 08d_e2e_verify.sql PART 0 (setup) was run and showed 4 event rows.
#   2) WF-1 Config: HANDOFF_ENABLED = "true" (saved AND published). WF-3 stays INACTIVE.
#   3) WF-5 is active.
#
# SECRETS
#   * The form token is typed hidden (no echo) or taken from the variable TOKEN. It is never printed, never written
#     to a file, and is passed to curl through stdin (so it does not show in the process list).
#   * Do not paste the token into chat.
#
# WHAT IT SENDS (all synthetic; every email is emailgen-suite-...@example.com; event_ref emailgen-suite-e2e-*)
#   E2E-01 EG-09R  long event name -> WF-1 accepts (200); WF-5 must store the email as 'invalid' [SUBJECT_TOO_LONG]
#   E2E-02 EG-02/04 Bangla name, no attendee, 1 seat, Asia/Dhaka (December)
#   E2E-03 EG-05   Bangla attendee, 3 seats
#   E2E-04 EG-05b  other month (March) and non-Dhaka zone (America/New_York), 2 seats
#   E2E-05 replay  same key + same data as E2E-02 -> 200 repeat:true, no second email
#   E2E-06..11 EG-18 regression: bad email, closed event, wrong structure, broken JSON, wrong token, unknown event
#   E2E-12/13 EG-12b (only if you give the WF-5 URL): missing X-Event-Id, non-UUID X-Event-Id
# WHAT IT DOES NOT PROVE: this script only checks the HTTP answers. The database result (ready/invalid rows,
#   event status, logs) is checked by 08d_e2e_verify.sql PART 1. EG-12a (forged body) is NOT covered here.
# It never touches demo-* events and never sends a request that could change old data.

PASS=0
FAIL=0
say() { printf '%s\n' "$*"; }

# ---------------------------------------------------------------- inputs
if [ "${DRY_RUN:-0}" = "1" ]; then
  URL="https://dry-run.invalid/webhook/event-registration"
  TOKEN="dry-run"
  WF5_URL="https://dry-run.invalid/webhook/wf5"
  say "DRY RUN: nothing is sent."
else
  URL="${WEBHOOK_URL:-}"
  if [ -z "$URL" ]; then read -r -p "WF-1 PRODUCTION webhook URL (ends with /webhook/event-registration): " URL; fi
  case "$URL" in
    https://*) ;;
    *) say "STOP: the URL must start with https://"; exit 2 ;;
  esac
  case "$URL" in
    *webhook-test*) say "STOP: this is a TEST url. Use the PRODUCTION url (/webhook/...)."; exit 2 ;;
  esac
  TOKEN="${TOKEN:-}"
  if [ -z "$TOKEN" ]; then read -r -s -p "Form token (typing is hidden): " TOKEN; echo; fi
  if [ -z "$TOKEN" ]; then say "STOP: no token given."; exit 2; fi
  WF5_URL="${WF5_URL:-}"
  if [ -z "${WF5_URL}" ] && [ -z "${WF5_ASKED:-}" ]; then
    read -r -p "WF-5 handoff URL for EG-12b (press Enter to SKIP those 2 tests): " WF5_URL
  fi
  say ""
  say "Checklist (answer yes only if all are true):"
  say "  - 08d PART 0 setup was run (4 events shown)"
  say "  - WF-1 HANDOFF_ENABLED = true (saved and published); WF-3 is INACTIVE"
  say "  - WF-5 is active"
  read -r -p "Continue? (yes/no): " OKGO
  if [ "$OKGO" != "yes" ]; then say "Stopped. Nothing was sent."; exit 0; fi
fi

RUN="$(openssl rand -hex 4 2>/dev/null)"
if [ -z "$RUN" ]; then RUN="$(printf '%08x' $(( RANDOM * 32768 + RANDOM )))"; fi
say "Run tag: $RUN (every key and email of this run contains it)"
say ""

# ---------------------------------------------------------------- helpers
# mk KEY NAME EMAIL EVENT_REF TICKETS [ATTENDEE]  -> JSON body (names here contain no quote characters)
mk() {
  local key="$1" name="$2" email="$3" ref="$4" tix="$5" att="${6:-}"
  local details="\"event_ref\":\"$ref\",\"ticket_count\":$tix"
  if [ -n "$att" ]; then details="$details,\"attendee_name\":\"$att\""; fi
  printf '{"idempotency_key":"%s","submission_type":"event_registration","source":"event-registration-form","user":{"name":"%s","email":"%s"},"details":{%s},"website":""}' \
    "$key" "$name" "$email" "$details"
}

report() { # label want_http want_mark got_http got_mark ok body
  local tag="PASS"
  if [ "$6" != "1" ]; then tag="FAIL"; FAIL=$((FAIL+1)); else PASS=$((PASS+1)); fi
  say "[$tag] $1  expected HTTP $2 / $3   got HTTP $4 / ${5:--}"
  say "       body: $(printf '%s' "$7" | cut -c1-170)"
}

parse_mark() {
  local m
  m="$(printf '%s' "$1" | sed -n 's/.*"error_code" *: *"\([A-Z_]*\)".*/\1/p' | head -n 1)"
  if [ -z "$m" ]; then m="$(printf '%s' "$1" | sed -n 's/.*"status" *: *"\([a-z]*\)".*/\1/p' | head -n 1)"; fi
  printf '%s' "$m"
}

# post LABEL WANT_HTTP(or a|b) WANT_MARK(or -) BODY MODE(good|wrong) [EXTRA_REGEX]
post() {
  local label="$1" want_http="$2" want_mark="$3" body="$4" mode="$5" extra="${6:-}"
  local tmp http resp mark ok=1
  if [ "${DRY_RUN:-0}" = "1" ]; then say "[DRY] $label: $body"; return; fi
  tmp="$(mktemp)"
  if [ "$mode" = "wrong" ]; then
    http="$(printf 'header = "X-Form-Token: wrong-token-for-test"\n' | curl -sS -m 60 -K - -o "$tmp" -w '%{http_code}' \
      -X POST -H 'Content-Type: application/json' --data-binary "$body" "$URL" 2>/dev/null)"
  else
    http="$(printf 'header = "X-Form-Token: %s"\n' "$TOKEN" | curl -sS -m 60 -K - -o "$tmp" -w '%{http_code}' \
      -X POST -H 'Content-Type: application/json' --data-binary "$body" "$URL" 2>/dev/null)"
  fi
  [ -z "$http" ] && http="000"
  resp="$(cat "$tmp")"; rm -f "$tmp"
  mark="$(parse_mark "$resp")"
  case "|$want_http|" in *"|$http|"*) ;; *) ok=0 ;; esac
  if [ "$want_mark" != "-" ] && [ "$mark" != "$want_mark" ]; then ok=0; fi
  if [ -n "$extra" ] && ! printf '%s' "$resp" | grep -Eq "$extra"; then ok=0; fi
  report "$label" "$want_http" "$want_mark" "$http" "$mark" "$ok" "$resp"
}

# post5 LABEL WANT_HTTP WANT_MARK HEADER_LINE(or none)  -> direct call to WF-5 with body {}
post5() {
  local label="$1" want_http="$2" want_mark="$3" hdr="$4"
  local tmp http resp mark ok=1
  if [ "${DRY_RUN:-0}" = "1" ]; then say "[DRY] $label: header=$hdr body={}"; return; fi
  tmp="$(mktemp)"
  if [ "$hdr" = "none" ]; then
    http="$(curl -sS -m 60 -o "$tmp" -w '%{http_code}' -X POST -H 'Content-Type: application/json' --data-binary '{}' "$WF5_URL" 2>/dev/null)"
  else
    http="$(curl -sS -m 60 -o "$tmp" -w '%{http_code}' -X POST -H 'Content-Type: application/json' -H "$hdr" --data-binary '{}' "$WF5_URL" 2>/dev/null)"
  fi
  [ -z "$http" ] && http="000"
  resp="$(cat "$tmp")"; rm -f "$tmp"
  mark="$(parse_mark "$resp")"
  if [ "$http" != "$want_http" ]; then ok=0; fi
  if [ "$mark" != "$want_mark" ]; then ok=0; fi
  report "$label" "$want_http" "$want_mark" "$http" "$mark" "$ok" "$resp"
}

# ---------------------------------------------------------------- keys / emails
K() { printf 'emailgensuite-e2e%s-%s-000000' "$1" "$RUN"; }
E() { printf 'emailgen-suite-e2e%s-%s@example.com' "$1" "$RUN"; }
REF_LONG="emailgen-suite-e2e-long"
REF_NORMAL="emailgen-suite-e2e-normal"
REF_NY="emailgen-suite-e2e-ny"
REF_CLOSED="emailgen-suite-e2e-closed"

BODY02="$(mk "$(K 02)" 'রহিম উদ্দিন' "$(E 02)" "$REF_NORMAL" 1)"

say "--- Group A: registrations that must go through the whole chain (WF-1 -> WF-5) ---"
post "E2E-01 EG-09R long event name"          200 success "$(mk "$(K 01)" 'Zz Suite One'   "$(E 01)" "$REF_LONG"   1)" good
post "E2E-02 EG-02/04 Bangla name, 1 seat"    200 success "$BODY02" good '"repeat" *: *false'
post "E2E-03 EG-05 attendee, 3 seats"         200 success "$(mk "$(K 03)" 'Zz Suite Three' "$(E 03)" "$REF_NORMAL" 3 'করিম হোসেন')" good
post "E2E-04 EG-05b March + New York, 2 seats" 200 success "$(mk "$(K 04)" 'Zz Suite Four'  "$(E 04)" "$REF_NY"     2)" good

say ""
say "--- Group B: replay and regression (must NOT create anything new) ---"
post "E2E-05 replay of E2E-02"                200 success "$BODY02" good '"repeat" *: *true'
post "E2E-06 bad email"                       400 VALIDATION_FAILED "$(mk "$(K 06)" 'Zz Suite Six' 'not-an-email' "$REF_NORMAL" 1)" good
post "E2E-07 closed event"                    409 EVENT_CLOSED "$(mk "$(K 07)" 'Zz Suite Seven' "$(E 07)" "$REF_CLOSED" 1)" good
post "E2E-08 user is a string"                400 MALFORMED_PAYLOAD "{\"idempotency_key\":\"$(K 08)\",\"submission_type\":\"event_registration\",\"source\":\"event-registration-form\",\"user\":\"abc\",\"details\":{\"event_ref\":\"$REF_NORMAL\"}}" good
post "E2E-09 broken JSON (400 expected, 422 seen before)" "400|422" - '{"a":' good
post "E2E-10 wrong token"                     403 - "$BODY02" wrong
post "E2E-11 unknown event"                   404 EVENT_NOT_FOUND "$(mk "$(K 11)" 'Zz Suite Eleven' "$(E 11)" 'emailgen-suite-e2e-missing' 1)" good

say ""
say "--- Group C: direct WF-5 header checks (EG-12b) ---"
if [ -n "$WF5_URL" ]; then
  post5 "E2E-12 missing X-Event-Id"           400 MALFORMED_PAYLOAD none
  post5 "E2E-13 non-UUID X-Event-Id"          400 MALFORMED_PAYLOAD "X-Event-Id: not-a-uuid"
else
  say "[SKIPPED] E2E-12 / E2E-13 (no WF-5 URL given). NOT VERIFIED, not PASS."
fi

say ""
if [ "${DRY_RUN:-0}" = "1" ]; then say "Dry run finished."; exit 0; fi
say "Waiting 20 seconds so the last handoffs can finish ..."
sleep 20
say ""
say "HTTP-level result of this run: $PASS PASS, $FAIL FAIL (this is NOT the full result)."
say "NEXT: run 08d_e2e_verify.sql PART 1 in the Supabase SQL Editor and send the result table."
say "Afterwards: set HANDOFF_ENABLED back to false in WF-1 (save + publish), then run 08e cleanup."
[ "$FAIL" -eq 0 ]
