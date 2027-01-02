#!/bin/bash

ssh-copy-id 127.0.0.1
GRID_BASE_COMMAND='grid.submit ${GF_TASK_CPU} ${GF_TASK_MEM} "${GF_TASK_COMMAND}"'

# Start grid monitor
touch /tmp/queue.grid
chmod a+rw /tmp/queue.grid
xterm -geometry 150x50 -T 'SSH Grid Monitor' -e "watch -n 1 -q 10 '$PWD/../../../bin/grid.status'  '$PWD/config.grid' '/tmp/queue.grid'" &

# Run flow in the grid
./grid.gf -reset -silent -grid -grid_command "${GRID_BASE_COMMAND} '$PWD/config.grid' '/tmp/queue.grid'"
