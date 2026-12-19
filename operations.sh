#!/usr/bin/env bash
set -euo pipefail
# 1. Configure the target project.
ORG="${ORG:-https://dev.azure.com/cloudnautic}"
PROJECT="${PROJECT:-project}"
base=(--org "$ORG" --project "$PROJECT" --detect false)
item=(--org "$ORG" --detect false)
action="${1:-help}"
id="${2:-}"
table='[].{ID:id,Type:fields."System.WorkItemType",Title:fields."System.Title",State:fields."System.State"}'
# 2. Show help before requiring Azure CLI.
if [[ "$action" == help || "$action" == --help ]]; then
  cat <<'HELP'
Usage: bash operations.sh COMMAND [ID] [VALUE]

Inspect:
  list                 List all work items
  open                 List unfinished work
  show ID              Show one item
  links ID             Show relationships

Plan and execute:
  seed EPIC_ID         Create five Issues and five Tasks (run once)
  assign ID EMAIL      Assign a team member
  start ID             Start work
  tag ID TAG           Set tags (replaces existing tags)
  comment ID TEXT      Add a discussion comment
  finish ID            Complete verified work

Cleanup:
  delete ID            Delete one verified item after confirmation
HELP
  exit 0
fi

command -v az >/dev/null || { echo "Install Azure CLI first." >&2; exit 1; }

# 3. List work items or validate the target ID before any item operation.
case "$action" in
  list|open)
    project=$(az devops project show "${base[@]}" --query name -o tsv)
    project=${project//\'/\'\'}
    wiql="SELECT [System.Id], [System.Title], [System.State] FROM WorkItems WHERE [System.TeamProject] = '$project'"
    if [[ "$action" == open ]]; then wiql="$wiql AND [System.State] NOT IN ('Done','Closed','Removed')"; fi
    az boards query "${base[@]}" --wiql "$wiql ORDER BY [System.Id] DESC" --query "$table" -o table
    ;;
  *)
    [[ "$id" =~ ^[0-9]+$ ]] || { echo 'A numeric work item ID is required' >&2; exit 2; }
    actual=$(az boards work-item show "${item[@]}" --id "$id" --query 'fields."System.TeamProject"' -o tsv)
    [[ "$actual" == "$PROJECT" ]] || { echo "Item belongs to $actual, not $PROJECT" >&2; exit 1; }
    # 4. Inspect, update, create child items or delete the selected item.
    case "$action" in
      show) az boards work-item show "${item[@]}" --id "$id" -o json
        ;;
      links) az boards work-item relation list "${item[@]}" --id "$id" -o json
        ;;
      start|finish)
        process=$(az devops project show "${base[@]}" --query capabilities.processTemplate.templateName -o tsv)
        case "$process" in
          Basic) state=Doing; [[ "$action" == start ]] || state=Done ;;
          Agile) state=Active; [[ "$action" == start ]] || state=Closed ;;
          *) echo 'Use the portal for process-specific states.' >&2; exit 1 ;;
        esac
        az boards work-item update "${item[@]}" --id "$id" --state "$state" -o json
        ;;
      tag)
        [[ -n "${3:-}" ]] || { echo "A value is required." >&2; exit 2; }
        az boards work-item update "${item[@]}" --id "$id" --fields "System.Tags=$3" -o json
        ;;
      assign)
        [[ -n "${3:-}" ]] || { echo "A value is required." >&2; exit 2; }
        az boards work-item update "${item[@]}" --id "$id" --assigned-to "$3" -o json
        ;;
      comment)
        [[ -n "${3:-}" ]] || { echo "A value is required." >&2; exit 2; }
        az boards work-item update "${item[@]}" --id "$id" --discussion "$3" -o json
        ;;
      delete)
        az boards work-item show "${item[@]}" --id "$id" \
          --query '{ID:id,Title:fields."System.Title",Type:fields."System.WorkItemType"}' -o json
        read -r -p "Type DELETE to remove item $id: " confirmation
        [[ "$confirmation" == DELETE ]] || { echo "Cancelled."; exit 0; }
        az boards work-item delete --org "$ORG" --id "$id"
        ;;
      seed)
        process=$(az devops project show "${base[@]}" --query capabilities.processTemplate.templateName -o tsv)
        kind=$(az boards work-item show "${item[@]}" --id "$id" --query 'fields."System.WorkItemType"' -o tsv)
        [[ "$process" == Basic && "$kind" == Epic ]] || { echo 'Seed requires a Basic project Epic.' >&2; exit 1; }
        echo 'Creates 5 Issues and 5 Tasks; run once. No automatic rollback.' >&2
        for title in "Restock inventory" "Record sales" "Reject invalid quantities" "Generate inventory report" "Automate unit tests"; do
          issue=$(az boards work-item create "${base[@]}" --type Issue --title "$title" --query id -o tsv)
          echo "Issue #$issue $title"
          az boards work-item relation add "${item[@]}" --id "$issue" --relation-type parent --target-id "$id" -o none
          task=$(az boards work-item create "${base[@]}" --type Task --title "Implement and test: $title" --query id -o tsv)
          echo "Task #$task"
          az boards work-item relation add "${item[@]}" --id "$task" --relation-type parent --target-id "$issue" -o none
        done ;;
      *) echo 'Unknown operation; run help.' >&2; exit 2 ;;
    esac ;;
esac
