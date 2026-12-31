cd ${WORK:-$PWD}; A=($(python3 body.py addr))
zsh runs.sh $1 $2 $3 bd$1 "exec $A[1]" "exec $A[2]" >/dev/null 2>&1; python3 body.py q/bd$1.log 264.5 400
