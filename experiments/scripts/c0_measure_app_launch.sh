#!/system/bin/sh
# Save as /data/local/tmp/measure_c0.sh

TARGET_PKG="com.android.vending"
TARGET_ACT="com.google.android.finsky.carmainactivity.MainActivity"
RESULTS_FILE="/data/local/tmp/c0_results.txt"
RUNS=10

echo "C0 Baseline — $(date)" > $RESULTS_FILE
echo "Kernel: $(uname -r)" >> $RESULTS_FILE
echo "Swap: $(cat /proc/swaps)" >> $RESULTS_FILE
echo "---" >> $RESULTS_FILE

for i in $(seq 1 $RUNS); do
    echo "Run $i/$RUNS..."

    # Kill app
    am force-stop  --user all $TARGET_PKG
    sleep 2

    # Force memory pressure (basic)
    echo 3 > /proc/sys/vm/drop_caches
    sleep 1

    # Record PSI before launch
    PSI_BEFORE=$(cat /proc/pressure/memory | grep some | awk '{print $2}')

    # Measure launch
    RESULT=$(am start -W -n ${TARGET_PKG}/${TARGET_ACT} 2>&1 | grep TotalTime)
    LATENCY=$(echo $RESULT | grep -o '[0-9]*' | tail -1)

    # Record PSI after
    PSI_AFTER=$(cat /proc/pressure/memory | grep some | awk '{print $2}')

    # Record swap usage
    SWAP_USED=$(cat /proc/swaps | tail -1 | awk '{print $4}')

    echo "run=$i latency=${LATENCY}ms swap_used=${SWAP_USED}kB psi_before=$PSI_BEFORE psi_after=$PSI_AFTER" \
        | tee -a $RESULTS_FILE

    sleep 3
done

echo "---" >> $RESULTS_FILE
echo "DONE. Results in $RESULTS_FILE"
