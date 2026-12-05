#!/bin/bash

### Hanoi towers in bash
###
### Usage ./hanoi.sh <levels>
###  Example ./hanoi.sh 5
###   from 2 to 7 levels 
###


level=4

if [[ $1 -ge 2 ]] && [[ $1 -le 7 ]]; then
    level=$1
fi

stacks=(
    0 0 0 0 0 0 0 0
    0 0 0 0 0 0 0 0
    0 0 0 0 0 0 0 0
)

lines=(
 "        ||        "
 "       ####       "
 "      ######      "
 "     ########     "
 "    ##########    "
 "   ############   "
 "  ##############  "
 " ################ "
 "##################"
)

ptrs=(0 0 0)

draw() {
    echo ""
    echo ""
    echo ""
    for i in {7..0}; do
        a=${stacks[$i]}
        b=${stacks[$i+8]}
        c=${stacks[$i+16]}
        echo -n "       "
        echo -n "${lines[$a]}"
        echo -n "       "
        echo -n "${lines[$b]}"
        echo -n "       "
        echo -n "${lines[$c]}"
        echo ""
    done
    echo "================================================================================="
}

init_stacks() {
    for i in {0..7}; do
        v=$((level - i))
        if [[ $v -gt 0 ]]; then
            stacks[$i]=$v
        else
            stacks[$i]=0
        fi
        stacks[$i+8]=0
        stacks[$i+16]=0
    done

    for i in {0..7}; do
        v=$((7-i))
        for j in {0..2}; do
            ix=$((j*8+v))
            if [[ ${stacks[$ix]} -eq 0 ]]; then
                ptrs[$j]=$v 
            fi
        done
    done
}

move() {
    from=$1
    to=$2
    
    if [[ $from -lt 1 ]]; then
        return 0
    fi
    if [[ $from -gt 3 ]]; then
        return 0
    fi
    if [[ $to -lt 1 ]]; then
        return 0
    fi
    if [[ $to -gt 3 ]]; then
        return 0
    fi

    ((from--))
    ((to--))

    if [[ $from -eq $to ]]; then
        return 0
    fi

    if [[ ${ptrs[$from]} -eq 0 ]]; then
        return 0
    fi

    if [[ ${ptrs[$to]} -ge 7 ]]; then
        return 0
    fi

    fi=ptrs[$from]
    ti=ptrs[$to]

    fx=$((from*8+fi-1))
    tx=$((to*8+ti))
    vf=${stacks[$fx]}
    if [[ $ti -eq 0 ]]; then
        stacks[$tx]=$vf
        ((ptrs[$to]++))
        ((ptrs[$from]--))
        stacks[$fx]=0
        return 1
    fi

    vt=${stacks[$tx-1]}
    if [[ $vf -gt $vt ]]; then
        return 0
    fi

    stacks[$tx]=$vf
    ((ptrs[$to]++))
    ((ptrs[$from]--))
    stacks[$fx]=0
    return 1
}

init_stacks

count=0
while true; do
    clear
    echo ""
    echo "                                   Hanoi Towers"
    echo ""
    echo " Usage ./hanoi.sh <levels>"
    echo "   Example $0 5"
    echo "  from 2 to 7 levels "
    echo ""
    echo " The goal is to stack the disks in the 3rd pole"
    echo "   enter the source pole and the destination pole"
    echo " example:"
    echo "   1 2"
    echo "     moves the disk from 1st pole to 2nd pole"
    echo ""
    echo " ctrl+c to exit without finishing"
    echo ""
    echo " Moves $count"
    echo ""
    draw
    if [[ ${ptrs[0]} -eq 0 ]] && [[ ${ptrs[1]} -eq 0 ]]; then
        echo ""
        echo " Well Done!! finished with $count moves"
        break
    fi
    read -p " Enter <from (1 2 or 3)> <to (1 2 or 3): " from to
    move $from $to
    if [[ $? -ne 0 ]]; then
        ((count++))
    fi
done

