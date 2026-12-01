costumes "blank.svg";
list input "input.txt";
list counts = [];
list maxes = [];

onflag {
    part_one;
}

proc part_one {
    delete counts;
    delete maxes;
    local i = 1;
    repeat length(input) {
        until length(counts) > input[i] {
            add 0 to counts;
        }
        counts[1+input[i]]++;
        i++;
    }
    repeat 3 {
        i = 1;
        max = 1;
        repeat length(counts) {
            if counts[i] > counts[max] {
                max = i;
            }
            i++;
        }
        add max-1 to maxes;
        counts[max] = 0;
    }
    say maxes[1] * maxes[2] * maxes[3];
}
