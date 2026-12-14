WITH summary_script(old_script, new_script) AS (VALUES (
  $old$  if (!Array.isArray(rows) || rows.length === 0) {
    statusEl.textContent = 'No device usage in the last 14 days.';
    return;
  }

  // Query returns newest-first; flip to chronological for the chart.
  const points = rows
    .map(r => ({
      date: r.date_string,
      total: Number(r['Total Uses']),
      phone: Number(r['Phone Uses']),
      laptop: Number(r['Laptop Uses']),
    }))
    .sort((a, b) => a.date.localeCompare(b.date));

  const sum = (k) => points.reduce((s, p) => s + p[k], 0);
  const peak = (k) => points.reduce((m, p) => p[k] > m[k] ? p : m, points[0]);
  const fmtDay = s => {
    const [, m, d] = s.split('-');
    return `${Number(m)}/${Number(d)}`;
  };

  document.getElementById('stat-laptop').textContent = sum('laptop');
  document.getElementById('stat-laptop-sub').textContent = `peak ${peak('laptop').laptop} on ${fmtDay(peak('laptop').date)}`;
  document.getElementById('stat-phone').textContent = sum('phone');
  document.getElementById('stat-phone-sub').textContent = `peak ${peak('phone').phone} on ${fmtDay(peak('phone').date)}`;
  document.getElementById('stat-total').textContent = sum('total');
  document.getElementById('stat-total-sub').textContent = `peak ${peak('total').total} on ${fmtDay(peak('total').date)}`;
  statsEl.style.display = 'grid';$old$,
  $new$  // Query returns newest-first; flip to chronological for the chart.
  const points = (Array.isArray(rows) ? rows : [])
    .map(r => ({
      date: r.date_string,
      isToday: r.is_today,
      total: Number(r['Total Uses']),
      phone: Number(r['Phone Uses']),
      laptop: Number(r['Laptop Uses']),
    }))
    .sort((a, b) => a.date.localeCompare(b.date));

  const today = points.find(p => p.isToday);
  const metrics = ['laptop', 'phone', 'total'];
  for (const metric of metrics) {
    document.getElementById(`stat-${metric}`).textContent = today?.[metric] ?? 0;
  }
  statsEl.style.display = 'grid';

  if (points.length === 0) {
    statusEl.textContent = 'No device usage to chart.';
    return;
  }

  for (const metric of metrics) {
    const peak = points.reduce((highest, point) => point[metric] > highest[metric] ? point : highest);
    const [, month, day] = peak.date.split('-');
    document.getElementById(`stat-${metric}-sub`).textContent =
      `14d peak ${peak[metric]} on ${Number(month)}/${Number(day)}`;
  }$new$
))
UPDATE artifacts
SET html = replace(
  replace(
    replace(
      replace(html, '(14d)</div>', '(Today)</div>'),
      '  // Exact reference query — unchanged.' || chr(10), ''
    ),
    $old$      COUNT(*) AS "Total Uses",$old$,
    $new$      MAX((data::TIMESTAMP)::date) = (CURRENT_TIMESTAMP AT TIME ZONE 'America/New_York')::date AS is_today,
      COUNT(*) AS "Total Uses",$new$
  ),
  old_script, new_script
)
FROM summary_script
WHERE id = 'device-usage-14d'
  AND strpos(html, old_script) > 0
  AND strpos(html, 'COUNT(*) AS "Total Uses",') > 0;
