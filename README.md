# Azure Boards Lab — Basic, Agile and Scrum

Create and track a stock-alert feature using Azure Boards and the Azure CLI. **This repository defaults to** [cloudnautic/project](https://dev.azure.com/cloudnautic/project), **which was verified as a Basic process project on 19 December 2026.** The script detects your actual process each run.

[Work Items](https://dev.azure.com/cloudnautic/project/_workitems) · [Backlogs](https://dev.azure.com/cloudnautic/project/_backlogs) · [Sprints](https://dev.azure.com/cloudnautic/project/_sprints) · [Queries](https://dev.azure.com/cloudnautic/project/_queries) · [Process settings](https://dev.azure.com/cloudnautic/_settings/process)

## 1. What is Azure Boards?

Azure Boards tracks requirements, issues and tasks from planning through delivery.

| Term | Meaning | Lab example |
| --- | --- | --- |
| Epic | Large business goal | Inventory management |
| Feature | Capability under an epic (Agile/Scrum) | Stock alerts |
| Issue / User Story / Product Backlog Item | Backlog work, depending on process | Flag stock below 5 units |
| Task | Small implementation activity | Implement the stock badge |
| Backlog | Prioritized list of work | Stock-alert work |
| Sprint | Fixed planning period | Sprint 1 |
| Kanban | Visualize flow and limit work in progress | New → Active → Done |

### Supported hierarchies

| Project process | Work item hierarchy | Backlog item |
| --- | --- | --- |
| **Basic (current project)** | **Epic → Issue → Task** | Issue |
| Agile | Epic → Feature → User Story → Task | User Story |
| Scrum | Epic → Feature → Product Backlog Item → Task | Product Backlog Item |

```mermaid
flowchart TB
  A[Epic: Inventory management]
  A --> B[Basic: Issue]
  B --> C[Task: Implement stock badge]
  A --> D[Agile / Scrum: Feature]
  D --> E[User Story / Product Backlog Item]
  E --> F[Task: Implement stock badge]
```

The rule is **low stock when quantity < 5**: quantity 4 displays the warning; quantity 5 does not.

```python
def low_stock(quantity):
    return quantity < 5

assert low_stock(4)
assert not low_stock(5)
```

## 2. Prepare your Mac

Install Git and the [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-macos). Your Azure DevOps account needs project access and permission to create/edit work items.

```bash
git clone https://github.com/atulkamble/AzureBoards.git
cd AzureBoards
az login
az extension add --name azure-devops --upgrade
export ORG="https://dev.azure.com/cloudnautic"
export PROJECT="project"
az devops project show --org "$ORG" --project "$PROJECT" --query name -o tsv
```

If Azure CLI authentication cannot access Azure DevOps, sign in using `az devops login --org "$ORG"` and a securely supplied PAT with Work Items read/write scope. Never paste or commit a PAT into this repository.

### Verify project process

```bash
az devops project show --org "$ORG" --project "$PROJECT" \
  --query capabilities.processTemplate -o json

az devops invoke --org "$ORG" --area wit --resource workitemtypes \
  --route-parameters project="$PROJECT" --api-version 7.1 \
  --query "value[].name" -o table

bash lab.sh check
```

For the current project, the process response contains `"templateName": "Basic"`. Available types include `Epic`, `Issue` and `Task`; **Feature and User Story are not available**.

## 3. Run the lab

```bash
# Read-only check first — safe to run repeatedly
bash lab.sh check

# Creates THREE items for Basic or FOUR for Agile/Scrum
bash lab.sh create

# Read-only query of active Issue/User Story/PBI items
bash lab.sh query

# Show help
bash lab.sh help
```

You may also run `chmod +x lab.sh` followed by `./lab.sh check`, `./lab.sh create` and `./lab.sh query`.

**Important:** Every `create` run creates a new hierarchy (no automatic reuse or rollback). Note the IDs printed on screen. If it fails partway through, inspect existing IDs before rerunning. `check` and `query` do not create work items. The script validates required types *before* creating anything.

For a different project: `ORG=https://dev.azure.com/anotherorg PROJECT=anotherproject bash lab.sh check`.

### Verify created work items

Open [Boards → Work Items](https://dev.azure.com/cloudnautic/project/_workitems). Open the Issue, User Story or PBI and inspect **Links**. Its parent should be the Epic (Basic) or Feature (Agile/Scrum); the Task should be a child.

```bash
# Replace ID with an actual work item number printed by the create command
az boards work-item show --org "$ORG" --id 25 -o table

# Inspect the links on a work item
az boards work-item relation list --org "$ORG" --id 25 -o table
```

The ID 25 above was an Epic created during the earlier failed run, **not** an example of a newly successful full hierarchy.

## 4. Troubleshooting: VS402323 Feature does not exist

Original failure after running `./lab.sh create`:

```text
Epic #25 Inventory management
ERROR: VS402323: Work item type Feature does not exist in project ... or you do not have permission to access it.
```

**Cause:** The old script always created `Epic → Feature → User Story → Task`, but the actual project uses **Basic**. Its available types are `Epic`, `Issue` and `Task`. A second attempt created Epic **#26** and stopped for the same reason.

**Fix:** The updated `lab.sh` automatically selects `Epic → Issue → Task` for Basic and validates the work item types. **Do not change the project to Agile merely to make the script run.** Use a separate Agile training project if the four-level hierarchy is needed.

### Check partial items before cleanup

```bash
az boards work-item show --org "$ORG" --id 25 -o table
az boards work-item show --org "$ORG" --id 26 -o table
```

Only if these are still unwanted, unlinked lab Epics, **manually** delete them. Deletion is not performed by this script:

```bash
az boards work-item delete --org "$ORG" --id 25 --yes
az boards work-item delete --org "$ORG" --id 26 --yes
```

Do not run the deletion commands if the Epics are being used. The script does **not** change the Azure DevOps process, delete work items or reuse old Epics.

### Other errors

| Symptom | What to do |
| --- | --- |
| `./lab.sh` prints help | Run `./lab.sh check`, `create` or `query` |
| `az: command not found` | Install Azure CLI |
| `az boards` is missing | `az extension add --name azure-devops --upgrade` |
| Cannot access project | Check `az login`, `ORG`, `PROJECT` and project permissions |
| Type unavailable | Check `bash lab.sh check` and actual work item types |
| Duplicate Epics | Avoid retrying `create` blindly; inspect the IDs printed on the failed run |
| Query returns no items | Check whether backlog items are completed, or whether you're viewing the intended project |

## 5. Plan Sprint 1

1. In **Project settings → Project configuration → Iterations**, configure a Sprint 1 date range.
2. In **Project settings → Team configuration → Iterations**, select Sprint 1 for the team.
3. Open **Boards → Backlogs** (Issues backlog for Basic, Stories for Agile, backlog items for Scrum). Move the work item into Sprint 1 using the planning pane or edit its Iteration Path.
4. Open **Boards → Sprints → Taskboard**, assign the Task, set remaining hours and update status.

**Capacity example:** 2 developers × 10 days × 6 productive hours/day = 120 available hours before holidays and time off. Task hours and story points are different measures; Basic may not use Story Points.

## 6. Queries, dashboards and delivery plans

- **Query:** `bash lab.sh query` reads [open-stories.wiql](open-stories.wiql) and substitutes the correct backlog type. In the portal go to **Boards → Queries → New query**, choose the appropriate work item type, run and save.
- **Dashboard:** Open **Overview → Dashboards**, create a dashboard and add a Sprint Burndown or query-based widget. Velocity needs enough completed sprint history to be meaningful.
- **Delivery Plans:** Open **Boards → Delivery Plans**, create a plan, select the team's backlog and inspect schedule/dependencies. Availability can depend on installed features and project configuration.

```mermaid
flowchart LR
  A[Ready] --> B[Development]
  B --> C[Review]
  C -->|Tests pass| D[Done]
  C -->|Tests fail| B
```

**Kanban:** A work-in-progress limit helps prevent too many cards from being worked on at once. **Burndown:** Shows work remaining during the sprint. **Velocity:** Measures work completed per sprint across iterations.

## 7. Traceability with GitHub

1. Connect the repo in **Project settings → GitHub connections** if you have permission.
2. Use the actual Azure Boards work item ID in a commit or pull request description, e.g., `AB#27` (replace with your real Issue/Story/PBI ID).
3. Open that work item's Development/Links section to check the association.

**Remember:** Parent/Child describes hierarchy; Predecessor/Successor describes dependency; Area Path describes ownership; Iteration Path describes sprint scheduling.

## 8. Practical checklist

- [ ] Confirm the project process with `bash lab.sh check`.
- [ ] Verify correct Azure DevOps organization and project.
- [ ] Run `bash lab.sh create` **once** and record all generated IDs.
- [ ] Verify parent-child links in Azure Boards.
- [ ] Run `bash lab.sh query` and save a portal query.
- [ ] Assign work to a sprint and track the task.
- [ ] Add a dashboard and connect work items to GitHub.
- [ ] Clean up only your own unused lab work items after verification.

## Microsoft Learn

[Azure Boards documentation](https://learn.microsoft.com/en-us/azure/devops/boards/) · [Work items & processes](https://learn.microsoft.com/en-us/azure/devops/boards/work-items/about-work-items) · [Azure DevOps CLI](https://learn.microsoft.com/en-us/azure/devops/cli/) · [Work item CLI](https://learn.microsoft.com/en-us/cli/azure/boards/work-item) · [Work item links](https://learn.microsoft.com/en-us/cli/azure/boards/work-item/relation)

## 9. Complete inventory application and operations lab

Use your existing Basic hierarchy (Epic 30, Issue 31, Task 32) rather than running create again. IDs are examples from the original lab; substitute your own. The application is an in-memory Python demonstration, not a deployed service.

```bash
git pull origin main
export ORG=https://dev.azure.com/cloudnautic
export PROJECT=project
bash lab.sh check
bash operations.sh help
bash operations.sh list
bash operations.sh open
bash operations.sh show 31
bash operations.sh links 31
bash lab.sh query
```

### Expand the backlog (run once)

```bash
bash operations.sh seed 30
bash operations.sh list
```

This creates five Issues and five child Tasks under existing Epic 30: restocking, sales, validation, reporting and automated tests. Record the printed IDs. No deduplication or rollback is provided.

### Work item operations

| Operation | Command |
| --- | --- |
| List all | `bash operations.sh list` |
| List unfinished | `bash operations.sh open` |
| Inspect | `bash operations.sh show 31` |
| Inspect links | `bash operations.sh links 31` |
| Start | `bash operations.sh start 32` |
| Finish | `bash operations.sh finish 32` |
| Assign | `bash operations.sh assign 32 YOUR_EMAIL` |
| Set tags (replaces existing tags) | `bash operations.sh tag 32 'Inventory; Lab'` |
| Comment | `bash operations.sh comment 32 'Implementation and tests completed'` |
| Delete unwanted item (interactive confirmation) | `bash operations.sh delete ID` |

Basic states: To Do, Doing, Done. Use the actual ID and verify the item before editing. The start/finish helpers support Basic and Agile only.

### Implement and test

```bash
python3 inventory.py --stock 5 --sell 1
python3 -m unittest -v
bash -n lab.sh
bash -n operations.sh
```

Expected demo: SKU-001, quantity 4, low_stock true. Six tests cover restock, sale, threshold, oversell, invalid quantity and report. GitHub Actions runs tests on pushes and pull requests.

### Perform the work in Azure Boards

1. Open Boards → Work Items; inspect Epic 30 and its children.
2. Open Boards → Backlogs → Issues; prioritize the backlog, set descriptions and acceptance criteria (4 units warns, 5 does not).
3. Open Boards → Boards; move Issue 31 from To Do to Doing.
4. Open Project settings → Iterations; configure a sprint, then assign it to the team. Set Issue 31 and Task 32 to the sprint using Iteration Path.
5. Open Boards → Sprints → Taskboard; assign Task 32 and move it to Doing.
6. Connect GitHub under Project settings → GitHub connections (administrator permission required). Create a branch, edit code, test and commit with the actual Azure Boards ID:

```bash
git switch -c feature/inventory-31
# Make a real code or documentation change before committing.
python3 -m unittest -v
git add inventory.py test_inventory.py
git commit -m "Implement inventory improvements AB#31"
git push -u origin feature/inventory-31
```

7. Open a GitHub pull request into main, include AB#31 in the description, inspect CI checks, review and merge when successful.
8. Verify the GitHub link in the Azure Boards item. Move Task 32 and then Issue 31 to Done after acceptance criteria pass.
9. Save an Issues query, add a query chart/dashboard and review sprint progress. Use Delivery Plans for cross-team dependencies.
10. Optionally configure team backlog automation rules where supported; verify parent state changes from the taskboard rather than assuming automatic closure.

### Empty query output

The updated lab query projects nested fields into flat table columns and uses an explicit project name instead of relying on @Project resolution. If still empty, run:

```bash
bash operations.sh list
az boards work-item show --org "$ORG" --id 31 -o json
bash -x lab.sh query
```

No live Azure Boards mutations are performed by GitHub CI. Run the commands locally using your authorized Azure CLI session.

## 10. Numbered execution sequence (existing Basic project)

Run from your Mac with an authorized Azure CLI session. Do not run create again if Epic 30 already exists.

```bash
git pull origin main
export ORG=https://dev.azure.com/cloudnautic
export PROJECT=project
az extension add --name azure-devops --upgrade
bash lab.sh check
bash operations.sh list
bash operations.sh open
bash operations.sh show 30
bash operations.sh show 31
bash operations.sh show 32
bash operations.sh links 31
bash lab.sh query
python3 inventory.py --stock 10 --sell 2
python3 inventory.py --stock 6 --sell 1
python3 inventory.py --stock 5 --sell 1
python3 -m unittest -v
bash -n lab.sh
bash -n operations.sh
```

After checking that the five additional Issues do not already exist, run once:

```bash
bash operations.sh seed 30
bash operations.sh list
bash operations.sh start 32
bash operations.sh tag 32 'Inventory; Lab'
bash operations.sh comment 32 'Inventory implementation and unit tests reviewed'
# Replace with a real project member before running:
# bash operations.sh assign 32 YOUR_EMAIL
# After verifying acceptance criteria:
bash operations.sh finish 32
bash operations.sh show 32
```

### Direct Azure CLI equivalents (Basic)

```bash
az boards work-item show --org "$ORG" --id 31 -o json
az boards work-item relation list --org "$ORG" --id 31 -o json
az boards work-item update --org "$ORG" --id 31 --state Doing
az boards work-item update --org "$ORG" --id 31 --description 'Show warning below five units; hide at five.'
az boards work-item update --org "$ORG" --id 31 --discussion 'Acceptance criteria reviewed'
az boards work-item update --org "$ORG" --id 31 --fields 'System.Tags=Inventory; Lab'
# Only after all required work is complete:
# az boards work-item update --org "$ORG" --id 31 --state Done
```

### Portal exercise checklist

| Step | Portal | Action | Verification |
| --- | --- | --- | --- |
| 1 | Boards > Work Items | Inspect Epic 30, Issue 31, Task 32 | Correct types and titles |
| 2 | Boards > Backlogs | Prioritize Issues | Parent hierarchy visible |
| 3 | Boards > Boards | Move Issue to Doing | State updated |
| 4 | Project settings > Iterations | Create sprint and select it for team | Sprint visible |
| 5 | Work item form | Set Iteration Path and Assigned To | Correct sprint and owner |
| 6 | Boards > Sprints | Move Task to Doing | Taskboard updated |
| 7 | Project settings > GitHub connections | Connect repository | Connection visible |
| 8 | GitHub | Create branch, commit real change, PR with AB#31 | CI passes and work item linked |
| 9 | Boards > Sprints | Complete Task after tests | Done |
| 10 | Boards > Boards | Complete Issue after acceptance | Done |
| 11 | Boards > Queries | Save open Issues query | Completed items excluded |
| 12 | Overview > Dashboards | Add query chart and burndown | Progress visible |
| 13 | Boards > Delivery Plans | Add team backlog and dependencies | Timeline visible |

### Verification record

- User-confirmed live Azure Boards creation: Epic 30, Issue 31, Task 32 (Basic).
- GitHub Actions push run [50479731477](https://github.com/atulkamble/AzureBoards/actions/runs/50479731477): completed successfully for commit d907b83.
- Additional Azure Boards operations require an authenticated Azure DevOps session; they are not claimed as executed by GitHub Actions.
- Cleanup is optional and must target only verified disposable items. Do not delete the working hierarchy.
