#!/bin/bash

block=(
48 17 15 0
34 48 34 34
48 34 0 240
17 48 68 68

32 16 142 0
33 32 100 64
32 33 14 32
16 32 68 192

32 16 46 0
33 32 68 96
32 33 14 128
16 32 196 64

16 16 204 0
16 16 204 0
16 16 204 0
16 16 204 0

32 16 108 0
33 32 70 32
32 33 6 192
16 32 140 64

32 16 78 0
33 32 70 64
32 33 14 64
16 32 76 64

32 16 198 0
33 32 38 64
32 33 12 96
16 32 76 128
)


draw_block() {
    pb=$1
    pm=$2
    p=$((pm*4+pb*16))
    w=block[$p]
    h=block[$p+1]
    r[0]=$((block[$p+2] / 16))
    r[1]=$((block[$p+2] & 15))
    r[2]=$((block[$p+3] / 16))
    r[3]=$((block[$p+3] & 15))

    col=40
    base=10
    local i
    for i in {0..3}; do
        line=$((base + i))
        rx=${r[$i]}
        s=8
        echo -n -e "\033[${line};${col}H"
        local j
        for j in {0..3}; do
            x=$((rx & s))
            if [[ $x -ne 0 ]]; then
                echo -n "#"
            else
                echo -n " "
            fi
            s=$((s/2))
        done
    done

    echo -n -e "\033[2;${col}H"
    echo -n $blxi $blxf $bcol

}


stack=(
    0 0 0 0 0
    0 0 0 0 0
    0 0 0 0 0
    0 0 0 0 0
    0 0 0 0 0
)

stackp=0

brow=0
bcol=0
cbdp=2 #current block data pointer
blxi=0
blxf=0
blyi=0
blyf=0

draw_playfield() {

    local pi=0
    local line=2
    local col=20
    for pi in {0..19}; do
        echo -n -e "\033[${line};${col}H"
        echo -n "||"
        local s=1024
        for j in {0..9}; do
            block_on $pi $j
            if [[ $? -ne 0 ]]; then
                echo -n "#"
            elif [[ $pi -gt $stackp ]]; then
                local v=${stack[$pi]}
                if [[ $((v & s)) -ne 0 ]]; then
                    echo -n "@"
                else
                    echo -n " "
                fi
            else
                echo -n " "
            fi
            s=$((s/2))
        done
        echo -n "||"
        ((line++))
    done
        
    echo -n -e "\033[${line};${col}H"
    echo -n "+============+"
}

block_on() {
    local br=$1
    local bc=$2

    if [[ $brow -lt 5 ]]; then
        return 0
    fi

    local y=$((br+9-brow))

    if [[ $y -lt 0 ]] || [[ $y -gt 3 ]]; then
        return 0
    fi

#    local x=$((bcol-bc))
#    if [[ $x -lt 0 ]] || [[ $x -gt 3 ]]; then
#        return 0
#    fi

    bb=0
    case $y in
        0)
            bb=${block[$cbdp]}
            bb=$((bb/16))
        ;;
        1)
            bb=${block[$cbdp]}
            bb=$((bb%16))
        ;;
        2)
            bb=${block[$cbdp+1]}
            bb=$((bb/16))
        ;;
        3)
            bb=${block[$cbdp+1]}
            bb=$((bb%16))
        ;;
    esac

    sf=$((6-bcol))
    mask=$((1<<(9-bc)))

    if [[ $sf -gt 0 ]]; then 
        bit=$(((bb<<sf) & mask))
    else
        sf=$((-sf))
        bit=$(((bb>>sf) & mask))
    fi

    if [[ $bit -ne 0 ]]; then
        return 1
    fi

    return 0
}

bcol=5
nb=0
vb=0
ovb=0
cbdp=2

setup_block() {
    ml=$((nb*4+vb))
    cbdp=$((ml*4+2))

    local index=$((ml*4))
    blx=${block[$index]}
    bly=${block[$index+1]}
    blxi=$((blx%16))
    blxf=$((blx/16))
    blyi=$((bly%16))
    blyf=$((bly%16))
}

gameloop() {
    echo -n -e  "\033[2J"

    draw_block $nb $ovb
    draw_playfield
    ((brow++))

    if [[ $brow -gt 25 ]]; then
        cycle=$(((cycle+1)%28))
        nb=$((cycle/4))
        ovb=$((cycle%4))
        vb=$ovb
        setup_block
        brow=0
        bcol=5
    fi
}

process_input() {
    key=$1
    case $key in
        "a")
            if [[ $bcol -gt $((-blxi)) ]]; then
                ((bcol--))
            fi
         ;;
        "d")
            if [[ $bcol -lt $((9-blxf)) ]]; then
                ((bcol++))
            fi
         ;;
        "k")
            vb=$(((vb+1)%4))
            setup_block
         ;;
    esac
}

cycle=0

setup_block

draw_playfield

ots=0

stty raw -echo
stty min 0 time 0

while true; do
    ts=$(($(date +%s%N)/500000000))
    if [[ $ots -ne $ts ]]; then
        gameloop
        ots=$ts
    fi
    sleep 0.01
    read -s char
    if [ "x$char" != "x" ]; then
        process_input $char
    fi
    if [ "x$char" == "xq" ]; then
        break
    fi

done

stty -raw echo

