#!/usr/bin/env bash
set -euo pipefail
: "${ORG:?Set ORG to your Azure DevOps organization URL}"
: "${PROJECT:?Set PROJECT to an Agile project name}"
base=(--org "$ORG" --project "$PROJECT" --detect false)

case "${1:-}" in
  query)
    dir=$(cd "$(dirname "$0")" && pwd)
    az boards query "${base[@]}" --wiql "$(cat "$dir/open-stories.wiql")" -o table
    ;;
  create)
    create_item() {
      local kind=$1 title=$2 id
      shift 2
      id=$(az boards work-item create "${base[@]}" --type "$kind" --title "$title" "$@" --query id -o tsv) || return 1
      [[ $id =~ ^[0-9]+$ ]] || return 1
      echo "$kind #$id  $title" >&2
      echo "$id"
    }
    link_parent() {
      az boards work-item relation add --org "$ORG" --detect false --id "$1" \
        --relation-type parent --target-id "$2" -o none
    }
    epic=$(create_item Epic "Inventory management")
    feature=$(create_item Feature "Stock alerts")
    link_parent "$feature" "$epic"
    story=$(create_item "User Story" "Flag stock below 5 units" \
      --description "As a storekeeper, I want low-stock warnings so I can reorder in time." \
      --fields "Microsoft.VSTS.Scheduling.StoryPoints=3" \
      "Microsoft.VSTS.Common.AcceptanceCriteria=Show Low stock at 4 units. Hide it at 5.")
    link_parent "$story" "$feature"
    task=$(create_item Task "Implement the stock badge" --fields "Microsoft.VSTS.Scheduling.RemainingWork=2")
    link_parent "$task" "$story"
    ;;
  *) echo "Usage: bash lab.sh create|query" >&2; exit 2 ;;
esac
