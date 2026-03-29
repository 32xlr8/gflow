################################################################################
# Generic Flow v5.5.4 (December 2025)
################################################################################
#
# Copyright 2011-2026 Gennady Kirpichev
#
#    https://github.com/32xlr8/gflow.git
#    https://gitflic.ru/project/32xlr8/gflow
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
################################################################################
# Filename: templates/project.2026/blocks/template/block.calibre.gf
# Purpose:  Block-specific Calibre configuration and flow steps
################################################################################

gf_info "Loading block-specific Calibre steps ..."

################################################################################
# Flow options
################################################################################

# # Limit simultaneous tasks count
# gf_set_task_options Dummy DRC LVS -group Heavy -parallel 1

# Tasks to run
# gf_set_task_options -disable Dummy
# gf_set_task_options -disable DRC
# gf_set_task_options -disable LVS
gf_set_task_options -disable Bumps
gf_set_task_options -disable Antenna

################################################################################
# Flow variables
################################################################################

# # Nets to connect virtually during LVS
# <PLACEHOLDER>
# LVS_VIRTUAL_NET_CONNECT="POC VDD VSS VSSPST VDDPST AVDD AVSS"

# Sed commands to replace LEF metal layer names with GDS text layer numbers 
MAP_PORT_NAMES_SED_SCRIPT='
    s| M\([123456789]\) | 13\1 |
    s| M1\([0123456789]\) | 14\1 |
    s| AP | 126 |
'

################################################################################
# Additional files content
################################################################################

# Additional port labels for LVS
gf_create_step -name lvs_user_port_labels '
    # LAYOUT TEXT "POC" 0.0 0.0 M5 `$DESIGN_NAME`
    # LAYOUT TEXT "ESD" 0.0 0.0 M5 `$DESIGN_NAME`
    # LAYOUT TEXT "RTE" 0.0 0.0 M5 `$DESIGN_NAME`
'

# Empty cells spice for LVS
gf_create_step -name lvs_empty_cells_spice '
    .SUBCKT `$DESIGN_NAME`_dummy_fill
    .ENDS
'
