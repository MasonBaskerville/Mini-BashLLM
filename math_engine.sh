declare -A matrix1
declare -A matrix2
declare -A matrix_output

rows=2
cols=2
#matrix init
matrix_init(){

    local -n target=$1
    local rows=$2
    local cols=$3
    local i j

    for ((i=0; i<rows; i++)); do
        for((j=0; j<cols; j++)); do
            target[$i,$j]=$(awk -v seed="$RANDOM$RANDOM" 'BEGIN { srand(seed); printf "%.16f\n", (rand() * 2)-1}')
        done
    done
}
matrix_print(){
    local -n target=$1
    local rows=$2
    local cols=$3
    local i j

    for ((i=0; i<rows; i++)); do
        for ((j=0; j<cols; j++)); do
            printf "%-22s" "${target[$i,$j]}"
            done
        echo ""
    done
    echo ""
}



matrix_init matrix1 "$rows" "$cols"
matrix_init matrix2 "$rows" "$cols"

matrix_print matrix1 "$rows" "$cols"
matrix_print matrix2 "$rows" "$cols"


