#!/bin/bash

### prepare tetrominoes data

tetrominoes=(
    "...."
    "xxxx"
    "...."
    "...."

    "..x."
    "..x."
    "..x."
    "..x."

    "...."
    "...."
    "xxxx"
    "...."

    ".x.."
    ".x.."
    ".x.."
    ".x.."

    "x..."
    "xxx."
    "...."
    "...."

    ".xx."
    ".x.."
    ".x.."
    "...."

    "...."
    "xxx."
    "..x."
    "...."

    ".x.."
    ".x.."
    "xx.."
    "...."

    "..x."
    "xxx."
    "...."
    "...."

    ".x.."
    ".x.."
    ".xx."
    "...."

    "...."
    "xxx."
    "x..."
    "...."

    "xx.."
    ".x.."
    ".x.."
    "...."

    "xx.."
    "xx.."
    "...."
    "...."

    "xx.."
    "xx.."
    "...."
    "...."

    "xx.."
    "xx.."
    "...."
    "...."

    "xx.."
    "xx.."
    "...."
    "...."

    ".xx."
    "xx.."
    "...."
    "...."

    ".x.."
    ".xx."
    "..x."
    "...."

    "...."
    ".xx."
    "xx.."
    "...."

    "x..."
    "xx.."
    ".x.."
    "...."

    ".x.."
    "xxx."
    "...."
    "...."

    ".x.."
    ".xx."
    ".x.."
    "...."

    "...."
    "xxx."
    ".x.."
    "...."

    ".x.."
    "xx.."
    ".x.."
    "...."

    "xx.."
    ".xx."
    "...."
    "...."

    "..x."
    ".xx."
    ".x.."
    "...."

    "...."
    "xx.."
    ".xx."
    "...."

    ".x.."
    "xx.."
    "x..."
    "...."
)

block=()

string_to_bitmap() {
    local str="$1"
    local len="${#str}"
    local m=0
    local d=8
    local v=0
    local m0=3
    for ((i = 0; i < len; i++)); do
        char="${str:i:1}"
        if [[ "$char" == "x" ]]; then
            m=$i
            if [[ $m0 -eq 3 ]]; then m0=$i; fi
            v=$((v+d))
        fi
        d=$((d/2))
    done

    m=$((m%4))
    m0=$((m0%4))
    m=$((m*4+m0))
    return $((m*16+v))
}

generate_tetrominoes() {
    local bc=0
    local b1=0
    local b2=0
    local hm=0
    local vm=0
    local minv=4
    local maxv=0
    local minh=4
    local maxh=0

    local item=""
    local idx=0

    for item in "${tetrominoes[@]}"; do
        local mc=$((bc%4))

        string_to_bitmap $item
        local x=$?
        local m=$((x/16))
        local m0=$((m%4))
        m=$((m/4))
        local v=$((x%16))

        case $mc in
            0)
            b1=$((b1+v*16))
            if [[ $v -ne 0 ]]; then
                if [[ $m0 -lt $minh ]]; then minh=$m0; fi
                if [[ $m -gt $maxh ]]; then maxh=$m; fi
                if [[ $minv -gt 0 ]]; then minv=0; fi
                if [[ $maxv -lt 0 ]]; then maxv=0; fi
            fi
            ;;
            1)
            b1=$((b1+v))
            if [[ $v -ne 0 ]]; then
                if [[ $m0 -lt $minh ]]; then minh=$m0; fi
                if [[ $m -gt $maxh ]]; then maxh=$m; fi
                if [[ $minv -gt 1 ]]; then minv=1; fi
                if [[ $maxv -lt 1 ]]; then maxv=1; fi
            fi
            ;;
            2)
            b2=$((b2+v*16))
            if [[ $v -ne 0 ]]; then
                if [[ $m0 -lt $minh ]]; then minh=$m0; fi
                if [[ $m -gt $maxh ]]; then maxh=$m; fi
                if [[ $minv -gt 2 ]]; then minv=2; fi
                if [[ $maxv -lt 2 ]]; then maxv=2; fi
            fi
            ;;
            3)
            b2=$((b2+v))
            if [[ $v -ne 0 ]]; then
                if [[ $m0 -lt $minh ]]; then minh=$m0; fi
                if [[ $m -gt $maxh ]]; then maxh=$m; fi
                if [[ $minv -gt 3 ]]; then minv=3; fi
                if [[ $maxv -lt 3 ]]; then maxv=3; fi
            fi

            dimh=$((maxh*16+minh))
            dimv=$((maxv*16+minv))

            block[$idx*4]=$dimh
            block[$idx*4+1]=$dimv
            block[$idx*4+2]=$b1
            block[$idx*4+3]=$b2

            ((idx++))

            # echo $dimh $dimv $b1 $b2

            b1=0
            b2=0
            vm=0
            hm=0
            minv=4
            maxv=0
            minh=4
            maxh=0
            ;;
        esac

        if [[ $((bc%16)) -eq 15 ]]; then echo ""; fi

        ((bc++))
    done
}

############# game routines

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
    debug_scanline 0
    local sl0=$?
    debug_scanline 1
    local sl1=$?
    debug_scanline 2
    local sl2=$?
    debug_scanline 3
    local sl3=$?

    echo -n $blxi $blxf $bcol $sl0 $sl1 $sl2 $sl3

}


stack=(
    0 0 0 0 0
    0 0 0 0 0
    0 0 0 0 0
    0 0 0 0 0
    0 0 0 0 0
)

stackp=0

stack_remove_row() {
    local row=$1
    local j
    for ((j=row; j>0; j--)) {
        stack[$j]=${stack[$j-1]}
    }
    stack[0]=0
}

clear_full_rows() {
    for ((i=19; i>=0; i--)) {
        local xv=$((stack[$i] & 1023))
        if [[ $xv -eq 1023 ]]; then
            echo "remove row $i"
            stack_remove_row $i
            return 1
        fi
    }

    return 0
}

brow=0
bcol=0
cbdp=2 #current block data pointer
blxi=0
blxf=0
blyi=0
blyf=0

# mask values:
# 1 -> rightmost square
# 2
# 4
# 8
# 16
# 32
# 64
# 128
# 256
# 512 -> leftmost square
draw_playfield() {
    local merged=$1
    local pi=0
    local line=2
    local col=20
    for pi in {0..19}; do
        echo -n -e "\033[${line};${col}H"
        echo -n "||"
        local s=512
        for j in {0..9}; do
            space="-"
            if [[ $((j%2)) -eq 1 ]]; then space="~"; fi
            block_on $pi $j
            if [[ $? -ne 0 ]] && [[ $merged -eq 0 ]]; then
                echo -n "#"
            else
                local v=${stack[$pi]}
                char="@"
                if [[ $v -eq 1023 ]]; then
                    char="%"
                fi
                if [[ $((v & s)) -ne 0 ]]; then
                    echo -n $char
                else
                    echo -n "$space"
                fi
            fi
            s=$((s/2))
        done
        echo -n "||"
        ((line++))
    done

    echo -n -e "\033[${line};${col}H"
    echo -n "+============+"
}

scanline_value=0

debug_scanline() {
    local y=$1
    local bb=0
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

    local sf=$((6-bcol))

    if [[ $sf -gt 0 ]]; then
        return $((bb<<sf))
    fi

    sf=$((-sf))
    return $((bb>>sf))
}

block_scanline() {
    local br=$1
    local rref=$2

    scanline_value=0

    if [[ $rref -lt 5 ]]; then
        return
    fi

    local y=$((br+9-rref))

    if [[ $y -lt 0 ]] || [[ $y -gt 3 ]]; then
        return
    fi

    local bb=0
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

    local sf=$((6-bcol))

    if [[ $sf -gt 0 ]]; then
        scanline_value=$((bb<<sf))
        return
    fi

    sf=$((-sf))
    scanline_value=$((bb>>sf))
}

# return non-zero when to display for row and column
# this is correct
block_on() {
    local br=$1
    local bc=$2

    block_scanline $br $brow

    local bline=$scanline_value

    local mask=$((1<<(9-bc)))

    if [[ $((bline & mask)) -ne 0 ]]; then
        return 1
    fi

    return 0
}

merge_into_stack() {
    local ref=$1
    local refm=$((ref+blyf-9))

    for i in {0..3}; do
        if [[ $refm -ge 0 ]] &&  [[ $refm -lt 20 ]]; then
            block_scanline $refm $ref
            stack[$refm]=$((stack[$refm] | scanline_value))
        fi
        ((refm--))
    done
}

check_colision() {
    #  blyf = br+9-brow
    #  br=brow+blyf-9

    local refm=$((brow+blyf-9))
    block_scanline $refm $brow

    if [[ $refm -ge 0 ]] && [[ $refm -lt 20 ]]; then
        colision=$((stack[$refm] & scanline_value))
        if [[ $colision -ne 0 ]]; then
            merge_into_stack $((brow-1))
            return 1
        fi
    fi

    # 3 -> 25
    # 2 -> 26
    # 1 -> 27
    # 0 -> 28
    local maxy=$((28-blyf))
    echo $scanline_value $blyf $brow $refm

    if [[ $brow -ge $maxy ]] && [[ $scanline_value -ne 0 ]]; then
        merge_into_stack $brow
        return 1
    fi

    ## if we have an empty tetrominoe this can happen
    if [[ $brow -ge 29 ]]; then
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
    blyf=$((bly/16))

    if [[ $bcol -lt $((-blxi)) ]]; then
        bcol=$((-blxi))
    fi

    if [[ $bcol -gt $((9-blxf)) ]]; then
        bcol=$((9-blxf))
    fi
}

gameloop() {
    echo -n -e  "\033[2J"

    draw_block $nb $ovb
    draw_playfield 0
    check_colision

    if [[ $? -ne 0 ]]; then
        while true; do
            draw_playfield 1
            sleep 1
            clear_full_rows
            if [[ $? -eq 0 ]]; then
                break
            fi
        done

        cycle=$(((cycle+1)%28))
        nb=$((cycle/4))
        ovb=$((cycle%4))
        vb=$ovb
        setup_block
        brow=0
        bcol=5
        return
    fi

    ((brow++))
}

process_input() {
    # TODO adjust taking in consideration the length of the current tetrominoe
    if [[ $brow -lt 5 ]]; then
        return
    fi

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

##### Game Begin

generate_tetrominoes

cycle=0

setup_block

draw_playfield 0

ots=0

clear

save_state=$(stty -g)

cleanup() {
    stty "$save_state"
}


trap cleanup EXIT

stty raw -echo
stty min 0 time 0


while true; do
    ts=$(($(date +%s%N)/500000000))
    if [[ $ots -ne $ts ]]; then
        gameloop
        ots=$ts
    fi
    sleep 0.01
    read char
    if [ "x$char" != "x" ]; then
        process_input $char
    fi
    if [ "x$char" == "xq" ]; then
        break
    fi

done
