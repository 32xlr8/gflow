# Generic Flow Project Template v5.7.1

## Table of Contents

- [Overview](#overview)
- [Project Directory Structure](#project-directory-structure)
  - [Project Root](#project-root)
- [Architecture & Flow Overview](#architecture--flow-overview)
  - [Template vs Block](#template-vs-block-key-concept-flow-file-strategy)
  - [Template Management Modes](#template-management-modes)
    - [Mode 1: template (Scalable, Experienced Engineers)](#mode-1-template-scalable-experienced-engineers)
    - [Mode 2: templateincr (Push-button, Less Experienced Teams)](#mode-2-templateincr-push-button-less-experienced-teams)
  - [Flow Execution Pattern](#flow-execution-pattern)
- [Roles & Responsibilities](#roles--responsibilities)
- [Execution Context](#execution-context)
  - [Working Directory](#working-directory)
  - [Environment Variables](#environment-variables-from-task-perspective)
  - [Relative Path Resolution in Tasks](#relative-path-resolution-in-tasks)
- [Setup & Quick-Start](#setup--quick-start)
  - [Setup Sequence](#setup-sequence)
    - [Step 1: Project Setup](#step-1-project-setup)
    - [Step 2: Customize Project Files](#step-2-customize-project-files)
    - [Step 3: Block Setup](#step-3-block-setup)
    - [Step 4: Customize Block Files](#step-4-customize-block-files)
    - [Step 5: Data Preparation](#step-5-data-preparation)
    - [Step 6: Run Flow](#step-6-run-flow)
- [Variable Glossary](#variable-glossary)
- [Placeholder Checklist](#placeholder-checklist)
- [Common Commands](#common-commands)
- [Key Components](#key-components)
  - [Project Files](#project-files)
  - [Tool Plugins](#tool-plugins)
  - [Tool Steps](#tool-steps)
  - [Block Template Flows](#block-template-flows)
  - [Special Scripts](#special-scripts-blockstemplatescripts)
- [Flow History Report Generator](#flow-history-report-generator)
- [Log and Flow Snapshot Files](#log-and-flow-snapshot-files)
- [See Also](#see-also)

## Overview

Generic Flow is a tool for generating and running Linux scripts.
Project template particularly used in ASIC design flows with EDA tools like Genus, Innovus, Tempus, Quantus, Voltus, Calibre, and others.

## Project Directory Structure

### Project Root:

```text
project/
├── gflow/             # Generic Flow clone
├── blocks/
│   ├── my_block/          # Your block directory (created by user)
│   │   ├── flow.gf            # Flow script (COPY from ../template/ if customized)
│   │   ├── block.common.gf    # Block common settings (COPY from ../template/)
│   │   ├── block.*.gf         # Tool-specific configs (COPY from ../template/)
│   │   └── work_$USER/        # User-specific working directory
│   │       └── $FLOW.$DATE/   # Run directory
│   │           ├── in/              # Shared tasks inputs
│   │           ├── out/             # Shared tasks outputs
│   │           ├── reports/         # Shared tasks reports
│   │           ├── logs/            # Task logs (run.log, $TASK.log)
│   │           ├── scripts/         # Generated scripts
│   │           └── tasks/           # Task execution directories
│   │               └── $TASK/       # Individual task directory
│   │                   ├── in/      # Symlink to ../../in
│   │                   ├── out/     # Symlink to ../../out
│   │                   ├── scripts/ # Symlink to ../../scripts
│   │                   ├── logs/    # Symlink to ../../logs
│   │                   ├── reports/ # Symlink to ../../reports
│   │                   ├── start.sh # Task launcher
│   │                   └── run      # Task script
│   └── template/          # Reference block templates (BEST PRACTICES - NOT read-only)
│       ├── flow.gf            # Master flow orchestrator (reference)
│       ├── block.common.gf    # Common block settings (reference)
│       ├── block.*.gf         # Tool-specific configs (reference)
│       ├── genus.fe.gf
│       ├── innovus.fp.gf
│       ├── innovus.be.gf
│       └── ...
└── tools/                 # Project-specific tools (symlink to gflow/tools)
    ├── gflow_plugin.*.gf
    └── tool_steps.*.gf
```

## Architecture & Flow Overview

### Template vs Block (Key Concept & Flow File Strategy)

**Template Directory (`blocks/template/`)**
- **NOT read‑only** – it is a reference block with best practices.
- Updated while the project is active with improvements.
- Users can see diff between their block and template to check for updates.
- This is **optional** – you can use it as reference or ignore it.

**Block Directory (`blocks/my_block/`)**
- **Your working directory** – contains your block configuration.
- Copy files from `template/` or `template.incr/` as a starting point.
- You can modify block settings directly here.

**Flow File Strategy**
1. **Default**: Flow files are sourced from `../template/flow.gf` (no copy needed).
2. **Customized**: If your block flow differs, copy `flow.gf` to your block and modify – this indicates that changes are needed and can later be ported back to `template/flow.gf`.

### Template Management Modes

#### Mode 1: `template` (Scalable, Experienced Engineers)
*Best for:* Teams with experienced engineers who own individual blocks.
- Blocks use `template/` as reference; engineers keep their own block settings copy.
- Changes in `template/` are **not** immediately applied; block owners decide when to apply.
    - **Pros:** Better scalability, autonomy, opt‑in updates.
    - **Cons:** Responsibility on owners, potential drift.
- **Workflow:**
```bash
# Check for template changes
diff -r ../template/ ./
meld ../template/ ./

# Apply when ready
cp ../template/block.common.gf ./
```

#### Mode 2: `template.incr` (Push‑button, Less Experienced Teams)
*Best for:* Start‑ups with many junior engineers.
- Reference block `template/` owned by senior engineers.
- Block owners use `template.incr/` as block templates and run flows configured in `template/` with low customization.
- Template changes are **immediately** applied to all blocks; each change must be validated before merge.
    - **Pros:** Simpler onboarding, consistent flows.
    - **Cons:** Bottleneck for critical fixes, less flexibility.
- **Workflow:**
```bash
../template/flow.gf   # Run flows from template
```

### Flow Execution Pattern
The master flow (`../template/flow.gf`) sources all configuration files from the project and block, prompts for enabled flows, and chains tasks with dependencies. Tasks can run in parallel, be grouped, and scheduled on local hosts, grids, SGE, or LSF.

## Roles & Responsibilities

| Role | Primary responsibilities | Interaction points |
|------|--------------------------|--------------------|
| **Template Owner** | Maintains `blocks/template/`, updates tool steps, reviews PRs to `main`/`develop`. Runs full regression flow nightly. | Reviews all PRs that modify the template; coordinates with the Release Engineer for cut‑offs. |
| **Block Owner** | Owns a specific `blocks/<name>/` directory; fills the placeholder checklist, writes RTL, updates block‑specific variables. | Opens PRs against `main`; must pass the “block‑diff” and “flow‑dry‑run” CI checks. |
| **Flow Integrator** | Occasionally copies `flow.gf` into a block to add custom stages (e.g., extra ECO scripts). | Works with the Block Owner; CI validates that the custom flow still sources the project‑level files correctly. |
| **Tool Expert** | Keeps `tools/gflow_plugin.*.gf` and `tools/tool_steps.*.gf` in sync with vendor releases; updates `tools/versions.yml`. | Provides a “tool‑upgrade” PR that triggers a full regression run on a representative block. |
| **CI / Release Engineer** | Configures CI pipelines, tags releases, maintains the `release/<vX.Y.Z>` branch, publishes the released template zip to an internal artefact store. | Coordinates with Template Owner for release cut‑offs; ensures all CI jobs run on every PR. |
| **Documentation Owner** | Keeps the README, Variable Glossary, Placeholder checklist, and Quick‑Start guide up‑to‑date with every release. | Updates the documentation as part of the release PR; validates that new variables are reflected in the glossary. |

## Execution Context

### Working Directory
**Task runs from:** `project/blocks/my_block/work_$USER/$FLOW.$DATE/tasks/$TASK/`

When a task starts:
```bash
cd $TASK_NAME  # cd to current task directory
```

### Environment Variables (from task perspective)

| Variable | Value | Description |
|----------|-------|-------------|
| `$GF_RUN_DIR` | `project/blocks/my_block/work_$USER/$FLOW.$DATE` | Run directory |
| `$GF_WORK_DIR` | `project/blocks/my_block` | Block directory |
| `$GF_RUN_NAME` | `$FLOW.$DATE` | Run name |
| `$GF_RUN_INDEX` | Unique number | Run index |
| `$TASK_NAME` | `task_name` | Current task name |

### Relative Path Resolution in Tasks
All non‑absolute paths in task commands are relative to the task directory:

| Task Path | Resolves To | Description |
|-----------|-------------|-------------|
| `./in/` | `../../in/` | Project input data |
| `./out/` | `../../out/` | Project output data |
| `./reports/` | `../../reports/` | Project reports |
| `./logs/` | `../../logs/` | Project logs |
| `./scripts/` | `../../scripts/` | Project scripts |

## Setup & Quick‑Start

### Setup Sequence

#### Step 1: Project Setup
```bash
# Create project directory
mkdir /my/project/directory/
cd /my/project/directory/

# Clone Generic Flow from GitHub
git clone https://github.com/32xlr8/gflow

# .. or from GitFlic
git clone https://gitflic.ru/project/32xlr8/gflow

# Copy project template
cp -R gflow/templates/project/* .
cp gflow/templates/project/.* .
```

#### Step 2: Customize Project Files
**Edit `project.common.gf`** – set tool paths, GF options, licence paths, temp directories.
**Edit `project.gconfig.gf`** – OCV margins, PVT variables, derating scenarios.
**Edit `project.*.gf`** – tool‑specific paths and settings.

#### Step 3: Block Setup
```bash
# Create block directory
mkdir blocks/my_block/

# Option A: Copy only configuration files (no flows)
cp blocks/template/block.common.gf blocks/my_block/
cp blocks/template/block.genus.gf blocks/my_block/
cp blocks/template/block.innovus.gf blocks/my_block/
# ... copy other tool configs as needed

# Option B: Copy everything including flows (for customization)
cp blocks/template/* blocks/my_block/
```

#### Step 4: Customize Block Files
**Edit `blocks/my_block/block.common.gf`** – set design name, RTL files, library files, MMMC files, etc.
**Edit `blocks/my_block/block.*.gf`** – tool‑specific switches, OCV settings, flow effort, cell lists.
If you copied `flow.gf`, edit it to customise your flow; later consider porting changes back to the template.

#### Step 5: Data Preparation
```bash
# Block-specific data
mkdir -p blocks/my_block/data/

# Block-specific scripts
mkdir -p blocks/my_block/scripts/
cp blocks/template/scripts/*.tcl blocks/my_block/scripts/
```

#### Step 6: Run Flow

> **⚠️ Important:** Before running the full master flow (`flow.gf`), you should first run individual flows to set up the design properly. Each flow handles a specific stage of the ASIC design process.
>
> **Recommended sequence:** Run flows in order (Genus FE → Innovus FP → Innovus BE → Innovus OUT → Calibre → Tempus → Voltus) before attempting the master flow.

**If NOT copied flows:**
```bash
cd blocks/my_block/
../template/flow.gf
```
**If COPIED flows (customised `flow.gf`):**
```bash
cd blocks/my_block/
./flow.gf
```
The flow will prompt you to enable/disable each tool flow (Y/N) if now specified directly.

## Variable Glossary

| Variable | Description | Typical Value / Example |
|----------|-------------|--------------------------|
| `DESIGN_NAME` | Top‑level design identifier | `my_block` |
| `POWER_NETS_CORE` | List of core power net names | `VDD VDDP` |
| `GROUND_NETS_CORE` | List of core ground net names | `VSS VSSP` |
| `RTL_FILES` | Space‑separated list of RTL source files | `my_block.sv macros.sv` |
| `CADENCE_TLEF_FILES` | Technology LEF/TLEF files | `/path/tech.tlef` |
| `LEF_FILES` | Standard‑cell and macro LEF files | `/path/standard.lef /path/macro.lef` |
| `CADENCE_TCD_FILES` | FEOL/BEOL TCD files | `/path/feol.tcd /path/beol.tcd` |
| `CALIBRE_DRC_RULES` / `CALIBRE_LVS_RULES` | Calibre rule decks | `/path/drc.rul /path/lvs.rul` |
| `VOLTUS_PGV_SPICE_MODELS` | PGV spice model directory | `/path/pgv/models` |
| `VOLTUS_EM_MODELS` | Electromigration rule files | `/path/em/models` |
| `QUANTUS_DUMMY_TOP` / `QUANTUS_DUMMY_GDS` | Dummy‑fill top cell and GDS | `dummy_top` `dummy_top.gds` |
| `GF_RUN_DIR` | Root of the current run (created by Generic Flow) | `blocks/my_block/work_$USER/full_flow.20270101` |
| `GF_WORK_DIR` | Block directory | `blocks/my_block` |
| `GF_RUN_NAME` | Run name (`$FLOW.$DATE`) | `full_flow.20270101` |

## Placeholder Checklist

| File / Section | Placeholder | What to replace |
|----------------|------------|----------------|
| `block.common.gf` – Technology files | `<PLACEHOLDER>` (lines 80‑94) | Absolute paths to your **technology TLEF**, **standard‑cell LEF**, **macro LEF**, **FEOL/BEOL TCD** files. |
| `block.common.gf` – Power nets | `POWER_NETS_CORE='VDD'` | Replace with your actual core power net name(s). |
| `block.common.gf` – Library files | `${pvt_*}` patterns (lines 131‑156) | Path to liberty files, e.g. `/path/lib/standard_${pvt_p}${pvt_v}v${pvt_t}c${pvt_rc}.lib`. |
| `block.common.gf` – RTL files | `RTL_FILES='block.sv'` | List of your RTL source files. |
| `block.common.gf` – Innovus GDS map | `INNOVUS_GDS_LAYER_MAP_FILE` | Path to the GDS layer‑map file for Innovus. |
| `block.common.gf` – Calibre rule decks | `CALIBRE_DRC_RULES`, `CALIBRE_LVS_RULES` | Paths to the foundry DRC/LVS rule files. |
| `block.common.gf` – Voltus models | `VOLTUS_PGV_SPICE_MODELS`, `VOLTUS_EM_MODELS` | Directories containing PGV and EM Spice models. |
| `block.common.gf` – Quantus dummy‑fill | `QUANTUS_DUMMY_TOP`, `QUANTUS_DUMMY_GDS` | Name of the dummy‑fill top cell and its GDS file. |

## Common Commands

```bash
# From project root directory
cd /my/project/

# From block directory
cd blocks/my_block/

# Run individual flows to configure the design
../template/genus.fe.gf
../template/innovus.fp.gf
../template/innovus.be.gf
../template/innovus.out.gf
../template/calibre.dummy.gf
../template/calibre.drc.gf
../template/calibre.lvs.gf
../template/quantus.out.gf
../template/tempus.sta.gf
../template/tempus.tso.gf
../template/innovus.tso.gf
../template/voltus.pgv.gf
../template/voltus.static.gf
../template/voltus.dynamic.gf

# Run interactive flows to debug results
../template/genus.gui.gf
../template/innovus.gui.gf
../template/calibre.gui.gf
../template/tempus.gui.gf
../template/voltus.gui.gf

# Run master flow (if NOT copied flow.gf)
../template/flow.gf

# Run local flow (if COPIED flow.gf)
./flow.gf

# Create flow history html
../template/flow.history.gf

# Check diff between your block and template
diff -r ../template/ ./

# From within a task directory
cd work_$USER/$FLOW.$DATE/tasks/$TASK/
./start.sh
```

## Key Components

### Project Files

| File | Purpose |
|------|---------|
| `project.common.gf` | Project settings, GF options, shell environment |
| `project.gconfig.gf` | Generic Config MMMC/OCV configuration |
| `project.genus.gf` | Genus synthesis tool setup |
| `project.innovus.gf` | Innovus implementation tool setup |
| `project.calibre.gf` | Calibre signoff tool setup |
| `project.quantus.gf` | Quantus extraction tool setup |
| `project.tempus.gf` | Tempus timing analysis setup |
| `project.voltus.gf` | Voltus power analysis setup |

### Tool Plugins

| Plugin | Functions |
|--------|-----------|
| `gflow_plugin.gconfig.gf` | Generic Config integration |
| `gflow_plugin.genus.gf` | Genus synthesis interactive and batch mode setup |
| `gflow_plugin.innovus.gf` | Innovus implementation interactive and batch mode setup |
| `gflow_plugin.calibre.gf` | Calibre DRC/LVS batch mode setup |
| `gflow_plugin.tempus.gf` | Tempus STA batch mode setup |
| `gflow_plugin.voltus.gf` | Voltus Power Grid analysis setup |
| `gflow_plugin.quantus.gf` | Quantus extraction setup |

### Tool Steps

| File | Purpose |
|------|---------|
| `tool_steps.gconfig.gf` | Generic Config step definitions for MMMC/OCV |
| `tool_steps.genus.gf` | Genus synthesis steps |
| `tool_steps.innovus.gf` | Innovus implementation steps |
| `tool_steps.calibre.gf` | Calibre DRC/LVS steps |
| `tool_steps.tempus.gf` | Tempus STA steps |
| `tool_steps.voltus.gf` | Voltus power analysis steps |
| `tool_steps.quantus.gf` | Quantus extraction steps |
| `tool_steps.stylus.gf` | Stylus metrics collection steps |

### Block Template Flows

| Flow | Purpose |
|------|---------|
| `flow.gf` | Master flow orchestrator |
| `flow.history.gf` | Flow history HTML report generator |
| `bash.in.gf` | Bash initialization |
| `genus.fe.gf` | Front‑end synthesis (elaborate → syn_gen → syn_map → syn_opt) |
| `genus.gui.gf` | Genus interactive GUI |
| `innovus.fp.gf` | Interactive floorplanning |
| `innovus.be.gf` | Batch implementation (Place → Clock → Route) |
| `innovus.gui.gf` | Innovus interactive GUI |
| `innovus.metric.gf` | Metrics collection |
| `innovus.eco.gf` | Engineering Change Order (ECO) |
| `innovus.out.gf` | Tapeout data generation (GDS, LEF, DEF) |
| `calibre.drc.gf` | DRC check |
| `calibre.dummy.gf` | Dummy run template |
| `calibre.flatten.gf` | Flatten layout |
| `calibre.lvs.gf` | LVS check |
| `calibre.gui.gf` | Calibre interactive GUI |
| `calibre.nvn.gf` | Netlist versus netlist check |
| `quantus.out.gf` | Parasitic extraction |
| `quantus.out.split.gf` | Split‑mode extraction |
| `tempus.tso.gf` | Timing signoff ECO script generation |
| `innovus.tso.gf` | ECO script implementation |
| `tempus.sta.gf` | Static timing analysis |
| `tempus.sta.split.pvt.gf` | Split‑mode STA (PVT) |
| `tempus.sta.split.rc.gf` | Split‑mode STA (RC) |
| `tempus.sta.split.views.gf` | Split‑mode STA (views) |
| `tempus.out.gf` | Tempus output generation |
| `tempus.out.split.pvt.gf` | Split‑mode output (PVT) |
| `tempus.out.split.views.gf` | Split‑mode output (views) |
| `tempus.gui.gf` | Tempus interactive GUI |
| `voltus.pgv.gf` | Power grid view (.cl) generation |
| `voltus.static.gf` | Static power/rail analysis |
| `voltus.static.split.gf` | Split‑mode static analysis |
| `voltus.dynamic.gf` | Dynamic power analysis |
| `voltus.dynamic.split.gf` | Split‑mode dynamic analysis |
| `voltus.sem.gf` | Electromigration analysis |
| `voltus.gui.gf` | Voltus interactive GUI |

### Special Scripts (`blocks/template/scripts/`)

| File | Purpose |
|------|---------|
| `design.sdc` | Base SDC constraints |
| `func.sdc` | Functional mode constraints |
| `init.pg.default.tcl` | Power grid initialization |
| `init.ports.tcl` | Port initialization |
| `route.flipchip.tcl` | Flipchip routing |

## Flow History Report Generator

The `tools/print_flow_history.pl` Perl script generates HTML flow history reports from parsed flow logs.

**Usage:**
```bash
# Generate HTML report for one or more run directories
perl ../../tools/print_flow_history.pl -html flow_history.html ./work_$USER/*/

# Or use via flow.history.gf flow file
../template/flow.history.gf
```

**Features:**
- Parses task logs and captures execution status
- Generates interactive HTML report with collapsible sections
- Shows task hierarchy, timestamps, and status colors
- Supports multiple run directories comparison

**Output File:** Creates `flow_history.html` (or specified filename) in the current directory

## Log and Flow Snapshot Files

| File | Location | Description |
|------|----------|-------------|
| `run.*.log` | `$FLOW.$DATE/logs/` | Main flow log |
| `$TASK.log` | `$FLOW.$DATE/logs/` | Task log |
| `$FLOW.$INDEX.gf` | `$FLOW.$DATE/scripts/` | Flow script snapshot |
| `$FLOW.sources.$INDEX.gf` | `$FLOW.$DATE/scripts/` | Flow dependencies snapshot |

## See Also

- **[/README.md](../../README.md)** - Main documentation and quick reference
- **[/RELEASE.md](../../RELEASE.md)** - Release notes and version history
- **[Generic Flow Binaries](../../bin/README.md)** - Detailed tool and utility documentation
- **[Generic Flow Demo](../demo/README.md)** - Demo flow tutorials
- Run `gflow -help` for command‑line documentation
