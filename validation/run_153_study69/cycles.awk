# cycles.awk (Study 69; written by the D3 trace): reads an sdx_deform play (column 2 = down-slope x of the centre, nm). Finds every local extremum of x
# after the tilt starts and prints, per half-cycle, the time, the extremum, and the centre (mean of this and the previous
# extremum) in um; then the period and the centre's drift rate fitted over the last second, um/s.
NR == 1 { for (i = 2; i <= NF; i += 2) { if ($i == "dt_ns") dt = $(i + 1) / 1e9; if ($i == "settle_steps") ss = $(i + 1) } next }
{ x[n] = $2; n++ }
END {
  ne = 0
  for (i = ss + 2; i < n - 1; i++) if ((x[i] > x[i - 1] && x[i] >= x[i + 1]) || (x[i] < x[i - 1] && x[i] <= x[i + 1])) { et[ne] = i * dt; ev[ne] = x[i]; ne++ }
  for (j = 1; j < ne; j++) { c[j] = (ev[j] + ev[j - 1]) / 2; if (verbose) printf "t %.4f ext %.1f centre %.1f um\n", et[j], ev[j] / 1000, c[j] / 1000 }
  T = n * dt; sx = sy = sxx = sxy = m = 0
  for (j = 1; j < ne; j++) if (et[j] >= T - 1) { tt = (et[j] + et[j - 1]) / 2; sx += tt; sy += c[j]; sxx += tt * tt; sxy += tt * c[j]; m++ }
  slope = (m > 1) ? (m * sxy - sx * sy) / (m * sxx - sx * sx) : 0
  per = (ne > 3) ? 2 * (et[ne - 1] - et[1]) / (ne - 2) : 0
  printf "extrema %d period %.4f s last-second centre drift %.2f um/s (from %d half-cycles), last centre %.1f um, last p2p %.1f um, registered statistic (x[n-1]-x[n-1-int((n-1)/3)])/1000 %.1f, travel over the true last second %.1f um/s\n", ne, per, slope / 1000, m, c[ne - 1] / 1000, (ev[ne - 1] - ev[ne - 2]) / 1000, (x[n - 1] - x[n - 1 - int((n - 1) / 3)]) / 1000, (x[n - 1] - x[n - 1 - int(1 / dt + 0.5)]) / 1000
}
