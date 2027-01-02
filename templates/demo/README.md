# Generic Flow Demo v5.7.1

This directory contains self‑explaining flow scripts that demonstrate various Generic Flow functionalities.

## Table of Contents

- [Directory Structure](#directory-structure)
- [Demos Overview](#demos-overview)
  - [01-shell: Shell Commands Demo](#01-shell-shell-commands-demo)
  - [02-script: External Script Execution](#02-script-external-script-execution)
  - [03-status: Task Status Monitoring](#03-status-task-status-monitoring)
  - [04-mother: Mother-Daughter Dependencies](#04-mother-mother-daughter-dependencies)
  - [05-wait: Complex Task Dependencies](#05-wait-complex-task-dependencies)
  - [06-use: Flow Data Sharing](#06-use-flow-data-sharing)
  - [07-flow: Combined Sub-Flows](#07-flow-combined-sub-flows)
  - [08-gconfig: Generic Config MMMC Demo](#08-gconfig-generic-config-mmmc-demo)
  - [09-grid: SSH Grid Submission Demo](#09-grid-ssh-grid-submission-demo)
  - [10-readme: README Information Demo](#10-readme-readme-information-demo)
- [Running Demos](#running-demos)
- [See Also](#see-also)

## Directory Structure

```text
templates/demo/
├── 01-shell/      # Shell commands demo
├── 02-script/     # External script execution demo
├── 03-status/     # Task status monitoring demo
├── 04-mother/     # Mother-daughter task dependencies demo
├── 05-wait/       # Task waiting with variables demo
├── 06-use/        # Flow data sharing demo
├── 07-flow/       # Combined sub-flows demo
├── 08-gconfig/    # Generic Config MMMC demo
├── 09-grid/       # SSH Grid submission demo
└── 10-readme/     # README information demo
```

## Demos Overview

### 01-shell: Shell Commands Demo

Demonstrates running shell commands in tasks.

**Flow:** `01-shell/shell.gf`
- Runs `tree` to show directory structure
- Opens interactive bash shell

**Task:** `Command`

> Run this demo to learn basic task creation and execution.

### 02-script: External Script Execution

Demonstrates executing external shell scripts from tasks.

**Flow:** `02-script/script.gf`
- Executes `scripts/$TASK_NAME.sh`
- Uses `gf_add_tool_commands` to create script files

**Task:** `Script`

> Useful for integrating scripts into flows.

### 03-status: Task Status Monitoring

Demonstrates task status monitoring with automatic log parsing.

**Flow:** `03-status/status.gf`

**Failed Task (`Fail`):**
- Shows how to mark failed tasks
- Uses `gf_add_failed_marks` to detect failure patterns

**Successful Task (`Success`):**
- Uses `gf_add_success_marks` to detect success patterns
- Uses `gf_add_status_marks` for custom status detection

**Files:**
- `Success.log` - Example success log
- `Failed.log` - Example failed task log

### 04-mother: Mother-Daughter Dependencies

Demonstrates simple task dependencies.

**Flow:** `04-mother/mother.gf`

**Tasks:**
- `Mother` - Parent task
- `Daughter` - Child task with `-mother Mother` option

**Features:**
- `MOTHER_TASK_NAME` environment variable for parent task name
- Automatic dependency management

### 05-wait: Complex Task Dependencies

Demonstrates advanced task dependency patterns.

**Flow:** `05-wait/parents.gf`

**Tasks:**
- `Root` - Initial task that starts the flow
- `Mother` - Waits for Root (parallel)
- `Father` - Waits for Root (parallel)
- `Daughter` - Waits for both Mother and Father (sequential)

**Features:**
- `gf_wait_task` - Wait for task completion
- `gf_want_task` - Wait and capture task name in variable
- Multiple mother tasks per child

### 06-use: Flow Data Sharing

Demonstrates how flows can share data.

**Flows:**
- `06-use/create.gf` - Creates output data
- `06-use/use.gf` - Uses data from another flow

**Tasks:**
- `Data` (create flow) - Creates `./out/Data.dat`
- `Use` (use flow) - Selects and uses data files

**Features:**
- `gf_choose_file_dir_task` - Interactive file selection
- `-files` option for file patterns
- `-tasks` option for active task selection
- `-active` option to wait for running tasks
- `gf_want_task -exact` - Wait for specific task

### 07-flow: Combined Sub-Flows

Demonstrates composing multiple sub-flows.

**Flow:** `07-flow/flow.gf`
- Sources `genus.syn.gf`
- Sources `innovus.impl.gf`
- Sources `tempus.eco.gf`

**Sub-Flows:**

**Genus Synthesis (`genus.syn.gf`):**
- `Elaborate` → `SynGen` → `SynMap` → `SynOpt`
- Chain of synthesis steps
- Uses `$MOTHER_TASK_NAME` for dependencies

**Innovus Implementation (`innovus.impl.gf`):**
- `Place` → `Clock` → `Route` → `PostR`
- Takes netlist from SynOpt task

**Tempus ECO (`tempus.eco.gf`):**
- Sources `tempus.sta.gf`
- `TSO` (Timing Signoff Optimization)
- `ECO` (Engineering Change Order)
- Uses task variables from dependent flows

**Tempus STA (`tempus.sta.gf`):**
- `Init` → `Extraction` → `STA`
- Interactive database selection
- Conditional dummy fill GDS usage

**Voltus PGV (`voltus.pgv.gf`):**
- `TechPGV`, `CellsPGV`, `MacroPGV`
- Power grid verification steps

**Voltus Rail (`voltus.rail.gf`):**
- `Init` → `Extraction` → `StaticPower`/`DynamicPower` → `StaticRail`/`DynamicRail`
- Power analysis with rail analysis

**Calibre Physical (`calibre.phys.gf`):**
- `StreamOut` → `Dummy` → `DRC` → `LVS`
- Physical signoff flow

**Features:**
- `gf_source` - Include sub-flows
- `gf_get_task_dir` - Get task directory and variable
- `gf_want_task -variable` - Capture task name for use in another flow

### 08-gconfig: Generic Config MMMC Demo

Demonstrates Generic Config for MMMC (Multiple Mode Multiple Corner) configuration.

**Flows:**
- `gconfig.default.gf` - Basic MMMC configuration
- `gconfig.low_power.gf` - Low power with power domains
- `gconfig.incorrect.gf` - Error debug example

**Configuration Steps (`steps.gf`):**
- `init_variables` - Define file name substitution variables
- `init_files` - Define file collections (lib, sdc, qrc)

**Features:**
- `gf_source steps.gf` - Share configuration steps
- `gf_add_tool_commands` - Generate TCL scripts
- `gconfig::get_mmmc_commands` - Generate MMMC TCL commands
- `gconfig::add_power_domain_timing_conditions` - Low power support

### 09-grid: SSH Grid Submission Demo

Demonstrates submitting tasks to an SSH grid and monitoring job status.

**Directory contents:**
- `run_me.sh` - Helper script to set up and run the grid demo
- `config.grid` - Grid configuration file defining SSH host (current host)
- `grid.gf` - Flow that demonstrates parallel task submission to grid

**Features:**
- SSH-based distributed execution
- Task groups and parallel execution on grid
- `grid.submit` command for task submission
- Real-time grid status monitoring with `grid.status`

> See **[../../bin/README.md](../../bin/README.md)** for detailed grid configuration.

### 10-readme: README Information Demo

Demonstrates how to get help and information from flows.

**Directory contents:**
- `run_me.sh` - Helper script to run the demos
- `popular.gf` - Shows popular task commands combination
- `dependencies.gf` - Shows task dependency examples

**Features:**
- `gflow -help` - Show help documentation
- `gflow -info` - Show flow information
- Interactive task prompts with `gf_choose`
- Task groups and conditional execution

## Running Demos

```bash
# Clone Generic Flow from GitHub
git clone https://github.com/32xlr8/gflow

# .. or from GitFlic
git clone https://gitflic.ru/project/32xlr8/gflow

# From demos directory
cd gflow/templates/demo/

# Run any demo (cd into subdirectory first)
cd ./01-shell && ./shell.gf
cd ./02-script && ./script.gf
cd ./03-status && ./status.gf
cd ./04-mother && ./mother.gf
cd ./05-wait && ./parents.gf
cd ./06-use && ./create.gf
cd ./06-use && ./use.gf
cd ./07-flow && ./flow.gf
cd ./08-gconfig && ./gconfig.default.gf
cd ./09-grid && ./run_me.sh
cd ./10-readme && ./run_me.sh
```

> **Note:** All demo flows are self-explaining with inline comments. Tasks prompt for user input using `read` command.

## See Also

- **[/README.md](../../README.md)** - Main documentation and quick reference
- **[/RELEASE.md](../../RELEASE.md)** - Release notes and version history
- **[Generic Flow Binaries](../../bin/README.md)** - Detailed tool and utility documentation  
- **[Generic Flow Project Template](../project/README.md)** - Complete project template guide
- Run `gflow -help` for command‑line documentation
