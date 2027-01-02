# Generic Flow Binaries v5.7.1

The `bin/` directory contains the core utilities for the Generic Flow framework, including the main task scheduler (`gflow`) and supporting tools for grid management, file system operations, and search utilities.

## Table of Contents

- [Main Flow Scheduler](#main-flow-scheduler)
  - [gflow](#gflow)
- [Grid Management Tools](#grid-management-tools)
  - [grid.submit](#gridsubmit)
  - [grid.status](#gridstatus)
- [File System Utilities](#file-system-utilities)
  - [disk_usage](#disk_usage)
  - [relink_files](#relink_files)
  - [search_cells](#search_cells)
  - [search_files](#search_files)
- [TCL Configuration Tools](#tcl-configuration-tools)
  - [gconfig.tcl](#gconfigtcl)
  - [trace_timing.tcl](#trace_timingtcl)
- [Viewer Utilities](#viewer-utilities)
  - [less_colored](#less_colored)
- [Architecture Patterns](#architecture-patterns)
- [Common Task Patterns](#common-task-patterns)
  - [Task Creation Examples](#task-creation-examples)
  - [Common Utility Function Usage](#common-utility-function-usage)
- [See Also](#see-also)

## Main Flow Scheduler

### gflow

The primary script for task scheduling and flow control in Generic Flow.

**Purpose:** Creates, manages, and submits tasks with dependency tracking, resource allocation, and distributed execution support.

**Key Features:**
- Task creation with dependencies (`gf_create_task`)
- Resource allocation (CPU, memory)
- Multiple execution modes (local, SGE, LSF, SSH grid)
- Task grouping and parallelization
- Auto-restart and incremental execution support
- Flow step system for content expansion
- Built-in logging and error handling

**Main Entry Points:**

```bash
# Create and submit a task
gf_create_task -name <task_name> -mother <parent_task> -cpu <cores> -mem <GB>
gf_set_task_command '<command>'
gf_submit_task

# Source flow scripts
gf_source <flow_script>
gf_set_flow_options <options>
```

**Execution Modes:**

| Mode | Description | Use Case |
|------|-------------|----------|
| Local | Direct execution | Single host development |
| SGE | Sun Grid Engine | HPC clusters with SGE |
| LSF | IBM LSF | Enterprise clusters |
| SSH Grid | Distributed SSH | Custom multi-host setups |

## Grid Management Tools

### grid.submit

Submit tasks to a distributed SSH grid with automatic load balancing.

**Purpose:** Distribute computational tasks across multiple hosts based on available resources (CPU/RAM).

**Usage:**

```bash
grid.submit <CPU> <RAM> "<command>" <config.grid> <queue.grid>
```

**Parameters:**
- `<CPU>` - Number of CPU cores required
- `<RAM>` - Memory requirement in GB
- `<command>` - Command to execute remotely
- `<config.grid>` - Configuration file defining available hosts
- `<queue.grid>` - Queue tracking file

**config.grid Format:**
```
* <ssh_host> <hostname> <cpu> <ram> <load_offset> [ssh_options]
# Example:
* 127.0.0.1 ssh-host01 32 512 +0.000 -p 22 -X
```

**Features:**
- Automatic host selection based on load scoring
- Real-time resource tracking
- SSH passwordless authentication required
- Load balancing with configurable offsets

### grid.status

Monitor grid status and resource utilization across all hosts.

**Purpose:** Display current status of running tasks and available resources.

**Usage:**

```bash
grid.status <config.grid> <queue.grid>
```

**Output:**
- Per-host CPU/RAM usage statistics
- Running tasks with timestamps and owners
## File System Utilities

### disk_usage

Report disk usage with configurable filtering and caching.

**Purpose:** Analyze directory sizes and identify large files/directories.

**Usage:**

```bash
# Basic usage
disk_usage <directory>

# Full syntax
disk_usage {-in <directory>} [-out <file>] \
    [-threshold <value>] [-depth <value>] [-exclude <regexp>] \
    [-cache <file> [-no_update|-reset_cache]]
```

**Options:**

| Option | Description | Default |
|--------|-------------|---------|
| `-in` | Directory to scan | Required |
| `-out` | Write report to file | stdout |
| `-threshold` | Minimum size in GB to report | 5G |
| `-depth` | Maximum directory depth | unlimited |
| `-exclude` | File pattern to exclude | none |
| `-cache` | Cache file for incremental scans (fast) | none |
| `-no_update` | Show cached results without directory scan (fastest) | none |
| `-reset_cache` | Clean cache before directory scan (slow) | none |

### relink_files

Repair broken symbolic links and relink identical files.

**Purpose:** Identify and fix broken symlinks, optionally relink files with identical content.

**Usage:**

```bash
# Find broken symlinks
relink_files <target_dir>

# Repair broken symlinks
relink_files <search_dir> <target_dir>

# Write missing files list
relink_files <target_dir> -missing <file>

# Undo changes
relink_files -undo [<number_of_sessions>]
```

**Options:**

| Option | Description |
|--------|-------------|
| `-in` | Search directory for candidate files |
| `-out` | Target directory to repair |
| `-links` | Follow symbolic links during search |
| `-depth` | Limit search depth |
| `-exclude` | Pattern to exclude from search |
| `-high/-low` | Priority adjustment patterns |
| `-relative` | Create relative symlinks |
| `-test` | Test mode, no changes applied |
| `-undo` | Revert previous changes |

### search_cells

Search for LEF/LIB/GDS/AOCV files containing specific cells.

**Purpose:** Locate library files that contain specified cell definitions.

**Usage:**

```bash
# Search for cells in LEF files
search_cells -lef -in <dirs> -cells <cell_names>

# Search for cells in LIB files
search_cells -lib -in <dirs> -cells <cell_names>

# Extract cell names from netlist
search_cells -netlist <netlist>.v.gz [-out_list <file>]
```

**File Patterns:**

| Type | Pattern |
|------|---------|
| LEF | `*.lef`, `*.tlef` |
| LIB | `*.lib` |
| GDS | `*.gds`, `*.gds2`, `*.gdsii` |
| CDL | `*.cdl`, `*.spi`, `*.spice` |
| AOCV | `*.aocvm`, `*.sbocv` |

**Options:**

| Option | Description |
|--------|-------------|
| `-in` | Root directories to search |
| `-cells` | Cell names to find |
| `-netlist` | Netlist file to extract cell names |
| `-links` | Follow symbolic links |
| `-depth` | Limit search depth |
| `-exclude` | Pattern to exclude |
| `-cache` | Enable caching (default) |
| `-cache_dir` | Cache directory location |

### search_files

Search for files on disk and repair file paths in scripts.

**Purpose:** Find files in directory tree and update script references.

**Usage:**

```bash
# Search for files
search_files <directory> -files <file_names>

# Repair paths in script
search_files <directory> -script <script> -write <output_script>

# Write missing files list
search_files <directory> -script <script> -missing <file>

# Revert file changes
search_files -in <saved_files> -script <script> -backport -write <reverted_script>
```

**Options:**

| Option | Description |
|--------|-------------|
| `-in` | Directory to search or saved file list |
| `-files` | File names to search for |
| `-script` | Script containing file paths to repair |
| `-write` | Output script/directory |
| `-exclude` | Pattern to exclude |
| `-relative` | Use relative paths |
| `-missing` | Write missing files to file |

## TCL Configuration Tools

### gconfig.tcl

MMMC (Multi-Mode Multi-Corner) and OCV (On-Chip Variation) configuration tool.

**Purpose:** Generate TCL configuration for STA (Static Timing Analysis) tools.

**Key Features:**
- Namespace-based configuration management
- Variable definition with groups
- File collection management (lib, sdc, qrc)
- Section-based OCV configuration
- MMMC view generation
- Tcl/Tk GUI support

**Usage:**

```tcl
source gconfig.tcl

# Define variables
gconfig::define_variables -group "My Group" -variables {var1 var2}

# Add file collections
gconfig::add_files lib {<path_to_libs>/*.lib}

# Configure OCV section
gconfig::add_section {
    -views {* tt 1p000v * * s} {$cell_data 0.0}
}
```

### trace_timing.tcl

Timing path tracing and analysis utility.

**Purpose:** Identify and analyze critical timing paths in design.

**Key Features:**
- Clock/data path tracing
- Setup/hold violation analysis
- Latency, skew, slew reporting
- Hierarchical trace with depth control
- Multiple output formats
- Machine-readable output

**Usage:**

```tcl
source trace_timing.tcl

# Trace worst paths
trace_timing -worst

# Trace from/to specific pins
trace_timing -from <pin> -to <pin>

# Trace through clock path
trace_timing -through <clock>

# Generate report
trace_timing -report -show all
```

## Viewer Utilities

### less_colored

Display log files with syntax highlighting.

**Purpose:** View log and text files with color highlighting, optionally with file existence checking.

**Usage:**

```bash
# Display file with less
less_colored <file>

# Display directory logs
less_colored <directory>

# Echo output instead of using less
less_colored <file> -echo

# Highlight file existence
less_colored <file> -files
```

## Architecture Patterns

All bin utilities follow consistent design patterns:

### 1. Generic Flow Integration
```bash
# Source gflow for common functions
source "$GF_TOOL_PATH/gflow" -fatal_exit 2> /dev/null
[[ $? != 0 ]] && echo -e "\n\e[31;41m \e[0m Required Generic Flow binary \e[1m$GF_BIN\e[0m not found\n" && exit 1
```

### 2. Colored Output
All utilities use the same color scheme as gflow for consistent messaging.

### 3. Error Handling
Standardized error messages using `gf_fatal`, `gf_error`, `gf_warning`.

### 4. Help System
Built-in usage information via `GF_TOOL_USAGE` variable.

## Common Task Patterns

### Task Creation Examples

**Simple independent task:**
```bash
gf_create_task -name SimpleTask
gf_set_task_command 'echo "Simple task"'
gf_submit_task
```

**Task with resource requirements:**
```bash
gf_create_task -name LocalTask -cpu 8 -mem 16
gf_set_task_command 'echo "Local task"'
gf_submit_task
```

**Task with dependency:**
```bash
gf_create_task -name DependentTask -mother SimpleTask
gf_set_task_command 'echo "Dependent task"'
gf_submit_task
```

**Grid execution:**
```bash
gf_create_task -name GridTask -grid -cpu 32
gf_set_task_command 'echo "Grid task"'
gf_submit_task
```

### Common Utility Function Usage

**Path manipulation:**
```bash
gf_full_path <relative_path>
gf_relative_path <path1> <path2>
```

**Directory scanning:**
```bash
gf_scan_dirs <path> <filter> <max_depth> <follow_links>
```

**File searching:**
```bash
gf_search_files "<search_patterns>" "<exclude_patterns>"
```

## See Also

- **[/README.md](../README.md)** - Main documentation and quick reference
- **[/RELEASE.md](../RELEASE.md)** - Release notes and version history
- **[Generic Flow Demo](../templates/demo/README.md)** - Demo flows and tutorials
- **[Generic Flow Project Template](../templates/project/README.md)** - Project template guide
- Run `gflow -help` for command‑line documentation
