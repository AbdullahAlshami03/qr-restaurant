<?php
// Fails the build when line coverage is below the limit.
// Usage: php scripts/coverage-gate.php build/clover.xml 70
[, $file, $limit] = $argv;
$report = simplexml_load_file($file);
$total = (int) ($report->project->metrics['statements'] ?? 0);
if ($total === 0) {
    fwrite(STDERR, "No coverage data in $file\n");
    exit(1);
}
$percent = 100 * (int) $report->project->metrics['coveredstatements'] / $total;
printf("Line coverage %.2f%% (limit %d%%)\n", $percent, $limit);
exit($percent < (float) $limit ? 1 : 0);
