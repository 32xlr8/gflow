#!../../../bin/gflow 
gf_set_flow_options -dir /tmp

# Set task options
gf_set_task_options MyTask \
    -cpu 4 \
    -mem 8 \
    -group MyGroup \
    -parallel 1

# Prompt user for task execution
gf_choose -keep -variable RUN_TASK -keys YN -default Y -prompt "Run task? (Y/N)"

if [ "$RUN_TASK" == "Y" ]; then
    gf_create_task -name MyTaskOptional
    gf_set_task_command 'echo "Running task"'
    gf_submit_task
fi


# Task2 waits for Task1
gf_create_task -name Task1
gf_set_task_command 'echo "Task1 running"'
gf_submit_task

gf_create_task -name Task2 -mother Task1
gf_set_task_command 'echo "Task2 running after Task1"'
gf_submit_task


# Task3 waits for Task1 and Task2
gf_create_task -name Task3
gf_want_task Task1 -variable PARENT1
gf_want_task Task2 -variable PARENT2
gf_set_task_command 'echo "Task3 running after Task1 and Task2"'
gf_submit_task


# Task waits for the last execution of mother task
gf_create_task -name Task4 -mother_last
gf_set_task_command 'echo "Task4 running after last Task3"'
gf_submit_task


# Tasks in the same group run sequentially
gf_set_task_options Task5 Task6 Task7 -group MyGroup -parallel 2

gf_create_task -name Task5
gf_set_task_command 'sleep 1; echo "Task5 running in group MyGroup"'
gf_submit_task

gf_create_task -name Task6
gf_set_task_command 'sleep 1; echo "Task6 running in group MyGroup"'
gf_submit_task

gf_create_task -name Task7
gf_set_task_command 'sleep 1; echo "Task7 running in group MyGroup"'
gf_submit_task



