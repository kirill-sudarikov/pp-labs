$results = foreach ($n in 200, 400, 800, 1000, 1200, 1600, 2000) {
    foreach ($b in 8, 16, 32) {
        $times = 1..3 | ForEach-Object {
            $out = .\build\msvc-release\lab-4\lab-4.exe ".\data\a_$n.bin" ".\data\b_$n.bin" ".\data\r_${n}_${b}.bin" $b
            $line = ($out | Select-String "Kernel execution time:").Line
            [double]($line -replace "Kernel execution time:\s*| ms", "")
        }
        $median = ($times | Sort-Object)[1]
        [PSCustomObject]@{ N = $n; Block = $b; Median_ms = $median }
    }
}
$results | Format-Table -AutoSize
