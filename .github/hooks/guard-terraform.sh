#!/usr/bin/env bash
# preToolUse (hook Copilota): pilnuje poleceń powłoki i odczytu poświadczeń.
#  - `terraform apply|destroy` z -auto-approve  -> deny
#  - `terraform apply|destroy` bez flagi        -> ask (zawsze pytaj użytkownika)
#  - polecenia z listy zakazanych (az login/role/..., state rm, env itp.) -> deny
# Wynik: JSON na stdout (permissionDecision) + exit 2 przy deny, a powód na stderr.
# Celowo bez jq: to hook bezpieczeństwa i nie powinien przestać działać po cichu.
# Dopasowuje tekst całego payloadu, więc daje fałszywe alarmy, gdy takie słowa są w treści heredoca.

input=$(cat)

deny() {
  printf '{"permissionDecision":"deny","permissionDecisionReason":"%s"}\n' "$1"
  echo "Zablokowano: $1" >&2
  exit 2
}

if grep -Eqi '"(toolName|tool_name)"[[:space:]]*:[[:space:]]*"(bash|powershell)"' <<<"$input"; then
  if grep -Eq 'terraform[[:space:]]+(apply|destroy)' <<<"$input"; then
    if grep -Eq -e '-auto-approve' <<<"$input"; then
      deny "apply/destroy z -auto-approve jest niedozwolone na szkoleniu. Uruchom to samo polecenie bez tej flagi, a użytkownik zatwierdzi je sam."
    fi
    printf '{"permissionDecision":"ask","permissionDecisionReason":"terraform apply/destroy wymaga zgody użytkownika."}\n'
    exit 0
  fi

  grep -Eq 'az[[:space:]]+(login|logout|account[[:space:]]+set|role|policy|ad|provider|lock|group[[:space:]]+(create|delete))([^[:alnum:]_-]|$)' <<<"$input" &&
    deny "to polecenie az jest zablokowane w demo (login, role, policy, provider, ad, lock, group create/delete). Do logowania służy scripts/login.sh uruchamiany przez użytkownika."
  grep -Eq 'terraform[[:space:]]+(state[[:space:]]+(rm|push)|force-unlock)([^[:alnum:]_-]|$)' <<<"$input" &&
    deny "terraform state rm/push i force-unlock są zablokowane w demo."
  grep -Eq '(^|[^[:alnum:]_./-])(printenv|env)([^[:alnum:]_=./-]|$)' <<<"$input" &&
    deny "wypisywanie zmiennych środowiskowych jest zablokowane (zawierają poświadczenia)."
  grep -Eq '(cat|less|more|head|tail|grep|sed|awk|cp|base64|xxd|strings|od)[^|;&]*(\.tf-training|credentials/)' <<<"$input" &&
    deny "odczyt ~/.tf-training/ i credentials/ jest zablokowany."
elif grep -Eqi '"(toolName|tool_name)"[[:space:]]*:[[:space:]]*"(view|read[A-Za-z_]*|open[A-Za-z_]*)"' <<<"$input"; then
  grep -Eq '(\.tf-training|/credentials/)' <<<"$input" &&
    deny "odczyt ~/.tf-training/ i credentials/ jest zablokowany."
fi

exit 0
