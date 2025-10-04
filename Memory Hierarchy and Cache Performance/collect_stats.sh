#!/bin/bash

EXPERIMENTS=("baseline" "l1_64k" "assoc" "block128" "vm_64k")

echo -e "Experiment\tL1D_hits\tL1D_misses\tL1D_miss_rate\tL2_miss_rate\tAvg_mem_lat"

for exp in "${EXPERIMENTS[@]}"; do
    if [[ -f "results/$exp/m5out/stats.txt" ]]; then
        stats="results/$exp/m5out/stats.txt"
    elif [[ -f "results/$exp/stats.txt" ]]; then
        stats="results/$exp/stats.txt"
    else
        echo -e "$exp\t(no stats.txt found)"
        continue
    fi

    hits=$(grep -m1 "system.cpu.dcache.overallHits::total" "$stats" | awk '{print $2}')
    misses=$(grep -m1 "system.cpu.dcache.overallMisses::total" "$stats" | awk '{print $2}')
    miss_rate=$(grep -m1 "system.cpu.dcache.overallMissRate::total" "$stats" | awk '{print $2}')
    l2_miss_rate=$(grep -m1 "system.l2.overallMissRate::total" "$stats" | awk '{print $2}')
    mem_lat=$(grep -m1 "system.cpu.dcache.overallMissLatency::total" "$stats" | awk '{print $2}')

    echo -e "$exp\t$hits\t$misses\t$miss_rate\t$l2_miss_rate\t$mem_lat"
done

