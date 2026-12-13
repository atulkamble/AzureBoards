# Azure Boards | Plan and deliver a stock alert

**Azure Boards** is the Azure DevOps service for tracking work from a product idea to the code that delivers it. In this lab, a storekeeper sees **Low stock** when inventory falls below five units.

**Lab project** · [cloudnautic/project](https://dev.azure.com/cloudnautic/project) · [Work Items](https://dev.azure.com/cloudnautic/project/_workitems) · [Backlogs](https://dev.azure.com/cloudnautic/project/_backlogs) · [Sprints](https://dev.azure.com/cloudnautic/project/_sprints) · [Queries](https://dev.azure.com/cloudnautic/project/_queries)

## 1. Agile planning

**Agile** teams deliver small changes, review the result and adjust priorities. A **backlog** is the ordered list of work the team may take on.

| Approach | How work moves | Example |
|---|---|---|
| Scrum | Plan a sprint around a goal, then review and improve | Deliver the badge in a two-week sprint |
| Kanban | Pull work when capacity opens and limit work in progress (WIP) | If both development slots are full, finish a card before taking another |

Example Kanban board with a review step and a failed test:

```mermaid
flowchart LR
  A[Ready] --> B["Development · WIP 2"] --> C[Review]
  C -->|Tests pass| D[Done]
  C -->|Warning appears at 5| B
```

## 2. Create the work item hierarchy

Before creating items, check that **project** supports the **Agile** work item types below. The Scrum process calls a User Story a *Product Backlog Item*.

| Work item | Definition | Lab example |
|---|---|---|
| Epic | Large business objective | Inventory management |
| Feature | Capability that supports the epic | Stock alerts |
| User Story | Outcome a user needs | Flag stock below 5 units · 3 points |
| Task | Implementation step | Implement the stock badge · 2 hours remaining |

**Story** — As a storekeeper, I want low-stock warnings so I can reorder in time.

**Acceptance criteria** — At 4 units, show the badge. At 5 units, hide it. Testing both values catches an incorrect `<= 5` comparison.

```python
def show_low_stock(quantity):
    return quantity < 5

assert show_low_stock(4)
assert not show_low_stock(5)
```

### Hands-on setup

Choose one creation method. In the portal, open **Boards → Work Items → New Work Item**, create the Epic, then use **Add link → New item → Child** to add each successive level in the table.

For Bash, install Git and Azure CLI and use an account that can create and edit work items. The script defaults to `cloudnautic/project`. Set both `ORG` and `PROJECT` to use another project.

```bash
git clone https://github.com/atulkamble/AzureBoards.git
cd AzureBoards
az login
az extension add --name azure-devops
export ORG="https://dev.azure.com/cloudnautic"
export PROJECT="project"
az devops project show --org "$ORG" --project "$PROJECT" --query name -o tsv
bash lab.sh query
```

Confirm the command prints `project`. The next block creates four real work items in **cloudnautic/project** and lists open stories.

```bash
bash lab.sh create
bash lab.sh query
```

[lab.sh](lab.sh) prints four generated IDs and creates three parent links. **Each create run adds another set.** If a run stops, inspect the printed IDs before retrying. The query is read-only.

**Verify** — Open the story's **Links** tab. Its parent should be *Stock alerts* and its child should be *Implement the stock badge*.

## 3. Plan Sprint 1

1. In **Project settings → Boards → Project configuration → Iterations**, create or edit Sprint 1 and set its dates, for example 4–15 January 2027.
2. In **Team configuration → Iterations**, select that sprint for the team.
3. Open **Boards → Backlogs → Stories**, enable the **Planning** pane and drag the story to Sprint 1. Check that its task has the same Iteration Path.
4. Open **Boards → Sprints → Sprint 1 → Capacity**. Set available hours and days off. Assign the task on the **Taskboard** and update Remaining Work daily.

**Capacity example** — Two developers × 10 working days × 6 available hours = **120 hours** before leave. Estimate stories in points and track task effort in hours.

## 4. Build a dashboard

Open **Overview → Dashboards → New Dashboard → Edit → Add a widget**. Add the widgets below, configure the team and save.

| Widget | What it tells you | Example reading |
|---|---|---|
| Velocity | Story points completed per sprint | 8, 10 and 12 completed points average **10** per sprint |
| Sprint Burndown | Work left over time | With Remaining Work selected, 20 → 14 hours means a net drop of **6 hours** |

These figures illustrate a larger backlog. A new project needs sprint history for a meaningful velocity trend.

## 5. Queries and filters

A **query** saves reusable criteria. A **filter** narrows the current view.

1. Go to **Boards → Queries → New query**. Choose **Flat list of work items**.
2. Set **Work Item Type = User Story** and **State Not In Closed, Removed**. Select **Run query → Save as → My Queries → Open stories**.
3. On the board, use the filter icon to narrow cards by **Assigned To** or **Tags**.

[open-stories.wiql](open-stories.wiql) uses Work Item Query Language (WIQL). Run it from the repository folder with the variables from step 2.

```bash
az boards query --org "$ORG" --project "$PROJECT" \
  --wiql "$(cat open-stories.wiql)" -o table
```

**Expected result** — The new story appears alongside other open stories in the project. Close it and rerun the query to verify it disappears.

## 6. Delivery Plans

A **Delivery Plan** shows scheduled work across team backlogs on one timeline.

1. Open **Boards → Delivery Plans → New plan**. Name it *Inventory release* and add the team's Stories backlog.
2. For a cross-team example, add an API team's backlog and a dated story called *Return stock count*.
3. On the badge story, add *Return stock count* as a **Predecessor**. Save and check dependency lines on the plan.

```mermaid
flowchart LR
  A["API team · Return stock count"] -->|Must finish first| B["Web team · Show badge"]
  B --> C["Verify 4 and 5 units"]
```

**Remember** — Parent/Child describes scope. Predecessor/Successor describes sequence. If the API finishes after the badge is due, review the dates with both teams.

## 7. Automation rules

A **rule** updates a parent when its children change state. A team administrator can open **Boards → Backlogs → Configure team settings → Rules**, choose the Stories backlog and save these rules.

| Trigger | Parent action |
|---|---|
| Any new task starts | Move the story to Active |
| All tasks finish | Move the story to Closed |

Test with a fresh story and task on the same team. Move the task from New to Active and then Closed on the **Sprint Taskboard**. Check the parent after each move. Changes from query results or individual work item forms do not trigger these rules.

## 8. Traceability with GitHub

**Traceability** lets a reviewer follow a requirement to its code and back.

1. In **Project settings → Boards → GitHub connections**, connect [atulkamble/AzureBoards](https://github.com/atulkamble/AzureBoards) with administrator approval.
2. In a pull request description, replace `123` with the actual Azure Boards story ID.

```text
AB#123
Show the low-stock badge below five units.
Verified that 4 shows the badge and 5 hides it.
```

3. Open the story's **Development** section and follow the pull request link. Use the Azure Boards ID even when the GitHub PR has a different number.

## Points to remember

- **Area Path** identifies the product area used for team ownership. **Iteration Path** schedules the work.
- **Velocity** helps forecast future sprints. **Burndown** helps inspect the current sprint.
- **WIP limits** signal bottlenecks. A full column is a reason to help finish existing work.
- **Acceptance criteria** define what to verify before closing a story.

### Microsoft Learn

[Azure Boards](https://learn.microsoft.com/en-us/azure/devops/boards/) · [CLI](https://learn.microsoft.com/en-us/cli/azure/boards/work-item) · [Automation rules](https://learn.microsoft.com/en-us/azure/devops/boards/backlogs/automate-work-item-state-transitions) · [GitHub links](https://learn.microsoft.com/en-us/azure/devops/boards/github/link-to-from-github)
