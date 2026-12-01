costumes "blank.svg";
list input "input.txt";
list counts = [];
list xs = [];

onflag {
    part_one;
    part_two;
}

proc part_one {
    delete counts;
    delete xs;
    local i = 1;
    repeat length(input) {
        until length(counts) > input[i] {
            add 0 to counts;
        }
        counts[1+input[i]]++;
        i++;
    }
    repeat 3 {
        local i = 1;
        local max = 1;
        repeat length(counts) {
            if counts[i] > counts[max] {
                max = i;
            }
            i++;
        }
        add max-1 to xs;
        counts[max] = 0;
    }
    say xs[1] * xs[2] * xs[3];
}

proc part_two {
    delete counts;
    delete xs;
    local i = 1;
    repeat length(input) {
        until length(counts) > input[i] {
            add 0 to counts;
        }
        counts[1+input[i]]++;
        i++;
    }
    repeat 3 {
        local i = 1;
        local min = 0;
        repeat length(counts) {
            if min == 0 and counts[i] > 0 {
                min = i;
            }
            if counts[i]>0 and counts[i] < counts[min] {
                min = i;
            }
            i++;
        }
        add min-1 to xs;
        counts[min] = 0;
    }
    say xs[1] * xs[2] * xs[3];
}
