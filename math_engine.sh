
rows=3
cols=3
min=-1
max=1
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

matrix_max(){
    local -n matA=$1
    local -n target=$2
    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    local max=${matA[0,0]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            if [[ $(awk -v a="${matA[$i,$j]}" -v b=$max 'BEGIN { if (a > b) print 1; else print 0 }') == 1 ]]; then
                max=${matA[$i,$j]}
            fi
        done
    done
    target=$max
    

}

matrix_min(){
    local -n matA=$1
    local -n target=$2
    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    local min=${matA[0,0]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            if [[ $(awk -v a="${matA[$i,$j]}" -v b=$min 'BEGIN { if (a < b) print 1; else print 0 }') == 1 ]]; then
                min=${matA[$i,$j]}
            fi
        done
    done
    target=$min
}

matrix_abs(){
    local -n matA=$1
    local -n output=$2
    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    local num

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            num=${matA[$i,$j]}
            if [[ $(awk -v n="$num" 'BEGIN { print (n < 0) }') -eq 1 ]]; then
                num=$( awk -v a=$num 'BEGIN { printf "%.16f\n", a * -1 }')
                output[$i,$j]=$num
            else
                output[$i,$j]=${matA[$i,$j]}
            fi
        done
    done
}

matrix_negate(){
    local -n matA=$1
    local -n output=$2
    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do 
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", a * -1 }')
        done
    done
}       

matrix_clip(){
    local -n matA=$1
    local -n output=$2
    local  min=$3
    local  max=$4

    local i j
    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            if [[ $(awk -v n="${matA[$i,$j]}" -v min=$min 'BEGIN { print (n < min) }') -eq 1 ]]; then
                output[$i,$j]=-1
            elif [[ $(awk -v n="${matA[$i,$j]}" -v max=$max 'BEGIN { print (n > max) }') -eq 1 ]]; then
                output[$i,$j]=1
            else
                output[$i,$j]=${matA[$i,$j]}
            fi
        done
    done
            
}
matrix_exp(){
    local -n matA=$1
    local -n output=$2

    local i j
    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", exp(a) }')
        done
    done
}
matrix_div(){
    local -n matA=$1
    local -n matB=$2
    local -n output=$3

    local i j
    local r=${matA[rows]}
    local c=${matA[cols]}

    if [[ "$r" != ${matB[rows]} || "$c" != ${matB[cols]} ]]; then
        echo "Error: matrix dimension mismatch." >&2
        return 1
    fi

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
        if [[ ${matB[$i,$j]} == 0 ]]; then
            echo "cannot divide by 0." >&2
            return 1
        fi
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" -v b="${matB[$i,$j]}" 'BEGIN { printf "%.16f\n", a / b }')
        done
    done
}

matrix_sigmoid(){
    local -n matA=$1
    local -n output=$2

    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", 1 / ( 1 + exp(-a)  ) }')
        done
    done

}

matrix_silu(){
    local -n matA=$1
    local -n output=$2

    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", a * ( 1 / ( 1 + exp(-a) ) ) }')
        done
    done
}

matrix_sqrt(){
    local -n matA=$1
    local -n output=$2

    local i j

    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            #echo "${matA[$i,$j]}" used to debug
            if [[ $(awk -v a="${matA[$i,$j]}" 'BEGIN { print ( a < 0 ) }') -eq 1 ]]; then
                echo "Error: negatives cannot be rooted, abandoning operation, proceeding to next operation" >&2
                return 1
            fi
        done
    done

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", sqrt(a) }')
        done
    done
}

matrix_square(){
    local -n matA=$1
    local -n output=$2
    local i j
    local r=${matA[rows]}
    local c=${matA[cols]}

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            output[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", a ^ 2 }')
        done
    done
}

matrix_rms(){
    local -n matA=$1
    local -n output=$2
    declare -A temp

    local i j
    local r=${matA[rows]}
    local c=${matA[cols]}

    matrix_0 temp "$r" "$c"

    local sum=0
    local part=0



    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            temp[$i,$j]=$(awk -v a="${matA[$i,$j]}" 'BEGIN { printf "%.16f\n", a ^ 2 }')
        done
    done

    for ((i=0; i<r; i++)); do
        for ((j=0; j<c; j++)); do
            sum=$(awk -v sum=$sum -v a="${temp[$i,$j]}" 'BEGIN { printf "%.16f\n", sum + a }')
        done
    done
    output=$(awk -v sum=$sum -v a=$r -v b=$c 'BEGIN { printf "%.16f\n", sqrt( sum / ( a * b ) ) }' )
            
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
declare -A matrixC
declare -A num

matrix_rand matrixA "$rows" "$cols"
matrix_0 matrixB "$rows" "$cols"
matrix_sqrt matrixA matrixB
matrix_print matrixB

