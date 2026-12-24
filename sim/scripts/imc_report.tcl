load -run $env(IMC_RUN_DIR)
foreach mode {summary detailed} {
    set dest [file join $env(IMC_REPORT_DIR) coverage_${mode}.txt]
    set tmp "${dest}.[pid].txt"
    if {$mode eq "summary"} {
        report -list -metrics all -assertionStatus -out $tmp
    } else {
        report -detail -metrics all -assertionStatus -all -text -out $tmp
    }
    if {![file exists $tmp] || [file size $tmp] == 0} {
        puts stderr "IMC did not produce $dest"
        exit 1
    }
    file rename -force $tmp $dest
    puts "Generated $dest"
}
exit
