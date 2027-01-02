# Generic Flow v5.6.2 (December 2026)

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

Generic Flow is a bash-based task scheduling and automation framework designed for Linux environments, with a strong focus on ASIC design flows. It provides a powerful system for defining, scheduling, and running complex workflows with automatic dependency management, directory structure creation, and flow snapshots.

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Help and Documentation](#help-and-documentation)
- [Architecture](#architecture)
- [Quick Start](#quick-start)
- [Most Popular Command Quick Reference](#most-popular-command-quick-reference)
- [Core Concepts](#core-concepts)
  - [Tasks (basic unit of work)](#tasks-basic-unit-of-work)
  - [Flows (script orchestration)](#flows-script-orchestration)
  - [Tasks Directory Structure](#tasks-directory-structure)
  - [Environment Variables](#environment-variables)
- [Task Definition](#task-definition)
  - [Basic Task](#basic-task)
  - [Task Options](#task-options)
  - [Conditional Task Execution](#conditional-task-execution)
- [Task Dependencies](#task-dependencies)
  - [Mother-Child Dependencies](#mother-child-dependencies)
  - [Multiple Dependencies](#multiple-dependencies)
  - [Wait for Last Mother](#wait-for-last-mother)
  - [Grouping for Sequential Execution](#grouping-for-sequential-execution)
- [Flow Execution](#flow-execution)
  - [Execution Modes](#execution-modes)
  - [Flow Options](#flow-options)
  - [Flow Commands](#flow-commands)
  - [Generic Flow SSH Grid Setup](#generic-flow-ssh-grid-setup)
  - [Grid Status](#grid-status)
- [Utility Scripts](#utility-scripts)
  - [disk_usage](#disk_usage)
  - [relink_files](#relink_files)
  - [search_files](#search_files)
  - [search_cells](#search_cells)
  - [trace_timing.tcl](#trace_timingtcl)
- [Configuration](#configuration)
  - [Generic Config Toolkit (MMMC & OCV)](#generic-config-toolkit-mmmc--ocv)
- [Demo Scripts](#demo-scripts)
- [Project Template](#project-template)
- [See Also](#see-also)
- [License](#license)

## Overview

Generic Flow (gflow) is a task automation framework that:

- Executes Linux bash scripts as tasks
- Manages task dependencies and scheduling
- Automatically creates directory structures for each run
- Creates snapshots of flow scripts for reproducibility
- Supports multiple execution modes (local, grid, SGE, LSF)
- Provides utilities for file management, disk usage, and search operations

## Key Features

### Task Scheduling and Dependencies

- **Automatic dependency management**: Define task relationships with mother-child dependencies
- **Parallel execution**: Tasks run in parallel by default
- **Sequential grouping**: Group tasks for sequential execution when needed
- **Flexible scheduling**: Support for local, SSH grid, SGE, and LSF execution modes

### Directory Structure

- **Automatic run directories**: Creates unique run directories for each flow execution
- **Task isolation**: Each task runs in its own directory with symlinks to project data
- **Environment setup**: Pre-defined environment variables for task context
- **Flow snapshots**: Automatically saves flow script snapshots for reproducibility

### Scripting Framework

- **Bash-based**: Uses bash for task commands
- **TCL integration**: Generic Config toolkit for MMMC/OCV configuration
- **Flow composition**: Source and compose multiple flow scripts
- **Interactive prompts**: User prompts for flow control and options

## Help and Documentation

### Help Options

```bash
# Show help with optional filters
gflow -help [<filter>]

# Show script content with optional filters
./flow.gf -info [<filter>]
```

### Key Commands

```bash
# Task management
gf_create_task -name <name> [-mother <task>] [-cpu N] [-mem N]
gf_set_task_command '<command>'
gf_submit_task

# Flow control
gf_source [-once] <script>
gf_set_flow_options [-local|-grid|-sge|-lsf] [options]
gf_get_task_dir <task> -variable <name>

# Dependencies
gf_want_task <task> [-variable <name>]
gf_wait_task <task>

# Status messages
gf_info "message"     # Informational message
gf_warning "message"  # Warning message
gf_error "message"    # Error message
gf_fatal "message"    # Fatal error message
```

> **Tip:** Run `gflow -help` for comprehensive documentation on all available commands and options.

## Architecture

```text
gflow/
├── bin/                     # Core utilities and helpers
│   ├── gflow                # Main flow scheduler (bash wrapper)
│   ├── gconfig.tcl          # Generic Config TCL toolkit (MMMC/OCV)
│   ├── disk_usage           # Disk usage reporting utility
│   ├── relink_files         # Symlink repair utility
│   ├── search_files         # File search and repair utility
│   ├── search_cells         # Cell search utility
│   ├── trace_timing.tcl     # Timing trace utility
│   ├── grid.submit          # Grid submission script (SSH/SGE/LSF)
│   ├── grid.status          # Grid status utility
│   └── less_colored         # Colored file viewer
├── integration/             # Shell and editor integration files
│   ├── bashrc.*             # Bash shell integration snippets
│   ├── nedit.rc             # NEdit editor configuration
│   └── gnome-terminal.xml   # GNOME Terminal profiles
└── templates/               # Project templates and demo flows
    ├── project/             # Full ASIC project template 
    │                        # (see templates/project/README.md)
    └── demo/                # Demo scripts illustrating core features
                             # (see templates/demo/README.md)
```

## Quick Start

### Installation

```bash
# Clone Generic Flow from GitHub
git clone https://github.com/32xlr8/gflow

# .. or from GitFlic
git clone https://gitflic.ru/project/32xlr8/gflow

# Make the main script executable
chmod +x gflow/bin/gflow

# OPTIONAL: Add to PATH environment and verify installation
export PATH="$PWD/gflow/bin:$PATH"
gflow -help
```

### Running a Flow

Create a simple flow script (`my_flow.gf`). This script demonstrates a minimal two‑task flow with a dependency:

```bash
#!./gflow/bin/gflow

# ---------------------------------------------------
# Task 1 – independent
# ---------------------------------------------------
gf_create_task -name Task1
gf_set_task_command '
    echo "Starting Task1"
    date
'
gf_submit_task

# ---------------------------------------------------
# Task 2 – depends on Task1
# ---------------------------------------------------
gf_create_task -name Task2 -mother Task1
gf_set_task_command '
    echo "Task2 runs after Task1"
    date
'
gf_submit_task
```

Make flow executable:

```bash
chmod +x ./my_flow.gf
```

Run the flow:

```bash
./my_flow.gf
```

> **Expected output:** A `my_flow/` directory will be created containing task subdirectories with logs and output files.

## Most Popular Command Quick Reference

Below is a concise cheat‑sheet of the commands you will use most often when writing or running Generic Flow scripts. Each entry shows the basic syntax and a short example.

| Command | Purpose | Typical Usage |
|---------|---------|---------------|
| `gf_create_task -name <Task> [-mother <Parent>] [-cpu N] [-mem M]` | Define a new task | `gf_create_task -name Synthesize -cpu 8 -mem 16` |
| `gf_wait_task <Task> [-variable <name>]` | Wait for tasks to finish before continuing | `gf_wait_task Report` |
| `gf_want_task <Task> [-variable <name>]` | Force dependency on successful completion | `gf_want_task Place` |
| `gf_set_task_command '<cmd>'` | Set the command that the task will execute | `gf_set_task_command 'bash script.sh'` |
| `gf_add_shell_commands -init '<commands>'` | Add shell commands before tool starts | `gf_add_shell_commands -init 'export PATH="${PATH}:${PWD}"'` |
| `gf_add_tool_commands -ext <ext> -arg <args> '<commands>'` | Append custom tool commands | `gf_add_tool_commands -ext sh -arg "-e" 'echo "Running"'` |
| `gf_choose -variable VAR -prompt "<message>" -keys <variants>` | Interactive prompt for user input | `gf_choose -variable CHOICE -prompt "Yes or No?" -keys YN` |
| `gf_submit_task [-silent] [-wait <Task>...] [-want <Task>...]` | Submit the current task to the scheduler | `gf_submit_task` |
| `gf_set_flow_options [-local\| -grid\| -sge\| -lsf] [-dir <run_dir>] [-today]` | Configure flow‑wide options | `gf_set_flow_options -dir ./runs -today` |
| `gf_set_task_options [-tasks <pattern>] [-cpu N] [-mem M] [-local\| -grid\| -sge\| -lsf]` | Set default options for task groups | `gf_set_task_options -tasks '*Gen*' -cpu 4 -mem 8000 -grid` |
| `gf_source [-once] <file.gf>` | Source another `.gf` script | `gf_source ../templates/project/project.common.gf` |

These commands cover the majority of day‑to‑day interactions with Generic Flow: creating tasks, defining what they do, managing dependencies, configuring the overall flow, and providing user feedback.

For additional information, please run `gflow -help`.

## Core Concepts

### Tasks (basic unit of work)

Tasks are the fundamental units of work in Generic Flow. Each task:

- Has a unique name
- Runs in its own directory
- Has access to project-wide directories via symlinks
- Can depend on other tasks
- Produces logs, reports, and output files

### Flows (script orchestration)

A flow is a script that defines and executes tasks. Flows:

- Are bash scripts starting with `#!/path/to/bin/gflow`
- Can source other flow scripts
- Can include task selection prompts
- Support conditional execution based on user input

### Tasks Directory Structure

When a task runs, it executes from:

```
$GF_RUN_DIR/tasks/$TASK_NAME/
```

Where:
- `$GF_RUN_DIR` = `./my_flow/` (run directory)
- `$TASK_NAME` = `Task1`, `Task2`, `...` (current task name)

### Environment Variables

| Variable | Description |
|----------|-------------|
| `$GF_RUN_DIR` | Run directory path |
| `$GF_WORK_DIR` | Working directory |
| `$GF_RUN_NAME` | Run name |
| `$GF_RUN_INDEX` | Unique run index |
| `$TASK_NAME` | Current task name |

## Task Definition

### Basic Task

```bash
# Create a task with a name
gf_create_task -name MyTask

# Set the task command
gf_set_task_command '
    echo "Hello from task"
    date > output.txt
'

# Submit the task to the flow
gf_submit_task
```

### Task Options

```bash
# Set task options
gf_set_task_options MyTask \
    -cpu 4 \
    -mem 8 \
    -group MyGroup \
    -parallel 1
```

### Conditional Task Execution

```bash
# Prompt user for task execution
gf_choose -keep -variable RUN_TASK -keys YN -default Y -prompt "Run task? (Y/N)"

if [ "$RUN_TASK" == "Y" ]; then
    gf_create_task -name MyTaskOptional
    gf_set_task_command 'echo "Running task"'
    gf_submit_task
fi
```

## Task Dependencies

### Mother-Child Dependencies

#### Diagram: Simple Mother-Child

```text
Task1 (Independent) ──────> Task2 (Child of Task1)
      │                           │
      └─────── waits_for ─────────┘
```

```bash
# Task2 waits for Task1
gf_create_task -name Task1
gf_set_task_command 'echo "Task1 running"'
gf_submit_task

gf_create_task -name Task2 -mother Task1
gf_set_task_command 'echo "Task2 running after Task1"'
gf_submit_task
```

### Multiple Dependencies

#### Diagram: Multiple Dependencies (Diamond Pattern)

```text
        Task1 (Root) ─────────>┐
                               ├──> Task3 (Waits for Task1 + Task2)
        Task2 (Root) ─────────>┘
```

```bash
# Task3 waits for Task1 and Task2
gf_create_task -name Task3
gf_want_task Task1 -variable PARENT1
gf_want_task Task2 -variable PARENT2
gf_set_task_command 'echo "Task3 running after Task1 and Task2"'
gf_submit_task
```

### Wait for Last Mother

#### Diagram: Wait for Last Mother

```text
Task3 (Last) ─────────> Task4 (Waits for last Task3)
```

```bash
# Task waits for the last execution of mother task
gf_create_task -name Task4 -mother_last
gf_set_task_command 'echo "Task4 running after last Task3"'
gf_submit_task
```

### Grouping for Sequential Execution

#### Diagram: Sequential Grouping

```text
Group: MyGroup (parallel=2)

Task5 (1/2 in MyGroup) ───────> Task7 (3/2 in MyGroup)
Task6 (2/2 in MyGroup) ───────>
```

```bash
# Tasks in the same group run sequentially
gf_set_task_options Task5 Task6 Task7 -group MyGroup -parallel 2

gf_create_task -name Task5
gf_set_task_command 'echo "Task5 running in group MyGroup"; sleep 1'
gf_submit_task

gf_create_task -name Task6
gf_set_task_command 'echo "Task6 running in group MyGroup"; sleep 1'
gf_submit_task

gf_create_task -name Task7
gf_set_task_command 'echo "Task7 running in group MyGroup"; sleep 1'
gf_submit_task
```

## Flow Execution

### Execution Modes

```bash
# Local execution (default)
gf_set_flow_options -local

# SSH Grid execution
gf_set_flow_options -grid -grid_command "grid.submit $CPU $MEM \"command\" config.grid queue.grid"

# SGE execution
gf_set_flow_options -sge -sge_options "-q all.q -pe servers 4"

# LSF execution
gf_set_flow_options -lsf -lsf_options "-n 4 -R rusage[mem=8000]"
```

### Flow Options

```bash
# Set run directory
gf_set_flow_options -dir ./work_$USER

# Create new run directory each day
gf_set_flow_options -today

# Raise window when done
gf_set_flow_options -raise

# Verbose logs
gf_set_flow_options -verbose
```

### Flow Commands

```bash
# Source another flow script
gf_source my_subflow.gf

# Get task directory for use in another flow
gf_get_task_dir TaskName -variable VAR_NAME

# Submit current flow
gf_submit_flow
```

### Generic Flow SSH Grid Setup

Generic Flow can use a custom grid distribution system based on SSH. To enable grid execution, all machines should be accessible by SSH without password authentication.

1. **Create `config.grid`** (see `templates/config.grid`):
   ```
    # * SSH_HOST NAME CPU RAM LOAD_OFFSET [SSH_OPTIONS]
    * 127.0.0.1 ssh-localhost 8 16 +0.000 -p 22 -X
   ```

2. **Create `queue.grid`** (see `templates/queue.grid`):
   ```bash
   touch queue.grid && chmod a+rw queue.grid
   ```

3. **Allow SSH access with public key**:
   ```bash
   ssh-copy-id 127.0.0.1
   ```

4. **Submit tasks to grid**:
   ```bash
   GRID_BASE_COMMAND='grid.submit ${GF_TASK_CPU} ${GF_TASK_MEM} "${GF_TASK_COMMAND}"'
   gf_set_flow_options -grid -grid_command "${GRID_BASE_COMMAND} config.grid queue.grid"
   ```

### Grid Status

Monitor grid tasks using `grid.status`:
```bash
grid.status config.grid queue.grid
```

The grid system automatically:
- Selects the least loaded host based on CPU/RAM usage
- Tracks running tasks and resources
- Releases resources when tasks complete


## Utility Scripts

### disk_usage

Report disk usage of directories:

```bash
# Report disk usage
disk_usage <directory>

# With options
disk_usage -in /path -threshold 10 -depth 3
```

### relink_files

Repair broken symlinks:

```bash
# List broken symlinks
relink_files <target_dir>

# Repair symlinks
relink_files <search_dir> <target_dir>
```

### search_files

Search for files and repair paths in scripts:

```bash
# Search for files
search_files <directory> -f file1 file2

# Repair files in script
search_files <directory> -s script.gf -w repaired_script.gf
```

### search_cells

Search for cells in library files:

```bash
# Search for cells
search_cells -lib file1.lib file2.lib -cell cell1 cell2
```

### trace_timing.tcl

Trace timing paths in TCL:

```tcl
source trace_timing.tcl
trace_timing -highlight
```


## Configuration

### Generic Config Toolkit (MMMC & OCV)

The Generic Config (`gconfig.tcl`) toolkit provides MMMC (Multiple Mode Multiple Corner) and OCV (On-Chip Variation) configuration:

```tcl
# Source the config
source ./bin/gconfig.tcl

# Define variables
gconfig::define_variables -group "My group" -variables {var1 var2}

# Add file collections (requires tool_steps.gconfig.gf)
gconfig::add_files lib {/path/to/lib/*.lib}

# Configure OCV
gconfig::add_section {
    -views {* tt 1p000v * * s} {$cell_data 0.0}
}
```

## Demo Scripts

The demo scripts (`templates/demo/`) are small, self‑explaining flows that showcase the core features of Generic Flow (task creation, dependencies, grid submission, etc.).
Run them individually to verify your installation, e.g.:

```bash
cd templates/demo/01-shell
./shell.gf
```

For a full list of demo scripts and their purpose, see the dedicated demo README: `templates/demo/README.md`.

## Project Template

The project template (`templates/project/`) contains a full‑featured ASIC design flow, complete with block templates, flow orchestration, variable glossaries, and placeholder checklists.

It is the starting point for real ASIC projects. After cloning the repo you can create a new design by copying the template:

```bash
mkdir my_asic_proj && cd my_asic_proj
cp -R /path/to/gflow/templates/project/* .
```

Then follow the **Quick‑Start** guide in `templates/project/README.md` to customise placeholders, add RTL, and run the master flow.

## See Also

- **[/RELEASE.md](RELEASE.md)** - Version history and release notes
- **[Generic Flow Binaries](bin/README.md)** - Detailed documentation for all utilities and tools
- **[Generic Flow Demo](templates/demo/README.md)** - Learn with working demo examples
- **[Generic Flow Project Template](templates/project/README.md)** - Complete project setup guide
- Run `gflow -help` for command‑line documentation

## License

```
Generic Flow v5.6.2 (December 2026)

Copyright 2011-2026 Gennady Kirpichev

https://github.com/32xlr8/gflow.git
https://gitflic.ru/project/32xlr8/gflow

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```
