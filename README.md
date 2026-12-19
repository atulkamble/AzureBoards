# Azure Boards — Inventory Management Project

Learn Azure Boards by planning, developing, testing and tracking a small Python application. Each step explains the concept, why it matters, how to perform it and how to verify it.

**Project:** [cloudnautic/project](https://dev.azure.com/cloudnautic/project) | **Process:** Basic | **Code:** Python (no external dependencies)

## 1. Understand Azure Boards

Azure Boards is the Azure DevOps service for planning and tracking work throughout software delivery.

| Concept | Definition | Example |
|---|---|---|
| Epic | Large business objective | Inventory management |
| Feature | Capability under an Epic in Agile/Scrum | Stock alerts |
| Issue | Backlog work item in Basic | Flag stock below 5 units |
| User Story | User requirement in Agile | As a storekeeper, I want a warning |
| Task | Implementation activity | Implement stock badge |
| Backlog | Prioritized list of work | Inventory requirements |
| Sprint | Time-boxed development iteration | Sprint 1 |
| Kanban | Visual workflow with work-in-progress limits | To Do → Doing → Done |
| Area Path | Product/team ownership classification | project |
| Iteration Path | Scheduling classification | project\\Sprint 1 |

| Process | Hierarchy |
|---|---|
| Basic (our project) | Epic → Issue → Task |
| Agile | Epic → Feature → User Story → Task |
| Scrum | Epic → Feature → Product Backlog Item → Task |

```mermaid
flowchart LR
 A[Requirement] --> B[Backlog]
 B --> C[Sprint planning]
 C --> D[Development]
 D --> E[Testing and PR]
 E --> F[Done]
 F --> G[Dashboard and review]
```

## 2. Understand the project requirement

Build an inventory application that adds stock, records sales, rejects invalid quantities, reports inventory and flags low stock below five units.

| Initial stock | Sold | Remaining | Warning |
|---:|---:|---:|---|
| 10 | 2 | 8 | No |
| 6 | 1 | 5 | No |
| 5 | 1 | 4 | Yes |

Acceptance criteria: show warning at 4; hide at 5; reject overselling without changing stock.

```mermaid
flowchart TD
 A[Epic: Inventory management] --> B[Issue: Low stock alert]
 A --> C[Issue: Restock]
 A --> D[Issue: Record sales]
 A --> E[Issue: Validate quantities]
 A --> F[Issue: Report]
 A --> G[Issue: Automated tests]
 B --> H[Task: Implement stock badge]
 C --> I[Task: Implement and test restock]
 D --> J[Task: Implement and test sales]
 E --> K[Task: Implement and test validation]
 F --> L[Task: Implement and test report]
 G --> M[Task: Automate tests]
```

## 3. Set up the environment

Install Git, Python 3 and [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-macos). Use an account with work item read/write permissions.

```bash
# New checkout only
git clone https://github.com/atulkamble/AzureBoards.git
cd AzureBoards
# Existing checkout: git pull origin main
git --version
python3 --version
az version
az login
az extension add --name azure-devops --upgrade
export ORG=https://dev.azure.com/cloudnautic
export PROJECT=project
az devops project show --org "$ORG" --project "$PROJECT" --query name -o tsv
```

If Azure DevOps authentication fails, use `az devops login --org "$ORG"` with a securely supplied PAT (Work Items read/write and sufficient project read access). Never commit credentials.

## 4. Verify the project process

A process defines available work item types and states. Basic does not contain Feature or User Story.

```bash
az devops project show --org "$ORG" --project "$PROJECT" --query capabilities.processTemplate -o json
az devops invoke --org "$ORG" --area wit --resource workitemtypes --route-parameters project="$PROJECT" --api-version 7.1 --query "value[].name" -o table
bash lab.sh check
```

Expected: Basic; Epic → Issue → Task. The script also supports standard Agile and Scrum.

## 5. Create and inspect the hierarchy

**Existing lab:** Epic 30, Issue 31 and Task 32 were successfully created. Do not recreate them. New learners only: run `bash lab.sh create` once and record the generated IDs. Each run creates new items; no automatic rollback.

Portal: [Boards → Work Items](https://dev.azure.com/cloudnautic/project/_workitems) → New Work Item → Epic → add child Issue → add child Task. Choose either portal or CLI creation, not both.

```bash
bash operations.sh list
bash operations.sh show 30
bash operations.sh show 31
bash operations.sh show 32
bash operations.sh links 31
```

Direct CLI examples for a NEW hierarchy (alternative to lab.sh create, not additional commands for the existing lab):

```bash
EPIC=$(az boards work-item create --org "$ORG" --project "$PROJECT" --type Epic --title "Inventory management" --query id -o tsv)
ISSUE=$(az boards work-item create --org "$ORG" --project "$PROJECT" --type Issue --title "Flag stock below 5 units" --query id -o tsv)
TASK=$(az boards work-item create --org "$ORG" --project "$PROJECT" --type Task --title "Implement stock badge" --query id -o tsv)
az boards work-item relation add --org "$ORG" --id "$ISSUE" --relation-type parent --target-id "$EPIC"
az boards work-item relation add --org "$ORG" --id "$TASK" --relation-type parent --target-id "$ISSUE"
```

Verify Links on Issue 31: parent Epic 30, child Task 32. Parent/Child describes scope; Predecessor/Successor describes dependencies.

## 6. Build and prioritize the backlog

A backlog orders work by priority. Open [Backlogs](https://dev.azure.com/cloudnautic/project/_backlogs), select Issues and reorder them. Expand the existing Epic only if these five Issues do not already exist:

```bash
bash operations.sh seed 30
bash operations.sh list
```

Creates five Issues and five Tasks. Record IDs; run once. Set descriptions and acceptance criteria on each Issue.

```bash
az boards work-item update --org "$ORG" --id 31 --description "Show warning below five units; hide at five."
```

## 7. Plan Sprint 1

A sprint is a fixed period for delivering selected backlog work.

1. Project settings → Project configuration → Iterations → create Sprint 1 and choose dates.
2. Team configuration → Iterations → select Sprint 1.
3. Boards → Backlogs → Planning pane → move selected Issues to Sprint 1.
4. Set the same Iteration Path on child Tasks; open [Sprints](https://dev.azure.com/cloudnautic/project/_sprints).
5. Set team capacity where available and assign Tasks. Example: two developers × ten days × six hours = 120 hours before leave.

Optional CLI after the iteration exists (replace path if different):

```bash
az boards work-item update --org "$ORG" --id 31 --iteration "$PROJECT\\Sprint 1"
az boards work-item update --org "$ORG" --id 32 --iteration "$PROJECT\\Sprint 1"
```

## 8. Assign and start work

Open [Boards](https://dev.azure.com/cloudnautic/project/_boards). Basic states are To Do, Doing, Done. Move Issue 31 to Doing and Task 32 to Doing on the sprint taskboard.

```bash
bash operations.sh start 31
bash operations.sh start 32
# Replace YOUR_EMAIL with an actual project member
# bash operations.sh assign 32 YOUR_EMAIL
bash operations.sh tag 32 "Inventory; Lab"
bash operations.sh comment 32 "Implementation started"
```

Tags command replaces existing tags. Verify Assigned To, State, Tags and Discussion on the work item. WIP limits help teams finish work before starting more.

## 9. Connect GitHub and develop

Traceability connects requirements to commits and pull requests.

1. Project settings → GitHub connections → authorize GitHub → select atulkamble/AzureBoards (administrator permission required).
2. Create a feature branch and inspect the existing implementation.
3. Make a real improvement and test before committing.

```bash
git switch -c feature/inventory-31
cat inventory.py
cat test_inventory.py
python3 inventory.py --stock 10 --sell 2
python3 inventory.py --stock 6 --sell 1
python3 inventory.py --stock 5 --sell 1
```

| File | Purpose |
|---|---|
| inventory.py | In-memory stock, sale, validation, reporting |
| test_inventory.py | Six unit tests |
| lab.sh | Process-aware hierarchy and query |
| operations.sh | Work item management |
| open-stories.wiql | Query template |
| .github/workflows/ci.yml | Automated CI |

The project is an in-memory demonstration, not a persistent database or deployed web application.

## 10. Test, review and merge

```bash
python3 -m unittest -v
bash -n lab.sh
bash -n operations.sh
# After making a real change:
git add inventory.py test_inventory.py
git commit -m "Improve inventory AB#31"
git push -u origin feature/inventory-31
```

Open [Pull Requests](https://github.com/atulkamble/AzureBoards/pulls), create PR into main, include AB#31 in description, review [Actions](https://github.com/atulkamble/AzureBoards/actions) and merge after checks pass. Replace 31 with your actual Issue ID. Verify Development links in Azure Boards.

```mermaid
flowchart LR
 A[Commit] --> B[GitHub Actions]
 B --> C[Unit tests and Bash checks]
 C --> D[PR review]
 D --> E[Merge]
 E --> F[Verify linked work item]
```

## 11. Complete work

Only after acceptance criteria and review pass:

```bash
bash operations.sh comment 32 "Implementation and tests reviewed"
bash operations.sh finish 32
bash operations.sh show 32
# After all child work and acceptance criteria are complete:
bash operations.sh finish 31
```

Verify Done in the taskboard and board. Parent state may require manual update. Optional: configure team backlog automation rules where supported and test on disposable items.

## 12. Query and filter work

WIQL is Work Item Query Language. A query saves reusable criteria; a filter narrows a view.

```bash
bash operations.sh list
bash operations.sh open
bash lab.sh query
az boards query --org "$ORG" --project "$PROJECT" --wiql "SELECT [System.Id], [System.Title], [System.State] FROM WorkItems WHERE [System.TeamProject] = 'project' AND [System.WorkItemType] = 'Issue' AND [System.State] <> 'Done'" --query '[].{ID:id,Title:fields."System.Title",State:fields."System.State"}' -o table
```

Portal: [Queries](https://dev.azure.com/cloudnautic/project/_queries) → New query → Work Item Type = Issue; State <> Done → Run → Save as Open Issues. Verify completed items disappear.

## 13. Dashboards and delivery plans

[Dashboards](https://dev.azure.com/cloudnautic/project/_dashboards) → New dashboard → Edit → add query chart/tile and sprint burndown where available.

| Metric | Meaning |
|---|---|
| Burndown | Remaining work over time |
| Velocity | Completed work per sprint; requires history |
| WIP | Work currently in progress |
| Capacity | Available team effort |

Boards → Delivery Plans → New plan → select team backlog and inspect scheduled work. Add a Predecessor link between two Issues to demonstrate dependency tracking.

## 14. Command reference

| Operation | Command |
|---|---|
| Help | bash lab.sh help |
| Check | bash lab.sh check |
| Create new hierarchy | bash lab.sh create |
| Expand existing Epic | bash operations.sh seed 30 |
| List | bash operations.sh list |
| Open items | bash operations.sh open |
| Query backlog | bash lab.sh query |
| Show | bash operations.sh show 31 |
| Links | bash operations.sh links 31 |
| Start | bash operations.sh start 32 |
| Assign | bash operations.sh assign 32 YOUR_EMAIL |
| Tag | bash operations.sh tag 32 "Inventory; Lab" |
| Comment | bash operations.sh comment 32 "Reviewed" |
| Finish | bash operations.sh finish 32 |
| Delete disposable item | bash operations.sh delete ID |
| Operations help | bash operations.sh help |

Start/finish helpers support Basic and Agile; use portal for other process-specific states.

## 15. Troubleshooting and optional cleanup

| Problem | Solution |
|---|---|
| VS402323 Feature does not exist | Basic lacks Feature; use process-aware script |
| Empty query | Use operations.sh list, inspect Issue directly, debug query |
| Duplicate items | Do not rerun create/seed blindly |
| Access denied | Verify authentication and project permissions |
| Missing CLI extension | az extension add --name azure-devops --upgrade |

```bash
bash -x lab.sh query
az boards work-item show --org "$ORG" --id 31 -o json
bash operations.sh show 25
bash operations.sh show 26
```

IDs 25 and 26 were partial Epics from earlier failed runs. Only after verifying they are unused and disposable, optionally run `bash operations.sh delete 25` and `bash operations.sh delete 26`. Never delete the working hierarchy merely to repeat the lab.

## 16. Final verification

- [ ] Understand process, hierarchy, backlog and sprint.
- [ ] Verify work item links and prioritize backlog.
- [ ] Schedule and assign work.
- [ ] Run application and tests.
- [ ] Verify CI and PR traceability.
- [ ] Complete accepted work.
- [ ] Save query and review dashboard.

**Verified:** Epic 30, Issue 31, Task 32 created by user; [CI run 50479731477](https://github.com/atulkamble/AzureBoards/actions/runs/50479731477) succeeded for commit d907b83. Remaining live Azure operations require an authenticated session. GitHub CI does not modify Azure Boards.

## References

[Azure Boards](https://learn.microsoft.com/en-us/azure/devops/boards/) · [Work item CLI](https://learn.microsoft.com/en-us/cli/azure/boards/work-item) · [GitHub integration](https://learn.microsoft.com/en-us/azure/devops/boards/github/link-to-from-github)
