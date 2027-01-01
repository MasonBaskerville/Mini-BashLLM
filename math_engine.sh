
rows=3
cols=3
#matrix init
matrix_rand(){

    local -n target=$1
    local rows=$2
    local cols=$3
    local i j

    target[rows]=$rows
    target[cols]=$cols


    for ((i=0; i<rows; i++)); do
        for((j=0; j<cols; j++)); do
            target[$i,$j]=$(awk -v seed="$RANDOM$RANDOM" 'BEGIN { srand(seed); printf "%.16f\n", (rand() * 2)-1}')
        done
    done
}

matrix_0(){
    local -n target=$1
    local  rows=$2
    local  cols=$3
    local i j

    target[rows]=$rows
    target[cols]=$cols

    for ((i=0; i<rows; i++)); do
        for ((j=0; j<cols; j++)); do
            target[$i,$j]=0
        done
    done
}

matrix_1(){
    local -n target=$1
    local rows=$2
    local cols=$3
    local i j

    target[rows]=$rows
    target[cols]=$cols

    for ((i=0; i<rows; i++)); do
        for ((j=0; j<cols; j++)); do
            target[$i,$j]=1
        done
    done
    
}

matrix_id(){
    local -n target=$1
    local grid=$2
    local i j

    target[rows]=$grid
    target[cols]=$grid

    for ((i=0; i<grid; i++)); do
        for ((j=0; j<grid; j++)); do
            if [[ $j == $i ]]; then
                target[$i,$j]=1
            else
                target[$i,$j]=0
            fi
        done
    done

}

matrix_add(){

    if [[ $# -lt 3 ]]; then
        echo "Error: invalid arguments!"    >&2
        return 1
    fi

    local -n matA=$1
    local -n matB=$2
    local -n output=$3

    local r=${matA[rows]}
    local c=${matA[cols]}
    local i j

    if [[ "$r" != "${matB[rows]}" || "$c" != "${matB[cols]}" ]]; then
        echo "Error: matrix dimensions mismatch." >&2
        return 1
    fi

    output[rows]=$r
    output[cols]=$c

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" -v b="${matB[$i,$j]}" 'BEGIN { printf "%.16f\n", a + b }')
        done
    done

}

matrix_sub(){
    if [[ $# -lt 3 ]]; then 
        echo "Error: invalid arguments!" >&2
        return 1
    fi

    local -n matA=$1
    local -n matB=$2
    local -n output=$3

    local r=${matA[rows]}
    local c=${matA[cols]}
    local i j

    if [[ "$r" != "${matB[rows]}" || "$c" != "${matB[cols]}" ]]; then
        echo "Error: matrix dimensions mismatch." >&2
        return 1
    fi

    output[rows]=$r
    output[cols]=$c

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" -v b="${matB[$i,$j]}" 'BEGIN { printf "%.16f\n", a - b }')
        done
    done
}

matrix_element_multiply(){
    if [[ $# -lt 3 ]]; then
        echo "Error: invalid arguments!" >&2
        return 1
    fi

    local -n matA=$1
    local -n matB=$2
    local -n output=$3


    local r=${matA[rows]}
    local c=${matA[cols]}
    local i j

    if [[ "$r" != "${matB[rows]}" || "$c" != "${matB[cols]}" ]]; then
        echo "Error: matrix dimension mismatch." >&2
        return 1
    fi

    output[rows]=$r
    output[cols]=$c

    for ((i=0; i<r; i++)); do
        for((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" -v b="${matB[$i,$j]}" 'BEGIN { printf "%.16f\n", a * b }')
        done
    done
        
}

matrix_multiply(){
    if [[ $# -lt 3 ]]; then
        echo "Error: invalid arguments!" >&2
        return 1
    fi

    local -n matA=$1
    local -n matB=$2
    local -n output=$3

    local r=${matA[rows]}
    local c=${matA[cols]}
    local i j k

    if [[ "$r" != "${matB[rows]}" || "$c" != "${matB[cols]}" ]]; then
        echo "Error: matrix dimension mismatch." >&2
        return 1
    fi

    output[rows]=$r
    output[cols]="${matB[cols]}"

    for ((i=0; i<r; i++)); do
        for ((j=0; j< "${matB[cols]}"; j++)); do
            local sum=0
            for ((k=0; k<c; k++)); do
                sum=$(awk -v sum="$sum" -v a="${matA[$i,$k]}" -v b="${matB[$k,$j]}" 'BEGIN { printf "%.16f\n", sum + (a * b) }')
            done
            output[$i,$j]=$sum
        done
    done
}

matrix_transpose(){
    if [[ $# -lt 2 ]]; then
        echo "Error: invalid arguments!" >&2
        return 1
    fi

    local -n matA=$1
    local -n output=$2

    local r=${matA[rows]}
    local c=${matA[cols]}

    local i j

    output[rows]=$c
    output[cols]=$r

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$j,$i]=${matA[$i,$j]}
        done
    done
}

matrix_scale(){
    if [[ $# -lt 3 ]]; then
        echo "Error: invalid arguments!" >&2
        return 1
    fi

    local -n matA=$1
    local -n output=$2
    local scale=$3

    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    output[rows]=$r
    output[cols]=$c

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" -v scale=$scale 'BEGIN { printf "%.16f\n", a * scale }')
        done
    done
}

matrix_dot(){
    local -n matA=$1
    local -n matB=$2
    local -n target=$3 # the scalar returned

    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    if [[ "$r" != "${matB[rows]}" || "$c" != "${matB[cols]}" ]]; then
        echo "Error: matrix dimension mismatch." >&2
        return 1
    fi

    target=0

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            target=$(awk -v a="${matA[$i,$j]}" -v sum=$target -v b="${matB[$i,$j]}" 'BEGIN { printf "%.16f\n", sum + (a * b) }')
        done
    done
    
}

matrix_sum(){
    local -n matA=$1
    local -n target=$2    
    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    target=0

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            target=$(awk -v sum=$target -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", sum + a }')
        done
    done
}

matrix_mean(){
    local -n matA=$1
    local -n target=$2
    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    target=0
    
    if (( r * c <= 0)); then
        echo "Error: empty dimensions!" >&2
        return 1
    fi


    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            target=$(awk -v sum=$target -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", sum + a }')
        done
    done
    target=$(awk -v sum=$target -v a="$r" -v b="$c"  'BEGIN { printf "%.16f\n", sum / (a * b) }')
    

}


matrix_print(){
    local -n target=$1
    local rows=${target[rows]}
    local cols=${target[cols]}
    local i j

    for ((i=0; i<rows; i++)); do
        for ((j=0; j<cols; j++)); do
            printf "%-22s" "${target[$i,$j]}"
            done
        echo ""
    done
    echo ""
}


declare -A matrixA
declare -A matrixB
declare -A num

matrix_rand matrixA "$rows" "$cols"
matrix_rand matrixB "$rows" "$cols"

matrix_mean matrixA num

echo "$num"

