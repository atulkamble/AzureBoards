# Azure Boards — Inventory Management Project

Learn Azure Boards by planning, developing, testing and tracking a small Python application. Each step explains the concept, why it matters, how to perform it and how to verify it.

**Project:** [cloudnautic/project](https://dev.azure.com/cloudnautic/project) | **Process:** Basic | **Code:** Python (no external dependencies)

## Quick start — scripts in execution order

Run from the repository directory. Use your actual work item IDs; 30, 31 and 32 are examples from the existing project.

| Phase | Command | What it does |
|---|---|---|
| Learn | `bash lab.sh help` | Show lab commands |
| Learn | `bash operations.sh help` | Show management commands |
| Check | `bash lab.sh check` | Verify project and process |
| Create | `bash lab.sh create` | Create hierarchy once for a new lab |
| Inspect | `bash operations.sh list` | Find actual IDs |
| Plan | `bash operations.sh seed 30` | Expand Basic backlog once |
| Start | `bash operations.sh start 32` | Move Task to Doing |
| Test | `python3 -m unittest -v` | Verify application |
| Finish | `bash operations.sh finish 32` | Complete verified Task |
| Report | `bash lab.sh query` | List active requirements |
| Cleanup | `bash operations.sh delete 32` | Inspect and confirm deletion of a lab Task |

Before running scripts, check syntax:

```bash
bash -n lab.sh
bash -n operations.sh
bash lab.sh help
bash operations.sh help
```

Do not run create or seed again if the items already exist. Delete only recorded lab items, children before parents. The delete operation requires typing DELETE.

## Learning sequence

Understand → Configure → Create → Plan → Assign → Develop → Test → Complete → Monitor.

For each lesson, read the definition, follow the portal or CLI instructions, and verify the result before proceeding. Use the existing IDs 30/31/32 only in the original project; other learners must substitute their own IDs.

## 1. Understand Azure Boards

### In simple words

Think of Azure Boards as a shared digital to-do list for a software team. Everyone can see what needs to be done, who is doing it and what is finished.

**Practical example:** A shop needs an inventory application. The team uses Boards to track its development, not to run the shop application.

### Theory — points to remember

- Azure Boards supports Agile project planning and work tracking; it does not build or deploy applications.
- Azure Boards, Repos, Pipelines, Test Plans and Artifacts are separate Azure DevOps services.
- Basic, Agile and Scrum define different work item types and workflows.

**Steps to follow:** Open the project, select Boards, then inspect Work Items, Boards, Backlogs, Sprints and Queries. Identify the difference between a requirement, a task and a sprint before creating anything.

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

### Azure DevOps service architecture

```mermaid
flowchart LR
  U[Development team] --> B[Azure Boards: planning]
  U --> R[GitHub or Azure Repos: code]
  R --> P[GitHub Actions or Azure Pipelines: CI]
  B -. Work item references .-> R
  P --> T[Test results]
  T --> U
  B --> D[Queries and dashboards]
```

### Run these commands and check the result

Run after installing the relevant prerequisite in Step 3; otherwise defer this check.

```bash
az version
```

## 2. Understand the project requirement

### In simple words

Imagine a shopkeeper who wants a warning when fewer than five products remain. We turn that request into small pieces of work.

**Practical example:** If four products remain, show a warning. If five remain, do not show it.

### Theory — points to remember

- Functional requirements describe what the application must do.
- Acceptance criteria define measurable conditions for accepting work.
- A requirement should be broken into small, testable tasks.

**Steps to follow:** Identify the business goal, list the six requirements, split each into implementation tasks, and write measurable acceptance criteria. Use the table below to verify the stock-alert boundary.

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

### Run these commands and check the result

Run after installing the relevant prerequisite in Step 3; otherwise defer this check.

```bash
python3 --version
```

## 3. Set up the environment

### In simple words

First prepare your workspace. An organization is like a company, a project is like a department's workspace, and a team is the group doing the work.

**Practical example:** Use an existing project or create a separate practice project. Install tools and sign in before running Azure commands.

### Theory — points to remember

- An organization contains projects; a project contains teams and development resources.
- Azure CLI is a command-line interface; the azure-devops extension adds Azure DevOps commands.
- Authentication verifies identity; authorization determines permitted actions.

### Create or select an Azure DevOps project

1. Sign in at https://dev.azure.com/ and create an organization if you do not already have one.
2. Select New project → enter a unique name (for example, inventory-lab) → Private → Advanced → Git → Basic → Create.
3. Open Project settings → Overview and verify the process is Basic.
4. For the existing cloudnautic/project lab, skip project creation. Never delete a shared project.
5. Record the organization, project, whether you created it, and the team name. Set ORG and PROJECT below to match your chosen project.

### Resource tracking

Keep a local record of every resource created during this exercise. Record the actual IDs, not just the examples.

| Resource | Record | Cleanup order |
|---|---|---|
| Organization/project | Name; new or existing | Last, only if dedicated |
| Epic, Issues, Tasks | IDs and titles | Tasks → Issues → Epic |
| Sprint | Iteration path | After work items |
| GitHub connection | Repository and connection | After reviewing linked work |
| Branch and PR | Branch name and PR number | After review |
| Query, dashboard, delivery plan | Names and ownership | Before work items |

### Install and authenticate

Run each command in order; stop on errors. For a new dedicated project, after authentication you may create it using the following alternative to the portal (do not run both):

```bash
# Optional new project only; choose a unique name
# az devops project create --org "$ORG" --name inventory-lab --process Basic --source-control git --visibility private
```



**Steps to follow:** Install prerequisites → clone (or update) the repository → sign in → install the extension → set organization and project → verify access. Run each command separately and stop if it fails.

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

### Organization and project structure

```mermaid
flowchart TD
  O[Azure DevOps organization] --> P[Basic project]
  P --> T[Team]
  P --> A[Area paths]
  P --> I[Iteration paths]
  T --> B[Team backlog and board]
  A -. Scope .-> B
  I -. Schedule .-> B
```

### Setup command reference

| Command | Purpose |
|---|---|
| `brew install azure-cli` | Install Azure CLI on macOS if Homebrew is installed |
| `az login` | Authenticate |
| `az extension add --name azure-devops --upgrade` | Install or update extension |
| `az devops configure --defaults organization="$ORG" project="$PROJECT"` | Set CLI defaults |

```bash
az devops configure --defaults organization="$ORG" project="$PROJECT"
az devops project list --org "$ORG" --query 'value[].name' -o table
az devops team list --org "$ORG" --project "$PROJECT" -o table
```

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
az devops project show --org "$ORG" --project "$PROJECT" --query name -o tsv
```

## 4. Verify the project process

### In simple words

A process is a rulebook that decides what kinds of work you can create and how you track progress.

**Practical example:** This lab uses Basic because it has only three main levels: Epic, Issue and Task.

### Theory — points to remember

- Basic uses Epic, Issue and Task; Agile adds Feature and User Story; Scrum uses Product Backlog Item.
- A process controls work item types, fields and workflow states.
- Always verify the process before creating work items.

**Steps to follow:** Open Organization settings → Process → Basic → Projects; confirm the target project. Run the commands below to independently verify the process and supported work item types. Do not change the process for this lab.

A process defines available work item types and states. Basic does not contain Feature or User Story.

```bash
az devops project show --org "$ORG" --project "$PROJECT" --query capabilities.processTemplate -o json
az devops invoke --org "$ORG" --area wit --resource workitemtypes --route-parameters project="$PROJECT" --api-version 7.1 --query "value[].name" -o table
bash lab.sh check
```

Expected: Basic; Epic → Issue → Task. The script also supports standard Agile and Scrum.

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash lab.sh check
```

## 5. Create and inspect the hierarchy

### In simple words

An Epic is the big goal, an Issue is one requirement, and a Task is a small action needed to finish that requirement.

**Practical example:** Create the parent first, then its children. Write down the IDs returned by Azure; they are like ticket numbers.

### Theory — points to remember

- A work item has a unique ID, title, type, state and history.
- Parent/Child links represent decomposition; Related links represent associations; Predecessor/Successor links represent dependencies.
- Completing a child does not necessarily close its parent automatically.

**Definition:** A work item is a record of planned or completed work. A parent-child link organizes work into a hierarchy.

**Portal implementation (new lab only):**
1. Boards → Work Items → New Work Item → Epic. Enter Inventory management and save.
2. Open the Epic → Links → Add link → New item → Child → Issue. Enter Flag stock below 5 units and save.
3. Open the Issue → Links → Add link → New item → Child → Task. Enter Implement stock badge and save.
4. Open the Issue's Links tab and verify both relationships. For an existing lab, inspect the items instead of creating them.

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

### Work item creation sequence

```mermaid
sequenceDiagram
  actor User
  participant CLI as Portal or Azure CLI
  participant Boards as Azure Boards
  User->>CLI: Create Epic
  CLI->>Boards: Save Epic
  Boards-->>CLI: Epic ID
  User->>CLI: Create Issue and Task
  CLI->>Boards: Save items and parent links
  Boards-->>CLI: Issue and Task IDs
  User->>CLI: Inspect links
  CLI->>Boards: Read work item relationships
  Boards-->>User: Verified hierarchy
```

### Work item fields and links

| Field / link | Purpose | Example |
|---|---|---|
| Title | Short description | Flag low stock |
| Description | Requirement details | Warn below five units |
| Assigned To | Responsible person | Team member |
| State | Progress | Doing |
| Parent | Higher-level item | Epic 30 |
| Related | Non-hierarchical association | Related Issue |

```bash
az boards work-item show --org "$ORG" --id 31 --query 'fields."System.Title"' -o tsv
az boards work-item relation list --org "$ORG" --id 31 -o json
```

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash operations.sh list
bash operations.sh links 31
```

## 6. Build and prioritize the backlog

### In simple words

The backlog is your waiting list of work. Put important work near the top and break large requests into manageable tasks.

**Practical example:** For the shop, stock alerts, sales and reporting are separate requirements.

### Theory — points to remember

- A product backlog is an ordered list of requirements; a sprint backlog contains selected iteration work.
- Backlog refinement clarifies requirements, priorities and estimates.
- Priority and effort are different: important work is not necessarily large.

**Steps to follow:** Open Boards → Backlogs → Issues; inspect the existing hierarchy; create missing Issues using the seed command OR the portal; add child Tasks; drag higher-priority Issues to the top; open each Issue and enter its description and expected result. Verify the Epic relationship.

A backlog orders work by priority. Open [Backlogs](https://dev.azure.com/cloudnautic/project/_backlogs), select Issues and reorder them. Expand the existing Epic only if these five Issues do not already exist:

```bash
bash operations.sh seed 30
bash operations.sh list
```

Creates five Issues and five Tasks. Record IDs; run once. Set descriptions and acceptance criteria on each Issue.

```bash
az boards work-item update --org "$ORG" --id 31 --description "Show warning below five units; hide at five."
```

### Backlog refinement flow

```mermaid
flowchart LR
  A[Business requirement] --> B[Create Issue]
  B --> C[Acceptance criteria]
  C --> D[Split into Tasks]
  D --> E[Prioritize]
  E --> F[Ready for sprint]
```

### Backlog planning table

| Requirement | Child task | Acceptance check |
|---|---|---|
| Low stock | Implement alert | 4 warns; 5 does not |
| Restock | Add inventory | Quantity increases |
| Sales | Record sale | Quantity decreases |
| Validation | Reject invalid input | Stock unchanged on rejection |
| Reporting | Generate report | Current stock displayed |
| Testing | Automate tests | All tests pass |

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash operations.sh list
bash operations.sh open
```

## 7. Plan Sprint 1

### In simple words

A sprint is a short period in which the team agrees to finish selected work.

**Practical example:** Choose dates, check how much time people have, and assign only the work they can reasonably finish.

### Theory — points to remember

- A sprint is a time-boxed iteration; an iteration path assigns work to a schedule.
- Area Path classifies ownership; Iteration Path classifies scheduling.
- Capacity measures available effort, while velocity measures completed work across sprints.

**Definition:** Capacity is the available effort of team members during a sprint. Iteration Path identifies the sprint assigned to a work item.

**Before starting:** Ensure the team and backlog exist. Select a future sprint date range suitable for your class.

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

### Sprint planning flow

```mermaid
flowchart TD
  A[Prioritized backlog] --> B[Create iteration]
  B --> C[Select iteration for team]
  C --> D[Check capacity]
  D --> E[Assign Issues and Tasks to sprint]
  E --> F[Sprint taskboard]
  F --> G[Daily progress review]
```

### Iteration commands

Use these read-only commands to inspect scheduling before assigning work.

```bash
az boards iteration project list --org "$ORG" --project "$PROJECT" -o json
az devops team list --org "$ORG" --project "$PROJECT" -o table
# Optional: substitute actual team name
# az boards iteration team list --org "$ORG" --project "$PROJECT" --team "project Team" -o table
```

| Planning field | Example |
|---|---|
| Sprint | Sprint 1 |
| Duration | Two weeks |
| Capacity | 120 hours before leave (example) |
| Deliverable | Inventory alert and tests |

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
az boards iteration project list --org "$ORG" --project "$PROJECT" -o json
az boards work-item show --org "$ORG" --id 31 --query 'fields."System.IterationPath"' -o tsv
```

## 8. Assign and start work

### In simple words

Move a work item from To Do to Doing when someone starts it, and to Done when the work is verified.

**Practical example:** Assigning a task tells everyone who is responsible. Comments explain progress; tags make items easier to find.

### Theory — points to remember

- Kanban visualizes work flow; WIP limits help reduce multitasking.
- Basic workflow states are To Do, Doing and Done.
- Assignment identifies responsibility; tags support classification; discussion and history provide traceability.

**Definition:** State represents progress; Assigned To identifies the owner; Tags classify items; Discussion records updates.

**Portal steps:** Open Issue → set Assigned To to a real team member → set State to Doing → add tags → save → add a discussion comment. Repeat for its Task in Sprints → Taskboard. Check that the card appears in the correct column.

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

### Basic work item state flow

```mermaid
stateDiagram-v2
  [*] --> ToDo
  ToDo --> Doing: Start work
  Doing --> Done: Verify completion
  Doing --> ToDo: Return to backlog
  Done --> Doing: Reopen if needed
```

### Direct CLI operations (existing Basic lab)

Verify IDs before modifying. Replace the example assignee with a real team member.

```bash
az boards work-item update --org "$ORG" --id 32 --state Doing
az boards work-item update --org "$ORG" --id 32 --fields "System.Tags=Inventory; Lab"
az boards work-item update --org "$ORG" --id 32 --discussion "Development started"
# az boards work-item update --org "$ORG" --id 32 --assigned-to YOUR_EMAIL
az boards work-item show --org "$ORG" --id 32 --query 'fields."System.State"' -o tsv
```

| State | Meaning | Next action |
|---|---|---|
| To Do | Planned | Assign and start |
| Doing | In progress | Implement and test |
| Done | Completed | Verify acceptance |

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash operations.sh show 32
```

## 9. Connect GitHub and develop

### In simple words

Boards tells us what to build; GitHub stores the code that we build. A branch lets us make changes without immediately changing the main version.

**Practical example:** Use the actual work item ID in the AB reference so the team can find the reason for a code change.

### Theory — points to remember

- GitHub stores source code; Azure Boards tracks the work behind code changes.
- A branch isolates development from main; a commit records a snapshot.
- AB#ID references associate commits or pull requests with work items when integration is configured.

**Definition:** A branch isolates changes; a commit records a change; traceability links the change to a requirement.

**Expected result:** The repository appears under GitHub connections and the local branch contains the inventory source and tests.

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

### Inventory application architecture

```mermaid
flowchart LR
  U[User] --> C[Python CLI]
  C --> V[Validate inputs]
  V --> I[Inventory class]
  I --> S[In-memory stock dictionary]
  I --> L[Low-stock rule: below 5]
  S --> R[JSON report]
  L --> R
  R --> U
  T[Unit tests] -. Validate .-> I
```

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
git status
python3 inventory.py --stock 5 --sell 1
```

## 10. Test, review and merge

### In simple words

Tests check whether the program behaves as expected. A pull request lets someone review changes before they enter main.

**Practical example:** Run the inventory tests locally, push a real change and check the automated test result before merging.

### Theory — points to remember

- Unit tests validate individual behaviors; CI runs automated checks on changes.
- A pull request enables review before merging.
- CI success does not automatically mean the business requirement is accepted or the application is deployed.

**Definition:** A unit test checks a small behavior; CI automatically validates changes; a pull request proposes merging a branch.

**Steps to follow:** Run the tests → make and test a real change → commit with the work item reference → push → open PR → wait for CI → review → merge. Do not merge a failing change.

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

### Development and CI sequence

```mermaid
sequenceDiagram
  actor Dev as Developer
  participant B as Azure Boards
  participant G as GitHub
  participant CI as GitHub Actions
  Dev->>B: Start assigned Task
  Dev->>G: Push branch with AB reference
  G->>CI: Trigger checks
  CI-->>G: Test results
  Dev->>G: Open and review PR
  Dev->>G: Merge after checks pass
  Dev->>B: Verify link and acceptance
  Dev->>B: Complete Task and Issue
```

### Test and Git command reference

| Command | Purpose |
|---|---|
| `git status` | Inspect changed files |
| `git diff` | Review unstaged changes |
| `python3 -m unittest -v` | Run all unit tests |
| `bash -n lab.sh` | Validate shell syntax |
| `bash -n operations.sh` | Validate operations script syntax |
| `git log -5 --oneline` | Review recent commits |

```bash
git status
git diff
python3 -m unittest -v
bash -n lab.sh
bash -n operations.sh
git log -5 --oneline
```

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
python3 -m unittest -v
bash -n lab.sh
bash -n operations.sh
git log -1 --oneline
```

## 11. Complete work

### In simple words

Finishing a task means its implementation has been checked. Finishing an Issue means its requirement has been satisfied.

**Practical example:** A successful test alone is not enough if the requirement has other unfinished tasks.

### Theory — points to remember

- Acceptance criteria are specific to a requirement; a Definition of Done is a shared quality standard.
- Close a Task after its work is verified; close an Issue after its acceptance criteria and required child work are complete.
- Done is a workflow state, not deletion.

**Definition:** Acceptance criteria are observable conditions that must be met before accepting a requirement.

**Portal steps:** Open Sprints → Taskboard → move the verified Task to Done → open its parent Issue → verify all child work and acceptance criteria → set Issue to Done → save.

Only after acceptance criteria and review pass:

```bash
bash operations.sh comment 32 "Implementation and tests reviewed"
bash operations.sh finish 32
bash operations.sh show 32
# After all child work and acceptance criteria are complete:
bash operations.sh finish 31
```

Verify Done in the taskboard and board. Parent state may require manual update. Optional: configure team backlog automation rules where supported and test on disposable items.

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash operations.sh show 32
bash operations.sh show 31
```

## 12. Query and filter work

### In simple words

A query is a saved question about your work, such as which Issues are still open.

**Practical example:** Run a query, inspect the results and save it so you do not need to enter the same filters every day.

### Theory — points to remember

- WIQL retrieves work items using field-based conditions.
- Flat-list queries return matching items; tree queries can display hierarchy.
- My Queries are personal; Shared Queries support team reporting subject to permissions.

**Steps to follow:** Open Boards → Queries → New query → select Flat list → add Team Project = current project, Work Item Type = Issue, State <> Done → Run query → Save as My Queries/Open Issues. Complete a test item and rerun to confirm it is excluded.

WIQL is Work Item Query Language. A query saves reusable criteria; a filter narrows a view.

```bash
bash operations.sh list
bash operations.sh open
bash lab.sh query
az boards query --org "$ORG" --project "$PROJECT" --wiql "SELECT [System.Id], [System.Title], [System.State] FROM WorkItems WHERE [System.TeamProject] = 'project' AND [System.WorkItemType] = 'Issue' AND [System.State] <> 'Done'" --query '[].{ID:id,Title:fields."System.Title",State:fields."System.State"}' -o table
```

Portal: [Queries](https://dev.azure.com/cloudnautic/project/_queries) → New query → Work Item Type = Issue; State <> Done → Run → Save as Open Issues. Verify completed items disappear.

### Query and reporting data flow

```mermaid
flowchart LR
  W[Work items] --> Q[WIQL conditions]
  Q --> R[Matching items]
  R --> S[Saved query]
  S --> D[Dashboard query widget]
  D --> U[Team review]
```

### Common query filters

| Requirement | WIQL condition |
|---|---|
| Issues only | `[System.WorkItemType] = 'Issue'` |
| Active Basic work | `[System.State] IN ('To Do','Doing')` |
| Completed work | `[System.State] = 'Done'` |
| Tasks only | `[System.WorkItemType] = 'Task'` |

```bash
az boards query --org "$ORG" --project "$PROJECT" --wiql "SELECT [System.Id], [System.Title], [System.State] FROM WorkItems WHERE [System.TeamProject] = @Project AND [System.State] = 'Done'" -o json
```

If the macro is not resolved in CLI, substitute the actual project name as shown in the main query example.

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash lab.sh query
bash operations.sh open
```

## 13. Dashboards and delivery plans

### In simple words

A dashboard is a summary screen for the team. A delivery plan is a calendar-like view of scheduled work.

**Practical example:** Use them to spot unfinished work and discuss progress, not as a replacement for checking the actual work items.

### Theory — points to remember

- Dashboards visualize project status using widgets and saved queries.
- Burndown shows remaining work; velocity shows completed work per iteration.
- Delivery Plans show scheduled work across teams and can expose dependencies.

**Definition:** A dashboard displays project metrics; a delivery plan visualizes scheduled work across teams.

**Portal steps:** Overview → Dashboards → New dashboard → name Inventory Progress → Edit → add Query Tile (select saved query) and supported sprint widgets → Save. Then Boards → Delivery Plans → New plan → select team and backlog → Save → inspect scheduled items and dependency links.

[Dashboards](https://dev.azure.com/cloudnautic/project/_dashboards) → New dashboard → Edit → add query chart/tile and sprint burndown where available.

| Metric | Meaning |
|---|---|
| Burndown | Remaining work over time |
| Velocity | Completed work per sprint; requires history |
| WIP | Work currently in progress |
| Capacity | Available team effort |

Boards → Delivery Plans → New plan → select team backlog and inspect scheduled work. Add a Predecessor link between two Issues to demonstrate dependency tracking.

### Run these commands and check the result

These commands verify underlying work item data; verify widgets and delivery plans in the portal.

```bash
bash operations.sh list
bash lab.sh query
```

## 14. Command reference

### In simple words

Use the command reference like a dictionary: find the operation you need rather than running every command.

**Practical example:** Commands that list or show items are read-only. Create, update and delete change real resources.

### Theory — points to remember

- Read-only commands inspect resources; create, update and delete commands change them.
- Scripts automate repeated CLI operations but still require valid permissions.

Use this section as a reference, not as a script to execute from top to bottom. Create, seed, finish and delete are state-changing operations.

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

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash lab.sh help
bash operations.sh help
```

## 15. Troubleshooting

### In simple words

If a command fails, read the error and check the project, login and ID before trying again.

**Practical example:** If an Epic was created but an Issue failed, fix the Issue step instead of creating another Epic.

### Theory — points to remember

- Check identity, permissions, project, process and work item type before retrying.
- Repeated create operations can produce duplicates; inspect existing IDs first.

**Steps to follow:** Read the error → inspect the process, project and item IDs → correct the cause → retry only the failed operation. Do not recreate successful items.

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

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
bash lab.sh check
bash -n operations.sh
```

## 16. Final verification

### In simple words

Before cleanup, check that the application works, the tests pass and the work items reflect the actual progress.

**Practical example:** Compare the portal with CLI results and keep a record of the resources you created.

### Theory — points to remember

- Verification compares actual outcomes against expected results.
- Traceability connects requirements, implementation, tests and delivery status.

Review each outcome in the portal and compare it with the CLI output. Mark a step complete only after verifying it.

- [ ] Understand process, hierarchy, backlog and sprint.
- [ ] Verify work item links and prioritize backlog.
- [ ] Schedule and assign work.
- [ ] Run application and tests.
- [ ] Verify CI and PR traceability.
- [ ] Complete accepted work.
- [ ] Save query and review dashboard.

**Verified:** Epic 30, Issue 31, Task 32 created by user; [CI run 50479731477](https://github.com/atulkamble/AzureBoards/actions/runs/50479731477) succeeded for commit d907b83. Remaining live Azure operations require an authenticated session. GitHub CI does not modify Azure Boards.

### Run these commands and check the result

Run from the repository directory after completing this chapter. Substitute actual IDs where necessary.

```bash
python3 -m unittest -v
bash operations.sh list
```

## 17. Cleanup — delete only what you created

### In simple words

Cleanup means removing only the things you made for practice. Delete small child items before their parents.

**Practical example:** Do not delete an existing shared project or repository. If you made a disposable project, delete it only after confirming it is safe.

### Theory — points to remember

- Delete temporary resources in dependency order: child work before parent work.
- Closing work preserves its history; deleting work removes it from active views.
- Remove only lab-owned resources; preserve shared projects, repositories and settings.

**Definition:** Cleanup removes temporary lab resources after verification. Deleting shared resources can affect other users. Do not delete the source repository, existing organization, shared project, unrelated work items or pre-existing connections.

### Step 1 — Record results before deletion

```bash
bash operations.sh list
bash operations.sh show 30
bash operations.sh links 31
```

Save the actual IDs of all lab-created items. IDs 30/31/32 are the original lab examples; the seed command prints additional IDs. IDs 25/26 are earlier partial Epics and are not part of a new learner's lab.

### Step 2 — Remove lab reports and planning views

1. Boards → Delivery Plans → open the lab plan → menu → Delete.
2. Overview → Dashboards → manage dashboards → delete only Inventory Progress if created for this lab.
3. Boards → Queries → locate Open Issues → menu → Delete.
4. Remove only lab-specific automation rules or settings that you added; restore previous settings if you changed them.

### Step 3 — Close development work

Review the PR and merge or close it as appropriate. Delete the temporary feature branch only after preserving any needed changes.

```bash
git switch main
git pull origin main
# After merge, if this branch still exists locally:
git branch -d feature/inventory-31
# If the remote branch still exists and is no longer needed:
git push origin --delete feature/inventory-31
```

Do not delete main or the repository. If the GitHub connection was created solely for this lab, remove it in Project settings → GitHub connections after verifying no other work relies on it.

### Step 4 — Delete work items (children first)

In Boards → Work Items, open each recorded Task → menu → Delete. Repeat for Issues, then the Epic. Verify title, project and links before each deletion. For the original hierarchy only, if you explicitly intend to remove it:

```bash
bash operations.sh show 32
bash operations.sh delete 32
bash operations.sh show 31
bash operations.sh delete 31
bash operations.sh show 30
bash operations.sh delete 30
```

If seed was used, delete **all five additional Tasks and then their five Issues before deleting Epic 30**. Use their actual IDs and repeat show/delete for each. Do not use a bulk query to delete everything. The CLI helper checks the project and requests confirmation. Deleted items normally enter the recycle bin; permanent destruction is not required.

### Step 5 — Remove the lab sprint

Project settings → Team configuration → Iterations → remove the lab sprint from the team. Project configuration → Iterations → delete the lab iteration only if you created it and no other work uses it. Check for remaining work items assigned to that path before deletion.

### Step 6 — Verify cleanup

```bash
bash operations.sh list
bash operations.sh open
```

Confirm recorded lab IDs are absent from active work items. Other project work may remain. Inspect Boards → Work Items → Recycle Bin if needed.

### Step 7 — Optional dedicated project deletion

Only if you created a separate disposable project specifically for this exercise: Organization settings → Projects → select that project → Delete → confirm its name. This removes the project and its resources; do not do this to cloudnautic/project or an existing organization. No organization deletion is required.

### Safe cleanup sequence

```mermaid
flowchart TD
  A[Record lab-created resources] --> B[Remove lab reports and plans]
  B --> C[Review PR and remove temporary branch]
  C --> D[Remove lab-only GitHub connection]
  D --> E[Delete lab Tasks]
  E --> F[Delete lab Issues]
  F --> G[Delete lab Epic]
  G --> H[Remove unused lab iteration]
  H --> I[Verify cleanup]
  I --> J{Dedicated disposable project?}
  J -->|Yes, optional| K[Delete lab project]
  J -->|No| L[Preserve existing project]
  K --> M[End]
  L --> M[End]
```

### Cleanup verification table

| Resource | Verification after removal |
|---|---|
| Work items | Recorded IDs absent from active lists |
| Iteration | No lab iteration in project configuration |
| Query | Saved lab query absent |
| Dashboard | Lab dashboard absent |
| Delivery plan | Lab plan absent |
| Git branch | No temporary branch in local/remote lists |
| GitHub connection | Lab-only connection absent |

```bash
git branch --list
git ls-remote --heads origin
bash operations.sh list
az boards iteration project list --org "$ORG" --project "$PROJECT" -o json
```

Use portal deletion steps above for dashboards, plans and other resources rather than guessing IDs or deleting shared resources.

### Run these commands and check the result

Run before optional project deletion; after deleting a dedicated project, verify its absence using the organization project list instead.

```bash
bash operations.sh list
git branch --list
az boards iteration project list --org "$ORG" --project "$PROJECT" -o json
```

## References

[Azure Boards](https://learn.microsoft.com/en-us/azure/devops/boards/) · [Work item CLI](https://learn.microsoft.com/en-us/cli/azure/boards/work-item) · [GitHub integration](https://learn.microsoft.com/en-us/azure/devops/boards/github/link-to-from-github)
