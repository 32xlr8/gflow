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

# Task3 – depends on Task1
gf_create_task -name Task3
gf_set_task_command '
    echo "Task3 runs after Task1"
    date
    sleep 2
'
gf_submit_task -wait Task1 -silent

# Task4 – depends on Task3
gf_choose -variable CHOICE -prompt "Yes or No?" -keys YN -default Y
if [ "$CHOICE" == "Y" ]; then
    gf_create_task -name Task4
    gf_set_task_command 'bash'
    gf_add_shell_commands -init 'export PATH="${PATH}:${PWD}"'
    gf_add_tool_commands -ext sh -arg "-e" '
        echo "Task4 runs after Task3"
        date
        echo $PATH
        sleep 2
    '
    gf_wait_tasks Task3
    gf_submit_task
fi