#!/usr/bin/env bash
set -euo pipefail

# 1. Configure the target organization and project.
ORG="${ORG:-https://dev.azure.com/cloudnautic}"
PROJECT="${PROJECT:-project}"
base=(--org "$ORG" --project "$PROJECT" --detect false)
dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# 2. Explain available commands.
usage() {
  cat <<'HELP'
Usage: ./lab.sh check|create|query|help
  check   Verify project process and available work item types (read-only)
  create  Create a linked stock-alert hierarchy (creates real work items)
  query   List active Issues (Basic), User Stories (Agile) or PBIs (Scrum)
  help    Show this help

Optional: ORG=https://dev.azure.com/myorg PROJECT=myproject ./lab.sh check
NOTE: Each create run creates new work items. It does not reuse previous IDs.
HELP
}

if [[ "${1:-help}" == help || "${1:-}" == --help || -z "${1:-}" ]]; then usage; exit 0; fi

# 3. Check prerequisites and discover the project process.
command -v az >/dev/null || { echo "ERROR: Install Azure CLI first." >&2; exit 1; }
process=$(az devops project show "${base[@]}" --query capabilities.processTemplate.templateName -o tsv) || {
  echo "ERROR: Cannot access $ORG / $PROJECT. Check login, organization, project and permissions." >&2
  exit 1
}
case "$process" in
  Basic) types=(Epic Issue Task); backlog=Issue ;;
  Agile) types=(Epic Feature "User Story" Task); backlog="User Story" ;;
  Scrum) types=(Epic Feature "Product Backlog Item" Task); backlog="Product Backlog Item" ;;
  *)
    echo "ERROR: Unsupported process '$process'. This lab supports Basic, Agile and Scrum." >&2
    exit 1 ;;
esac

# 4. Verify that all required work item types exist before creating anything.
available=$(az devops invoke --org "$ORG" --area wit --resource workitemtypes \
    --route-parameters "project=$PROJECT" --api-version 7.1 \
    --query "value[].name" -o tsv) || { echo "ERROR: Cannot list work item types." >&2; exit 1; }
for kind in "${types[@]}"; do
  if ! grep -Fxq "$kind" <<< "$available"; then
    echo "ERROR: '$kind' is unavailable in '$PROJECT' ($process) or access is denied." >&2
    exit 1
  fi
done

# 5. Reusable helpers: create an item and link it to its parent.
# Only the numeric ID goes to stdout; progress goes to stderr.
create_item() {
  local kind=$1 title=$2 id
  shift 2
  id=$(az boards work-item create "${base[@]}" --type "$kind" --title "$title" "$@" --query id -o tsv)
  [[ "$id" =~ ^[0-9]+$ ]] || { echo "ERROR: No valid ID returned for $kind." >&2; return 1; }
  echo "$kind #$id — $title" >&2
  printf '%s\n' "$id"
}
link_parent() {
  az boards work-item relation add --org "$ORG" --detect false --id "$1" \
    --relation-type parent --target-id "$2" -o none
}
# 6. Execute the requested operation.
case "$1" in
  check)
    echo "Organization: $ORG"
    echo "Project: $PROJECT"
    echo "Process: $process"
    printf 'Hierarchy: %s' "${types[0]}"
    for ((i=1; i<${#types[@]}; i++)); do
      printf ' -> %s' "${types[i]}"
    done
    printf '\n'
    echo "All required work item types are available."
    ;;
  query)
    # The WIQL template uses @Project to restrict results to the selected project.
    wiql=$(cat "$dir/open-stories.wiql")
    wiql="${wiql//__BACKLOG_TYPE__/$backlog}"
    project_name=$(az devops project show "${base[@]}" --query name -o tsv)
    project_name=${project_name//\'/\'\'}
    wiql=${wiql//@Project/\'$project_name\'}
    az boards query "${base[@]}" --wiql "$wiql" --query '[].{ID:id,Title:fields."System.Title",State:fields."System.State"}' -o table
    ;;
  create)
    echo "Creating $process hierarchy in $ORG / $PROJECT" >&2
    echo "WARNING: Every run creates NEW work items. Run only once per lab." >&2
    # Create the parent first, then the requirement and its implementation task.
    epic=$(create_item Epic "Inventory management")
    if [[ "$process" == Basic ]]; then
      issue=$(create_item Issue "Flag stock below 5 units" \
    --description "As a storekeeper, I want a warning below five units. Accept: display at four, hide at five.")
      link_parent "$issue" "$epic"
      task=$(create_item Task "Implement the stock badge")
      link_parent "$task" "$issue"
    else
      feature=$(create_item Feature "Stock alerts")
      link_parent "$feature" "$epic"
      story=$(create_item "$backlog" "Flag stock below 5 units" \
    --description "As a storekeeper, I want low-stock warnings so I can reorder in time.")
      link_parent "$story" "$feature"
      task=$(create_item Task "Implement the stock badge")
      link_parent "$task" "$story"
    fi
    echo "Created hierarchy successfully. Run ./lab.sh query to view active backlog items."
    ;;
  *) usage >&2; exit 2 ;;
esac
