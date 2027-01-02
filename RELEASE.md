# Release Notes - Generic Flow

This document provides a comprehensive history of releases for Generic Flow (gflow), an ASIC design flow automation framework.

## Related Documentation

| File | Purpose |
|------|---------|
| [/README.md](README.md) | Main documentation |
| [Generic Flow Binaries](bin/README.md) | Detailed tool documentation |
| [Generic Flow Demo](templates/demo/README.md) | Demo flow tutorials |
| [Generic Flow Project Template](templates/project/README.md) | Full project template documentation |

---

## Release Summary

| Version | Date | Key Highlights |
|---------|------|----------------|
| 5.7.1 | 2027-01-02 | README restructuring, new demos (09-grid, 10-readme), template cleanup |
| 5.6.2 | 2026-12-28 | README.md overhaul, gconfig qrc options, SSH Grid fixes, voltage variants |
| 5.6.1 | 2026-03-29 | Incremental template, bug fixes, Tempus derates |
| 5.5.4 | 2025-12-31 | ECO DB, DEF in Tempus STA, Git integration |
| 5.5.3 | 2025-10-18 | Bash data-in flow, Tempus split, SSH Grid |
| 5.5.2 | 2025-02-15 | Power view, history tasks, local floorplan |
| 5.5.1 | 2025-02-15 | SDC templates, combined flows, restructured flows |
| 5.5.0 | 2025-02-09 | Initial versioned release |

---

## [5.6.2] - 2026-12-28

### Added
- AI-assisted documentation
- Demo README.md - detailed documentation for demo templates
- Project template README.md - full documentation for project template
- Generic Flow README.md - improved project README

### Fixed
- Bug: calibre.lvs.gf
- Bug: $pvt_t variable in project.gconfig.gf
- Bug: relink_files, files with spaces
- Bug: SSH grid -silent
- Bug: child processes kill

### Updated
- project.gconfig.gf template
- Voltage variants script - command line arguments
- Block-specific voltage variants
- gconfig qrc options
- SSH Grid - specific tasks options
- Block level small fixes
- Skip pins during add_stripes
- gf_show_scripts
- Floorplan: gf_copy_and_source - save script copy before source

### Infrastructure
- README.txt renamed to README.md
- Template structure: demo.2026, project.2026

---

## [5.7.1] - 2027-01-02

### Added
- Demo scripts: `09-grid/` - Grid submission demonstration
- Demo scripts: `10-readme/` - README examples with dependencies and popular commands
- Flow history HTML report generator documentation

### Updated
- README.md - Major restructuring for improved clarity
- Template directories: removed year suffix (`demo.2026` → `demo`, `project.2026` → `project`)
- Project template README - Added flow history HTML report generator documentation
- Demo README - Enhanced documentation with new examples
- gflow -help - Documentation improvements
- Grid utilities: `grid.submit`, `grid.status` - Minor fixes

### Fixed
- Headers across templates
- Grid submission and status tracking

---

## [5.6.1] - 2026-03-29

### Added
- Incremental template support (`blocks/template.incr/`)
- Headers updated to 5.6.2  across all templates

### Fixed
- Bug: "Argument list too long" error (in `bin/gflow`)
- Bug: hierarchical variables (in `gf_expand_content`)
- Bug: `set_multicycle_path` command
- Bug: `gf_report_timing_groups` command
- Fix: SDC template (`func.sdc`)
- Fix: Calibre paths

### Updated
- Scripts per block
- Tempus timing with derates support (`update_delay_corner`)
- SSH grid update
- Template rename: `demo.2025` → `demo.2026`, `project.2025` → `project.2026`

---

## [5.5.4] - 2025-12-31

### Added
- `gf_add_tool_commands -exact -from` for Calibre rule files
- Git module integration (gflow as git submodule)
- GitFlic integration
- Option: ECO DB (for Tempus)
- Option to disable DEF in Tempus STA
- Use DEF for Tempus STA by default

### Fixed
- Calibre rules files usage
- Genus syntax bug workaround
- Headers in templates
- RC factors bug
- Comments in templates
- Fix: Calibre, paths

### Updated
- Templates (project.2025 → project.2026 naming)
- Headers to include project version info
- README.txt renamed to README

---

## [5.5.3] - 2025-10-18

### Added
- Feature: bash data-in flow (`bash.in.gf`)
- Feature: `tempus.sta.split` (Tempus split flow templates)
- Split RC (Root Clock)
- `-export_top_pg_nets` option for physical netlist export
- SSH Grid options support
- Header: `bash.in.gf`
- Script: `print_flow_history.pl -html`
- Plugin versions header

### Fixed
- Fix: `print_flow_history`
- Fix: `project.gconfig - pvt_p` variable
- Fix: `-tasks` option for separate tasks definition
- Fix: Empty Calibre rules
- Fix: Hierarchical power net names
- Fix: `update_delay_corner` after `commit_power_intent`
- Fix: optional SDF views, TempusOut reports
- Fix: Infinite wait for disabled task

### Updated
- `block.common`
- `voltus.gui.gf`
- GIT/Mercury ignore files
- Makefile updates
- Quantus: flat global nets list
- Voltus: use dummy GDS in complicated flows

---

## [5.5.2] - 2025-02-15

### Added
- Power view support for `block.voltus`
- History tasks control in `block.common`
- Local floorplan - `innovus.fp`
- Genus: `optimize_merge_flops`
- Display netlist files
- Print loaded databases to log
- `voltus.dynamic.split.gf` template
- `print_runs_history_html.pl` moved to `tools/`
- History tasks in all block templates

### Fixed
- Bug: TWF analysis view name for Voltus
- Fix: voltus `-em_models`
- Fix: `innovus.metric`
- Comments in RC_CORNERS
- Ignore list
- Special route reset - `init.pg.default.tcl`
- `print_runs_history_html.pl` - text status and colors
- Voltus GUI
- Tempus GUI (multiple fixes: tepus.gui → tempus.gui)
- Paths to gift tools
- `parse_run`
- Script paths in `block.common`
- gf_show_scripts - sort and floorplan

### Updated
- Voltus flows and templates
- History tasks in block templates
- flow.history.gf
- Move gift scripts to tools directory
- Voltus GUI.gf

---

## [5.5.1] - 2025-02-15

### Added
- AOCV libraries support - `block.voltus`
- Voltus static - split power/rail flow (`voltus.static.split.gf`)
- Voltus VOLTUS_PGV_LIBS fix
- Combined flow.gf (140 lines)
- Innovus/Tempus SDF generation
- Makefile update with tabulations fix and intermediate databases
- SDC templates (`design.sdc`, `func.sdc`, `uncertainty.*.sdc`)
- External Innovus interactive scripts
- Tempus flow templates
- Voltus flow templates
- Quantus flow templates

### Fixed
- Scripts paths and paths to scripts
- Ignore gflow repo dir
- Placeholders in templates
- Demos files comments

### Updated
- Re-structured flows (15 template files with 3469 lines added)
- Demos
- gf_show_scripts - Floorplan and sort improvements
- Template structure: `blocks/template/` with all tool flows

---

## [5.5.0] - 2025-02-09

### Added
- Project template renamed: `project_template.2023` → `project.2025`
- Tool flow templates moved to: `blocks/template/`
- Glob support in file names (Generic Config)
- Disk usage utility improvements
- SSH grid fix and update
- Grid usage update
- `-tasks` option for task selection

### Fixed
- Bug fixes for multiple components
- Cadence flow updates
- Temperature variants script

### Updated
- Templates structure with `blocks/template/` directory
- Removed `new_block`, `new_flow`, `new_project` utilities
- Moved block templates to `blocks/template/`
- All tool-specific flows consolidated in `blocks/template/`

---

## About Generic Flow

Generic Flow (gflow) is a bash-based task scheduling and automation framework designed for ASIC design flows. It provides automatic dependency management, directory structure creation, and flow snapshots for reproducible chip design workflows.

For more information, see the [README](README.md) and [LICENSE](LICENSE).
