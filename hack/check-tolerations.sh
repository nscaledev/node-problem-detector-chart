#!/usr/bin/env bash
# Fails when any workload the chart renders does not tolerate every taint. Node pools accept
# arbitrary customer taints, including NoExecute, and every node must be monitored.
set -euo pipefail

cd "$(dirname "$0")/.."

offenders=$(helm template chart | yq -N '
select(.spec.template.spec.containers or .spec.jobTemplate.spec.template.spec.containers
    or .kind == "Pod")
| select([(.spec.template.spec.tolerations // .spec.jobTemplate.spec.template.spec.tolerations
          // .spec.tolerations // [])[]
    | select(.operator == "Exists" and (has("key") | not) and (has("effect") | not))] | length == 0)
| .kind + "/" + .metadata.name
')

if [[ -n $offenders ]]; then
  echo "$offenders" >&2
  exit 1
fi
