#!/usr/bin/env bash
# Local mirror of .github/workflows/*.yml: every job, same steps, same order, same env.
# Each job runs in a throwaway git worktree of the commit under test, so it sees exactly
# what CI sees (committed files, fresh `npm ci`, fresh vault clone) and leaves your
# working tree and node_modules alone.
#
#   scripts/ci-local.sh [full|fast] [ref] [base]
#     full  every job, including the dispatch-only manual-deploy          (npm run ci)
#     fast  only what a push of <ref> to main triggers: deploy, plus       (npm run ci:fast)
#           update-rss-feeds when its trigger paths changed since <base>
#     ref   commit to test (default HEAD); base defaults to @{upstream}
#
# Add a CI step -> add it here in the same commit.
set -uo pipefail

mode=${1:-full}
root=$(git rev-parse --show-toplevel)
ref=$(git -C "$root" rev-parse --verify "${2:-HEAD}^{commit}") || exit 2
base=${3-$(git -C "$root" rev-parse --verify -q '@{upstream}' || true)}
logdir=${TMPDIR:-/tmp}/ci-local-$(date +%Y%m%d-%H%M%S)
mkdir -p "$logdir"
results=()
wt=

cleanup() { [ -n "$wt" ] && git -C "$root" worktree remove --force "$wt" 2>/dev/null; wt=; }
trap 'cleanup; exit 130' INT TERM
trap cleanup EXIT

# One CI step: echo it, run it, abort the job on failure (GitHub stops a job at its first failing step).
step() { echo "::: $*"; "$@" || { echo "::: step failed (exit $?): $*"; exit 1; }; }

vault() { step git clone --depth 1 https://github.com/gl0bal01/intel-codex .temp-vault; }

job_deploy() {          # deploy.yml
  vault
  step npm ci --prefer-offline --no-audit
  step env NODE_OPTIONS=--max-old-space-size=4096 timeout 600 npm run build
}

job_update_rss_feeds() { # update-rss-feeds.yml
  vault
  step npm ci
  step env NODE_ENV=production npm run build
}

job_manual_deploy() {   # manual-deploy.yml (clears the cache before building)
  vault
  step npm ci
  step npm run clear
  step env NODE_ENV=production timeout 600 npm run build
}

run_job() {             # run_job <workflow-name> <function>
  local name=$1 log="$logdir/$1.log"
  wt=$(mktemp -d "${TMPDIR:-/tmp}/ci-local-$name.XXXXXX")
  git -C "$root" worktree add --detach -q "$wt" "$ref"
  echo "==> $name  (log: $log)"
  # GitHub runners set CI=true and have none of the local overrides below.
  if (cd "$wt" && export CI=true && unset NODE_OPTIONS NODE_ENV SKIP_RSS_FETCH && "$2") >"$log" 2>&1 </dev/null; then
    results+=("PASS  $name")
  else
    results+=("FAIL  $name  -> $log")
  fi
  cleanup
}

echo "ci-local: $mode run of $(git -C "$root" log -1 --format='%h %s' "$ref")"
node_major=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo none)
[ "$node_major" = 26 ] || results+=("WARN  node $node_major locally, CI uses 26: results may differ")

run_job deploy job_deploy

rss_paths=(rss-feeds.config.ts docusaurus.config.ts .github/workflows/update-rss-feeds.yml)
if [ "$mode" = full ]; then
  run_job update-rss-feeds job_update_rss_feeds
  run_job manual-deploy job_manual_deploy
elif [ -z "$base" ] || ! git -C "$root" cat-file -e "$base^{commit}" 2>/dev/null \
  || [ -n "$(git -C "$root" diff --name-only "$base" "$ref" -- "${rss_paths[@]}")" ]; then
  run_job update-rss-feeds job_update_rss_feeds
else
  results+=("SKIP  update-rss-feeds  (no trigger path changed since ${base:0:7})")
fi

results+=("SKIP  configure-pages, upload-pages-artifact, deploy-pages, actions-gh-pages  (GitHub-only publish steps)")
results+=("SKIP  .docusaurus actions/cache restore  (speed only; local runs start cold)")

echo
echo "ci-local summary (logs: $logdir)"
printf '  %s\n' "${results[@]}"
! printf '%s\n' "${results[@]}" | grep -q '^FAIL'
