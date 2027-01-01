#!../../../bin/gflow 
gf_set_flow_options -dir /tmp

# Task1 – independent
gf_create_task -name Task1
gf_set_task_command '
    echo "Starting Task1"
    date
    sleep 2
'
gf_submit_task

# Task2 – depends on Task1
gf_create_task -name Task2 -mother Task1
gf_set_task_command '
    echo "Task2 runs after Task1"
    date
    sleep 2
'
gf_submit_task

# Task3.* – depends on Task1
# Set task options
gf_set_task_options Task3_* -cpu 4 -mem 8 -group MyGroup -parallel 3
for i in {1..9}; do
    gf_create_task -name Task3_$i
    gf_set_task_command '
        echo "Task3 runs after Task1"
        date
        sleep 4
    '
    gf_submit_task -wait Task1
done

# Task4 – depends on Task3
gf_create_task -name Task4
gf_set_task_command 'bash'
gf_add_shell_commands -init 'export PATH="${PATH}:${PWD}"'
gf_add_tool_commands -ext sh -arg "-e" '
    echo "Task4 runs after Task3"
    date
    echo $PATH
    sleep 2
'
gf_wait_tasks 'Task3_*'
gf_submit_task
