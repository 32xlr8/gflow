# Generic Flow Project Template v5.6.2

## Overview

Generic Flow is a tool for generating and running Linux scripts.
Project template particularly used in ASIC design flows with EDA tools like Genus, Innovus, Tempus, Quantus, Voltus, Calibre, and others.

## Project Directory Structure

### Project Root:

```
project/
├── gflow/             # Generic Flow clone (git clone http://github.com/32xlr8/gflow)
├── blocks/
│   ├── my_block/          # Your block directory (created by user)
│   │   ├── flow.gf            # Flow script (COPY from ../template/ if customized)
│   │   ├── block.common.gf    # Block common settings (COPY from ../template/)
│   │   ├── block.*.gf         # Tool-specific configs (COPY from ../template/)
│   │   └── work_$USER/        # User-specific working directory
│   │       └── $FLOW.$DATE/   # Run directory
│   │           ├── in/              # Symlinks to ../../in
│   │           ├── out/             # Output data
│   │           ├── reports/         # Reports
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

## Key Concept: Template vs Block

### Template Directory (`blocks/template/`)

- **NOT read-only** - it is a reference block with best practices
- Updated while project is active with improvements
- Users can see diff between their block and template to check for updates
- This is **optional** - you can use it as reference or ignore it

### Block Directory (`blocks/my_block/`)

- **Your working directory** - contains your block configuration
- Copy files from `template/` or `template.incr/` as starting point
- You can modify block settings directly here

### Flow File Strategy

1. **Default**: Flow files are sourced from `../template/flow.gf` (no copy needed)
2. **Customized**: If your block flow differs, copy `flow.gf` to your block and modify
   - This is an indicator that changes are needed
   - Later, changes can be ported back to `template/flow.gf`

## Task Execution Context

### Working Directory

**Task runs from:** `project/blocks/my_block/work_$USER/$FLOW.$DATE/tasks/$TASK/`

When task starts:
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

All non-absolute paths in task commands are relative to the task directory:

| Task Path | Resolves To | Description |
|-----------|-------------|-------------|
| `./in/` | `../../in/` | Project input data |
| `./out/` | `../../out/` | Project output data |
| `./reports/` | `../../reports/` | Project reports |
| `./logs/` | `../../logs/` | Project logs |
| `./scripts/` | `../../scripts/` | Project scripts |

## Setup Sequence

### Step 1: Project Setup

```bash
# Create project directory
mkdir /my/project/directory/
cd /my/project/directory/

# Clone Generic Flow
git clone http://github.com/32xlr8/gflow

# Copy project template
cp -R gflow/templates/project.2026/* .
```

### Step 2: Customize Project Files

**Edit `project.common.gf`:**
- Set tool paths (genus, innovus, tempus, voltus, calibre, quantus)
- Configure GF options (`-local`, `-sge`, `-lsf`, `-grid`)
- Set license paths
- Configure temporary directories

**Edit `project.gconfig.gf`:**
- Set OCV margins
- Configure PVT variables
- Set derating scenarios

**Edit `project.*.gf` files:**
- Tool-specific paths and settings

### Step 3: Block Setup

```bash
# Create block directory
mkdir blocks/my_block/

# Option A: Copy only configuration files (no flows)
cp blocks/template/block.common.gf blocks/my_block/
cp blocks/template/block.genus.gf blocks/my_block/
cp blocks/template/block.innovus.gf blocks/my_block/
# ... copy other tool configs

# Option B: Copy everything including flows (for customization)
cp blocks/template/* blocks/my_block/
```

### Step 4: Customize Block Files

**Edit `blocks/my_block/block.common.gf`:**
```bash
# Set design name
DESIGN_NAME="my_block"

# Set RTL files
RTL_FILES='
    my_block.sv
'

# Set library files
CADENCE_TLEF_FILES='
    /path/to/technology.tlef
'
LEF_FILES='
    /path/to/standard_cell.lef
    /path/to/macro.lef
'

# Configure MMMC files
gconfig::add_files lib {
    /path/to/liberty/lib_*.lib
}
gconfig::add_files sdc {
    ../../scripts/func.sdc
}
```

**Edit `blocks/my_block/block.*.gf`:**
- Tool-specific switches (nldm/ecsm/ccs)
- OCV settings
- Flow effort settings
- Cell lists (clock buffers, fillers, etc.)

**If you copied flow.gf:**
- Edit `blocks/my_block/flow.gf` to customize your flow
- Later, consider porting changes back to `blocks/template/flow.gf`

### Step 5: Data Preparation

```bash
# Place RTL files
mkdir -p blocks/my_block/data/
cp my_block.sv blocks/my_block/data/

# Place constraints
mkdir -p blocks/my_block/scripts/
cp constraints.sdc blocks/my_block/scripts/

# Place floorplan (optional)
cp floorplan.fp blocks/my_block/data/
```

### Step 6: Run Flow

**If NOT copied flows:**
```bash
cd blocks/my_block/
../template/flow.gf
```

**If COPIED flows (customized flow.gf):**
```bash
cd blocks/my_block/
./flow.gf
```

The flow will prompt you to enable/disable each tool flow (Y/N).

## Pre-Flow Setup: Required Individual Flows

Before running the full master flow (`flow.gf`), you must first run individual flows to set up the design properly. Each flow handles a specific stage of the ASIC design process.

### Setup Sequence

Run individual flows in order:

```bash
cd blocks/my_block/
../template/genus.fe.gf    # Run synthesis
../template/innovus.fp.gf  # Run floorplan
../template/innovus.be.gf  # Run backend implementation
../template/flow.gf        # Then run full master flow
```

### Notes

- Each flow will prompt you to enable/disable specific tasks
- Complete one flow successfully before starting the next
- Review reports and logs after each flow for issues
- The master flow (`flow.gf`) orchestrates all individual flows

## Template Management Modes

There are two template management strategies, each suited for different team structures. Strategy modes can be mixed in a project depending on block owner qualification.

### Mode 1: template (Scalable, Experienced Engineers)

**Best for:** Teams with experienced engineers who own individual blocks

- Blocks are using `template/` as reference, engineers are using their own block settings copy
- Every user owns block settings and scripts (can differ significantly between blocks)
- Changes in `template/` are NOT immediately applied
- Block owners decide whether/when to apply template changes

**Pros:**
- Better scalability (blocks can evolve independently)
- More autonomy for block owners
- Template updates are opt-in

**Cons:**
- More responsibility on block owners to keep up with template updates
- Potential for template drift between blocks

**Workflow:**
```bash
# Check for template changes
diff -r ../template/ ./
meld ../template/ ./

# Apply template changes when ready
cp ../template/block.common.gf ./
```

### Mode 2: template.incr (Push-button, Less Experienced Engineers)

**Best for:** Startups with many low/mid-level engineers and not enough experienced ones

- Reference block `template/` owned by experienced engineers
- Block owners are using `template.incr/` as block templates and run flows configured in `template/` with low customization
- Template changes are immediately applied to all blocks
- Template is a bottleneck (many blocks can stop waiting for critical fixes)
- Every template change must be carefully validated before merge

**Pros:**
- Simpler for engineers with less experience
- Faster onboarding
- Consistent flows across all blocks

**Cons:**
- Worse scalability (template changes affect all blocks)
- Template is a bottleneck for critical fixes
- Less flexibility for block-specific needs
- Difficult to change scripts closer to tapeout project phase

**Workflow:**
```bash
../template/flow.gf   # Run flows from template
```

## Flow Execution Pattern

### Master Flow (`../template/flow.gf`)

1. Sources all configuration files from project and block
2. Prompts for enabled flows
3. Chains tasks with dependencies

### Task Dependencies

- Tasks can have mothers (parent tasks)
- `gf_submit_task -mother $PARENT_TASK` - waits for parent
- `gf_submit_task -mother_last` - waits for last mother task

### Parallel Execution

- Tasks run in parallel by default
- Group tasks for sequential execution:
```tcl
gf_set_task_options Task1 Task2 -group MyGroup -parallel 1
```

### Grid Scheduling

- `-local` - Run on local host
- `-grid` - Run via SSH grid
- `-sge` - Run via SGE
- `-lsf` - Run via LSF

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
| `flow.history.gf` | Flow history log |
| `bash.in.gf` | Bash initialization |
| `genus.fe.gf` | Front-end synthesis (elaborate → syn_gen → syn_map → syn_opt) |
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
| `quantus.out.split.gf` | Split-mode extraction |
| `tempus.tso.gf` | Timing signoff ECO script generation|
| `innovus.tso.gf` | ECO script implementation |
| `tempus.sta.gf` | Static timing analysis |
| `tempus.sta.split.pvt.gf` | Split-mode STA (PVT) |
| `tempus.sta.split.rc.gf` | Split-mode STA (RC) |
| `tempus.sta.split.views.gf` | Split-mode STA (views) |
| `tempus.out.gf` | Tempus output generation |
| `tempus.out.split.pvt.gf` | Split-mode output (PVT) |
| `tempus.out.split.views.gf` | Split-mode output (views) |
| `tempus.gui.gf` | Tempus interactive GUI |
| `voltus.pgv.gf` | Power grid view (.cl) generation |
| `voltus.static.gf` | Static power/rail analysis |
| `voltus.static.split.gf` | Split-mode static analysis |
| `voltus.dynamic.gf` | Dynamic power analysis |
| `voltus.dynamic.split.gf` | Split-mode dynamic analysis |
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

## Common Commands

```bash
# From project root directory
cd /my/project/

# From block directory
cd blocks/my_block/

# Run master flow (if NOT copied flow.gf)
../template/flow.gf

# Run local flow (if COPIED flow.gf)
./flow.gf

# Run individual flow
../template/genus.fe.gf
../template/innovus.fp.gf

# Check diff between your block and template
diff -r ../template/ ./

# From within a task directory
cd work_$USER/$FLOW.$DATE/tasks/$TASK/
./start.sh
```

## Log and Flow Snapshot Files

| File | Location | Description |
|------|----------|-------------|
| `run.*.log` | `$FLOW.$DATE/logs/` | Main flow log |
| `$TASK.log` | `$FLOW.$DATE/logs/` | Task log |
| `$FLOW.$INDEX.gf` | `$FLOW.$DATE/scripts/` | Flow script snapshot |
| `$FLOW.sources.$INDEX.gf` | `$FLOW.$DATE/scripts/` | Flow dependencies snapshot |

## Tips

1. **Template is a reference** - it can be modified as project evolves
2. **Check template diff** - compare your block with template to see updates
3. **Flow files can be copied** - if customized, copy to block and modify
4. **Port changes back** - consider moving block-specific changes to template
5. **Run flows as `../template/flow.gf`** if NOT copied, `./flow.gf` if COPIED
6. **Check logs** in `$FLOW.$DATE/logs/` for debugging
7. **Use `-local` mode** for testing before grid
8. **Backup** important data before running flows

## Project-based Data Directories

| Directory | Purpose | Control |
|-----------|---------|---------|
| `/data` | Project-specific data | Project lead |
| `/xfer` | Transferred external data | Data administrator |
| `./blocks/$BLOCK/data` | Local block data | Block owner |
