<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Convivio — Gastos Compartidos</title>
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<style>
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

:root {
  --bg:       #f5f4f0;
  --surface:  #ffffff;
  --surface2: #f0ede8;
  --surface3: #e8e4de;
  --border:   rgba(0,0,0,0.08);
  --border2:  rgba(0,0,0,0.15);
  --text:     #1c1b18;
  --text2:    #6b6860;
  --text3:    #a09d98;
  --font: 'Helvetica Neue', -apple-system, 'Segoe UI', sans-serif;

  --green:      #3d8b37;
  --green-bg:   #eaf4e8;
  --green-mid:  #c5e3c3;
  --green-text: #2a6126;

  --amber:      #c47d0a;
  --amber-bg:   #fef4e0;
  --amber-mid:  #fad991;
  --amber-text: #8a5507;

  --red:        #d94040;
  --red-bg:     #fdecea;
  --red-mid:    #f7c0bd;
  --red-text:   #9b2020;

  --blue:       #2b7fd4;
  --blue-bg:    #e8f1fb;
  --blue-text:  #1a5799;

  --pink-bg:    #fceef5;
  --pink-text:  #8b2a58;

  --radius:    8px;
  --radius-lg: 14px;
  --radius-xl: 20px;
  --shadow:    0 1px 3px rgba(0,0,0,0.06), 0 1px 2px rgba(0,0,0,0.04);
}

@media (prefers-color-scheme: dark) {
  :root {
    --bg: #141412; --surface: #1e1d1a; --surface2: #252420; --surface3: #2d2b27;
    --border: rgba(255,255,255,0.07); --border2: rgba(255,255,255,0.14);
    --text: #e8e5df; --text2: #95928c; --text3: #5a5854;
    --green-bg: #0f2210; --green-mid: #1e4a1c; --green-text: #7dc478;
    --amber-bg: #1e1400; --amber-mid: #3d2c00; --amber-text: #e8ac3a;
    --red-bg: #200a0a; --red-mid: #4a1414; --red-text: #f08080;
    --blue-bg: #0a1830; --blue-text: #7ab8f5;
    --pink-bg: #1a0812; --pink-text: #e888bb;
    --shadow: 0 1px 3px rgba(0,0,0,0.3);
  }
}

body { font-family: var(--font); font-size: 14px; color: var(--text); background: var(--bg); min-height: 100vh; }

.app { display: flex; min-height: 100vh; }

.sidebar {
  width: 216px; flex-shrink: 0; background: var(--surface);
  border-right: 1px solid var(--border); padding: 0;
  display: flex; flex-direction: column;
  position: fixed; top: 0; left: 0; height: 100vh; z-index: 50;
}
.sidebar-logo {
  padding: 22px 20px 18px; border-bottom: 1px solid var(--border);
}
.logo-mark { font-size: 17px; font-weight: 700; letter-spacing: -0.5px; color: var(--text); }
.logo-sub  { font-size: 11px; color: var(--text3); margin-top: 2px; letter-spacing: 0.02em; }

.sync-pill {
  display: inline-flex; align-items: center; gap: 5px; font-size: 10px;
  color: var(--text3); margin-top: 8px;
}
.sync-dot { width: 6px; height: 6px; border-radius: 50%; background: var(--text3); }
.sync-dot.ok { background: var(--green); }
.sync-dot.err { background: var(--red); }
.sync-dot.busy { background: var(--amber); }

.nav-section { padding: 10px 12px 4px; font-size: 10px; font-weight: 600; color: var(--text3); letter-spacing: 0.08em; text-transform: uppercase; }
.nav-item {
  display: flex; align-items: center; gap: 9px; margin: 1px 8px;
  padding: 8px 12px; font-size: 13px; cursor: pointer; border-radius: var(--radius);
  border: none; background: none; width: calc(100% - 16px); text-align: left;
  color: var(--text2); transition: background 0.12s, color 0.12s;
}
.nav-item:hover { background: var(--surface2); color: var(--text); }
.nav-item.active { background: var(--blue-bg); color: var(--blue-text); font-weight: 500; }
.nav-icon { width: 15px; height: 15px; flex-shrink: 0; }
.nav-spacer { flex: 1; }

.main { margin-left: 216px; flex: 1; display: flex; flex-direction: column; }

.topbar {
  display: flex; align-items: center; justify-content: space-between;
  padding: 0 28px; height: 56px; background: var(--surface);
  border-bottom: 1px solid var(--border); position: sticky; top: 0; z-index: 40;
}
.month-nav { display: flex; align-items: center; gap: 6px; }
.month-btn {
  border: 1px solid var(--border2); background: none; border-radius: var(--radius);
  padding: 5px 11px; cursor: pointer; font-size: 13px; color: var(--text2);
  transition: background 0.1s;
}
.month-btn:hover { background: var(--surface2); }
.month-label { font-size: 14px; font-weight: 600; min-width: 140px; text-align: center; color: var(--text); letter-spacing: -0.2px; }
.topbar-right { display: flex; align-items: center; gap: 10px; }
.add-btn {
  background: var(--text); color: var(--surface); border: none; border-radius: var(--radius);
  padding: 8px 16px; font-size: 13px; font-weight: 500; cursor: pointer;
  transition: opacity 0.15s; letter-spacing: -0.1px;
}
.add-btn:hover { opacity: 0.82; }

.content { padding: 24px 28px; flex: 1; max-width: 1200px; width: 100%; }
.view { display: none; }
.view.active { display: block; }

.metric-strip { display: grid; grid-template-columns: repeat(4, minmax(0,1fr)); gap: 10px; margin-bottom: 22px; }
.metric-card {
  background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg);
  padding: 14px 16px; box-shadow: var(--shadow);
}
.metric-label { font-size: 11px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 8px; }
.metric-value { font-size: 22px; font-weight: 700; letter-spacing: -0.8px; color: var(--text); }
.metric-sub   { font-size: 11px; color: var(--text3); margin-top: 3px; }

.verdict {
  border-radius: var(--radius-lg); padding: 13px 18px; margin-bottom: 22px;
  display: flex; align-items: center; gap: 12px; font-size: 13px;
  border: 1px solid var(--border);
}
.verdict-dot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }

.dash-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 22px; }

.balance-card {
  background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg);
  padding: 18px; box-shadow: var(--shadow); position: relative; overflow: hidden;
}
.balance-card::before {
  content: ''; position: absolute; left: 0; top: 0; bottom: 0; width: 3px;
}
.bc-positive::before { background: var(--green); }
.bc-negative::before { background: var(--red); }
.bc-neutral::before  { background: var(--blue); }

.person-row { display: flex; align-items: center; gap: 10px; margin-bottom: 16px; }
.avatar { width: 36px; height: 36px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; flex-shrink: 0; }
.av-a { background: var(--blue-bg); color: var(--blue-text); }
.av-b { background: var(--pink-bg); color: var(--pink-text); }
.person-name { font-size: 14px; font-weight: 600; }
.person-role { font-size: 11px; color: var(--text3); }

.stat-row { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 7px; font-size: 13px; }
.stat-lbl { color: var(--text2); }
.stat-val { font-weight: 500; }

.progress-track { height: 4px; background: var(--surface2); border-radius: 2px; margin: 10px 0 12px; overflow: hidden; }
.progress-fill  { height: 100%; border-radius: 2px; transition: width 0.5s cubic-bezier(.4,0,.2,1); }

.badge { display: inline-flex; align-items: center; gap: 4px; font-size: 11px; font-weight: 500; padding: 3px 9px; border-radius: 20px; }
.badge-green { background: var(--green-bg); color: var(--green-text); }
.badge-red   { background: var(--red-bg);   color: var(--red-text); }
.badge-blue  { background: var(--blue-bg);  color: var(--blue-text); }
.badge-amber { background: var(--amber-bg); color: var(--amber-text); }

.budget-section { margin-bottom: 22px; }
.section-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px; }
.section-title { font-size: 13px; font-weight: 600; color: var(--text); letter-spacing: -0.1px; }
.section-sub   { font-size: 12px; color: var(--text3); }

.budget-grid { display: grid; grid-template-columns: repeat(4, minmax(0,1fr)); gap: 12px; }

.budget-card {
  background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg);
  padding: 16px; box-shadow: var(--shadow); transition: box-shadow 0.15s, border-color 0.15s;
  position: relative;
}
.budget-card:hover { box-shadow: 0 4px 12px rgba(0,0,0,0.1); border-color: var(--border2); }
.budget-card.editing { border-color: var(--blue); box-shadow: 0 0 0 3px rgba(43,127,212,0.12); }

.bcat-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; }
.bcat-icon { width: 28px; height: 28px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 14px; flex-shrink: 0; }
.bcat-name { font-size: 12px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: 0.05em; }
.edit-budget-btn {
  background: none; border: none; cursor: pointer; color: var(--text3); font-size: 12px;
  padding: 3px 7px; border-radius: 6px; transition: background 0.1s, color 0.1s;
  font-family: var(--font);
}
.edit-budget-btn:hover { background: var(--surface2); color: var(--text); }

.bcat-spent { font-size: 22px; font-weight: 700; letter-spacing: -0.8px; margin-bottom: 2px; }
.bcat-budget-row { display: flex; justify-content: space-between; align-items: baseline; font-size: 11px; color: var(--text3); margin-bottom: 10px; }
.bcat-budget-val { font-weight: 500; color: var(--text2); }

.budget-bar-track { height: 6px; background: var(--surface2); border-radius: 3px; overflow: hidden; margin-bottom: 10px; position: relative; }
.budget-bar-fill  { height: 100%; border-radius: 3px; transition: width 0.5s cubic-bezier(.4,0,.2,1), background 0.3s; }
.budget-bar-warn  { position: absolute; right: 20%; top: 0; bottom: 0; width: 1px; background: rgba(0,0,0,0.12); }

.bcat-remaining { font-size: 12px; font-weight: 500; }
.bcat-pct       { font-size: 11px; color: var(--text3); }

.budget-edit-row {
  display: none; align-items: center; gap: 6px; margin-top: 10px;
  padding-top: 10px; border-top: 1px solid var(--border);
}
.budget-edit-row.open { display: flex; }
.budget-input {
  flex: 1; font-size: 13px; font-weight: 600; padding: 6px 9px;
  border: 1px solid var(--border2); border-radius: var(--radius);
  background: var(--surface2); color: var(--text); font-family: var(--font);
  min-width: 0;
}
.budget-input:focus { outline: none; border-color: var(--blue); background: var(--surface); }
.save-inline-btn {
  background: var(--text); color: var(--surface); border: none; border-radius: var(--radius);
  padding: 6px 10px; font-size: 12px; font-weight: 500; cursor: pointer;
  font-family: var(--font); white-space: nowrap;
}
.save-inline-btn:hover { opacity: 0.82; }
.cancel-inline-btn {
  background: none; border: 1px solid var(--border2); border-radius: var(--radius);
  padding: 6px 8px; font-size: 12px; cursor: pointer; color: var(--text2);
  font-family: var(--font);
}

.alert-strip { display: flex; flex-direction: column; gap: 6px; margin-bottom: 16px; }
.alert-item {
  display: flex; align-items: center; gap: 10px; padding: 10px 14px;
  border-radius: var(--radius); font-size: 12px; border: 1px solid;
}
.alert-over  { background: var(--red-bg);   border-color: var(--red-mid);   color: var(--red-text); }
.alert-warn  { background: var(--amber-bg); border-color: var(--amber-mid); color: var(--amber-text); }
.alert-icon  { font-size: 14px; flex-shrink: 0; }

.table-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; }
.filters { display: flex; gap: 7px; }
.filter-sel {
  font-size: 12px; padding: 6px 10px; border: 1px solid var(--border2);
  border-radius: var(--radius); background: var(--surface); color: var(--text); cursor: pointer;
  font-family: var(--font);
}
.table-wrap { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg); overflow: hidden; box-shadow: var(--shadow); }
table { width: 100%; border-collapse: collapse; font-size: 13px; }
thead { border-bottom: 1px solid var(--border); background: var(--surface2); }
th { padding: 10px 14px; text-align: left; font-size: 10px; font-weight: 600; color: var(--text3); text-transform: uppercase; letter-spacing: 0.06em; }
td { padding: 11px 14px; border-bottom: 1px solid var(--border); }
tr:last-child td { border-bottom: none; }
tr:hover td { background: var(--surface2); }
.td-cat { display: flex; align-items: center; gap: 7px; }
.cat-dot { width: 7px; height: 7px; border-radius: 50%; flex-shrink: 0; }
.payer-pill { font-size: 11px; padding: 2px 8px; border-radius: 12px; font-weight: 500; }
.pill-a { background: var(--blue-bg); color: var(--blue-text); }
.pill-b { background: var(--pink-bg); color: var(--pink-text); }
.del-btn { background: none; border: none; cursor: pointer; color: var(--text3); font-size: 16px; padding: 2px 6px; border-radius: 4px; line-height: 1; }
.del-btn:hover { background: var(--red-bg); color: var(--red-text); }

.budget-detail-grid { display: grid; grid-template-columns: repeat(2, minmax(0,1fr)); gap: 14px; margin-bottom: 20px; }
.budget-detail-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 18px; box-shadow: var(--shadow); }
.bd-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
.bd-name { font-size: 14px; font-weight: 600; }
.bd-status { font-size: 11px; font-weight: 500; padding: 3px 9px; border-radius: 12px; }
.bd-row { display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 6px; }
.bd-lbl { color: var(--text2); }
.bd-input-row { display: flex; gap: 7px; margin-top: 14px; padding-top: 14px; border-top: 1px solid var(--border); align-items: center; }
.bd-label { font-size: 11px; color: var(--text3); white-space: nowrap; }
.bd-input { flex: 1; font-size: 13px; padding: 7px 10px; border: 1px solid var(--border2); border-radius: var(--radius); background: var(--surface2); color: var(--text); font-family: var(--font); min-width: 0; }
.bd-input:focus { outline: none; border-color: var(--blue); }
.bd-save { background: var(--text); color: var(--surface); border: none; border-radius: var(--radius); padding: 7px 12px; font-size: 12px; font-weight: 500; cursor: pointer; font-family: var(--font); white-space: nowrap; }
.bd-save:hover { opacity: 0.82; }

.surplus-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 16px; box-shadow: var(--shadow); }
.surplus-row { display: flex; justify-content: space-between; align-items: center; font-size: 13px; padding: 9px 0; border-bottom: 1px solid var(--border); }
.surplus-row:last-child { border-bottom: none; font-weight: 600; }
.surplus-badge { font-size: 11px; font-weight: 500; background: var(--amber-bg); color: var(--amber-text); padding: 2px 8px; border-radius: 12px; }

.history-list { display: flex; flex-direction: column; gap: 10px; }
.history-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 16px; box-shadow: var(--shadow); }
.history-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
.history-month { font-size: 14px; font-weight: 600; }
.history-total { font-size: 13px; color: var(--text2); }
.history-people { display: flex; justify-content: space-between; font-size: 13px; }

.config-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 20px; box-shadow: var(--shadow); margin-bottom: 14px; }
.config-title { font-size: 13px; font-weight: 600; margin-bottom: 16px; color: var(--text); }
.form-grid { display: grid; grid-template-columns: repeat(2, minmax(0,1fr)); gap: 12px; }
.form-group { display: flex; flex-direction: column; gap: 5px; }
.form-group label { font-size: 10px; font-weight: 600; color: var(--text3); text-transform: uppercase; letter-spacing: 0.06em; }
.form-input { font-size: 13px; padding: 8px 11px; border: 1px solid var(--border2); border-radius: var(--radius); background: var(--surface2); color: var(--text); font-family: var(--font); }
.form-input:focus { outline: none; border-color: var(--blue); }
.cfg-save { background: var(--text); color: var(--surface); border: none; border-radius: var(--radius); padding: 8px 18px; font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font); margin-top: 14px; }
.cfg-save:hover { opacity: 0.82; }

.overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.4); display: flex; align-items: center; justify-content: center; z-index: 200; opacity: 0; pointer-events: none; transition: opacity 0.15s; }
.overlay.open { opacity: 1; pointer-events: all; }
.modal {
  background: var(--surface); border-radius: var(--radius-xl); padding: 26px;
  width: 460px; max-width: 95vw; border: 1px solid var(--border);
  box-shadow: 0 20px 60px rgba(0,0,0,0.15);
  transform: translateY(12px) scale(0.98); transition: transform 0.18s;
}
.overlay.open .modal { transform: translateY(0) scale(1); }
.modal-title { font-size: 16px; font-weight: 700; margin-bottom: 20px; display: flex; justify-content: space-between; align-items: center; letter-spacing: -0.3px; }
.close-btn { background: none; border: none; cursor: pointer; color: var(--text3); font-size: 22px; line-height: 1; padding: 0; }
.close-btn:hover { color: var(--text); }
.modal-form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
.mfg-full { grid-column: 1/-1; }
.mf-label { font-size: 10px; font-weight: 600; color: var(--text3); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 5px; }
.mf-input, .mf-select {
  width: 100%; font-size: 13px; padding: 9px 11px; border: 1px solid var(--border2);
  border-radius: var(--radius); background: var(--surface2); color: var(--text);
  font-family: var(--font); transition: border-color 0.1s;
}
.mf-input:focus, .mf-select:focus { outline: none; border-color: var(--blue); background: var(--surface); }
.modal-actions { display: flex; justify-content: flex-end; gap: 8px; margin-top: 20px; }
.btn-cancel { border: 1px solid var(--border2); background: none; border-radius: var(--radius); padding: 8px 14px; font-size: 13px; cursor: pointer; color: var(--text2); font-family: var(--font); }
.btn-submit { background: var(--text); color: var(--surface); border: none; border-radius: var(--radius); padding: 8px 20px; font-size: 13px; font-weight: 500; cursor: pointer; font-family: var(--font); }
.btn-submit:hover { opacity: 0.82; }

.toast {
  position: fixed; bottom: 26px; right: 26px; background: var(--text); color: var(--surface);
  padding: 11px 18px; border-radius: var(--radius); font-size: 13px; z-index: 400;
  opacity: 0; transform: translateY(10px); transition: all 0.2s; pointer-events: none;
  box-shadow: 0 4px 12px rgba(0,0,0,0.2);
}
.toast.show { opacity: 1; transform: translateY(0); }

@media (max-width: 900px) {
  .sidebar { display: none; }
  .main { margin-left: 0; }
  .metric-strip { grid-template-columns: repeat(2,1fr); }
  .dash-grid { grid-template-columns: 1fr; }
  .budget-grid { grid-template-columns: repeat(2,1fr); }
}
</style>
</head>
<body>
<div class="app">

<aside class="sidebar">
  <div class="sidebar-logo">
    <div class="logo-mark">Convivio</div>
    <div class="logo-sub">gastos compartidos</div>
    <div class="sync-pill"><span class="sync-dot" id="sync-dot"></span><span id="sync-text">conectando…</span></div>
  </div>
  <div class="nav-section">Principal</div>
  <button class="nav-item active" onclick="showView('dashboard',this)">
    <svg class="nav-icon" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="1" y="1" width="6" height="6" rx="1.5"/><rect x="9" y="1" width="6" height="6" rx="1.5"/><rect x="1" y="9" width="6" height="6" rx="1.5"/><rect x="9" y="9" width="6" height="6" rx="1.5"/></svg>
    Dashboard
  </button>
  <button class="nav-item" onclick="showView('gastos',this)">
    <svg class="nav-icon" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 4h12M2 8h9M2 12h6"/></svg>
    Gastos
  </button>
  <div class="nav-section">Análisis</div>
  <button class="nav-item" onclick="showView('presupuesto',this)">
    <svg class="nav-icon" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M1 12l4-4 3 3 4-5 3 2"/></svg>
    Presupuesto
  </button>
  <button class="nav-item" onclick="showView('historial',this)">
    <svg class="nav-icon" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="2" y="2" width="12" height="12" rx="1"/><path d="M5 1v2M11 1v2M2 7h12"/></svg>
    Historial
  </button>
  <div class="nav-spacer"></div>
  <button class="nav-item" onclick="showView('config',this)">
    <svg class="nav-icon" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="8" cy="8" r="2.5"/><path d="M8 1v2M8 13v2M1 8h2M13 8h2M3.1 3.1l1.4 1.4M11.5 11.5l1.4 1.4M3.1 12.9l1.4-1.4M11.5 4.5l1.4-1.4"/></svg>
    Configuración
  </button>
</aside>

<div class="main">
  <div class="topbar">
    <div class="month-nav">
      <button class="month-btn" onclick="changeMonth(-1)">&#8592;</button>
      <span class="month-label" id="monthLabel"></span>
      <button class="month-btn" onclick="changeMonth(1)">&#8594;</button>
    </div>
    <div class="topbar-right">
      <button class="add-btn" onclick="openModal()">+ Registrar gasto</button>
    </div>
  </div>

  <div class="content">

    <div class="view active" id="view-dashboard">
      <div class="metric-strip">
        <div class="metric-card"><div class="metric-label">Total gastado</div><div class="metric-value" id="m-total">—</div><div class="metric-sub">este mes</div></div>
        <div class="metric-card"><div class="metric-label">Aporte por persona</div><div class="metric-value" id="m-split">—</div><div class="metric-sub">50% del total</div></div>
        <div class="metric-card"><div class="metric-label">Presupuesto total</div><div class="metric-value" id="m-budget-total">—</div><div class="metric-sub" id="m-budget-sub">—</div></div>
        <div class="metric-card"><div class="metric-label">Transacciones</div><div class="metric-value" id="m-count">—</div><div class="metric-sub">registradas</div></div>
      </div>
      <div class="verdict" id="verdict-box">
        <div class="verdict-dot" id="verdict-dot"></div>
        <span id="verdict-text"></span>
      </div>
      <div class="dash-grid" id="balance-grid"></div>
      <div class="budget-section">
        <div class="section-header">
          <div>
            <div class="section-title">Presupuesto por categoría</div>
            <div class="section-sub">Hacé clic en "editar" en cada tarjeta para cambiar el presupuesto del mes</div>
          </div>
        </div>
        <div class="alert-strip" id="alert-strip"></div>
        <div class="budget-grid" id="budget-cards"></div>
      </div>
    </div>

    <div class="view" id="view-gastos">
      <div class="table-header">
        <div class="filters">
          <select class="filter-sel" id="filter-cat" onchange="renderTable()">
            <option value="">Todas las categorías</option>
            <option>Alquiler</option><option>Comida</option><option>Servicios</option><option>Otros</option>
          </select>
          <select class="filter-sel" id="filter-payer" onchange="renderTable()">
            <option value="">Todos</option>
            <option id="fo-a"></option><option id="fo-b"></option>
          </select>
        </div>
        <span style="font-size:12px;color:var(--text3)" id="table-count"></span>
      </div>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Fecha</th><th>Categoría</th><th>Descripción</th><th style="text-align:right">Monto</th><th>Pagó</th><th></th></tr></thead>
          <tbody id="expense-tbody"></tbody>
        </table>
      </div>
    </div>

    <div class="view" id="view-presupuesto">
      <div class="section-header" style="margin-bottom:16px">
        <div class="section-title">Control de presupuesto mensual</div>
        <div class="section-sub" id="budget-month-lbl"></div>
      </div>
      <div class="budget-detail-grid" id="budget-detail"></div>
      <div class="section-title" style="margin-bottom:12px;margin-top:8px">Sobrantes → próximo mes</div>
      <div class="surplus-card" id="surplus-detail"></div>
    </div>

    <div class="view" id="view-historial">
      <div class="section-title" style="margin-bottom:16px">Historial mensual</div>
      <div class="history-list" id="history-list"></div>
    </div>

    <div class="view" id="view-config">
      <div class="config-card">
        <div class="config-title">Personas</div>
        <div class="form-grid">
          <div class="form-group"><label>Nombre persona A</label><input class="form-input" type="text" id="cfg-a"></div>
          <div class="form-group"><label>Nombre persona B</label><input class="form-input" type="text" id="cfg-b"></div>
        </div>
        <button class="cfg-save" onclick="saveNames()">Guardar nombres</button>
      </div>
      <div class="config-card">
        <div class="config-title">Presupuesto base mensual</div>
        <div class="form-grid">
          <div class="form-group"><label>Alquiler</label><input class="form-input" type="number" id="bgt-alquiler" min="0"></div>
          <div class="form-group"><label>Comida</label><input class="form-input" type="number" id="bgt-comida" min="0"></div>
          <div class="form-group"><label>Servicios</label><input class="form-input" type="number" id="bgt-servicios" min="0"></div>
          <div class="form-group"><label>Otros</label><input class="form-input" type="number" id="bgt-otros" min="0"></div>
        </div>
        <button class="cfg-save" onclick="saveBudgetConfig()">Guardar presupuesto</button>
      </div>
      <div class="config-card">
        <div class="config-title">Sincronización</div>
        <p style="font-size:12px;color:var(--text2);line-height:1.5">
          Los datos se guardan en Supabase bajo la clave compartida <code id="cfg-userkey" style="background:var(--surface2);padding:1px 5px;border-radius:4px"></code>.
          Cualquier persona que abra esta web verá los mismos gastos en tiempo real.
        </p>
        <button class="cfg-save" onclick="forceReload()" style="margin-top:10px">Recargar desde Supabase</button>
      </div>
    </div>

  </div>
</div>
</div>

<div class="overlay" id="modal">
  <div class="modal">
    <div class="modal-title">
      Registrar gasto
      <button class="close-btn" onclick="closeModal()">&#215;</button>
    </div>
    <div class="modal-form-grid">
      <div>
        <div class="mf-label">Categoría</div>
        <select class="mf-select" id="f-cat"><option>Alquiler</option><option>Comida</option><option>Servicios</option><option>Otros</option></select>
      </div>
      <div>
        <div class="mf-label">Monto</div>
        <input class="mf-input" type="number" id="f-amount" placeholder="0" min="1">
      </div>
      <div>
        <div class="mf-label">Quién pagó</div>
        <select class="mf-select" id="f-payer"><option id="mo-a"></option><option id="mo-b"></option></select>
      </div>
      <div>
        <div class="mf-label">Fecha</div>
        <input class="mf-input" type="date" id="f-date">
      </div>
      <div class="mfg-full">
        <div class="mf-label">Descripción (opcional)</div>
        <input class="mf-input" type="text" id="f-desc" placeholder="ej: supermercado semanal">
      </div>
    </div>
    <div class="modal-actions">
      <button class="btn-cancel" onclick="closeModal()">Cancelar</button>
      <button class="btn-submit" onclick="addExpense()">Registrar gasto</button>
    </div>
  </div>
</div>

<div class="toast" id="toast"></div>

<script>
// ── SUPABASE ───────────────────────────────────────────────
const SUPABASE_URL = 'https://hdlsrcqjpdmidrkwufxe.supabase.co';
const SUPABASE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhkbHNyY3FqcGRtaWRya3d1ZnhlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgyNzgzNjIsImV4cCI6MjA5Mzg1NDM2Mn0.xwWVXVAvBVnyPsmBEHDH62StSCFs_EScK-veJLL-IwA';
const USER_KEY = 'convivio-shared';
const TABLE = 'agenda_data';
const sb = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const MONTHS = ['Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'];

const CAT_META = {
  Alquiler: { color: '#2b7fd4', bg: '#e8f1fb', icon: '🏠' },
  Comida:   { color: '#3d8b37', bg: '#eaf4e8', icon: '🛒' },
  Servicios:{ color: '#c47d0a', bg: '#fef4e0', icon: '⚡' },
  Otros:    { color: '#9b4dca', bg: '#f3eafc', icon: '📦' },
};

const today = new Date();
let S = {
  monthIdx: today.getMonth(),
  year: today.getFullYear(),
  nameA: 'Cami', nameB: 'Santi',
  baseBudget: { Alquiler: 1000000, Comida: 250000, Servicios: 150000, Otros: 100000 },
  monthBudgets: {},
  carryover: 0,
  expenses: [],
  history: []
};

let suppressNextRealtime = false;
let saveTimer = null;

function setSyncStatus(state, label) {
  const dot = document.getElementById('sync-dot');
  const txt = document.getElementById('sync-text');
  if (!dot || !txt) return;
  dot.classList.remove('ok','err','busy');
  if (state) dot.classList.add(state);
  txt.textContent = label;
}

function persist() {
  try { localStorage.setItem('convivio2', JSON.stringify(S)); } catch(e){}
  clearTimeout(saveTimer);
  setSyncStatus('busy', 'guardando…');
  saveTimer = setTimeout(async () => {
    suppressNextRealtime = true;
    const { error } = await sb.from(TABLE)
      .upsert({ user_key: USER_KEY, data: S, updated_at: new Date().toISOString() }, { onConflict: 'user_key' });
    if (error) {
      console.warn('[Convivio] Supabase sync error:', error.message);
      setSyncStatus('err', 'error al guardar');
    } else {
      setSyncStatus('ok', 'sincronizado');
    }
  }, 400);
}

async function hydrate() {
  setSyncStatus('busy', 'cargando…');
  try {
    const { data: row, error } = await sb
      .from(TABLE).select('data').eq('user_key', USER_KEY).maybeSingle();
    if (error) throw error;
    if (row && row.data) {
      S = { ...S, ...row.data };
      try { localStorage.setItem('convivio2', JSON.stringify(S)); } catch(e){}
      setSyncStatus('ok', 'sincronizado');
      return;
    }
    // No row yet: try localStorage, then push initial
    try {
      const d = localStorage.getItem('convivio2');
      if (d) S = { ...S, ...JSON.parse(d) };
    } catch(e){}
    await sb.from(TABLE).upsert({ user_key: USER_KEY, data: S, updated_at: new Date().toISOString() }, { onConflict: 'user_key' });
    setSyncStatus('ok', 'sincronizado');
  } catch(e) {
    console.warn('[Convivio] Hydrate failed, using localStorage:', e?.message || e);
    try {
      const d = localStorage.getItem('convivio2');
      if (d) S = { ...S, ...JSON.parse(d) };
    } catch(_){}
    setSyncStatus('err', 'offline (local)');
  }
}

function subscribeRealtime() {
  sb.channel('convivio-' + USER_KEY)
    .on('postgres_changes', {
      event: '*', schema: 'public', table: TABLE, filter: `user_key=eq.${USER_KEY}`
    }, payload => {
      if (suppressNextRealtime) { suppressNextRealtime = false; return; }
      const incoming = payload?.new?.data;
      if (!incoming) return;
      S = { ...S, ...incoming };
      try { localStorage.setItem('convivio2', JSON.stringify(S)); } catch(e){}
      rerenderActive();
      setSyncStatus('ok', 'actualizado');
    })
    .subscribe(status => {
      if (status === 'SUBSCRIBED') setSyncStatus('ok', 'en vivo');
    });
}

async function forceReload() {
  await hydrate();
  rerenderActive();
  showToast('Datos recargados');
}

// ── UTILS ──────────────────────────────────────────────────
const fmt = n => '$' + Math.round(Math.abs(n)).toLocaleString('es-AR');
const fmtS = n => (n >= 0 ? '+' : '-') + fmt(n);
const monthKey = () => `${S.year}-${String(S.monthIdx+1).padStart(2,'0')}`;

function getBudget(cat) {
  const k = monthKey();
  return (S.monthBudgets[k] && S.monthBudgets[k][cat] !== undefined)
    ? S.monthBudgets[k][cat]
    : S.baseBudget[cat] || 0;
}
function setBudget(cat, val) {
  const k = monthKey();
  if (!S.monthBudgets[k]) S.monthBudgets[k] = {};
  S.monthBudgets[k][cat] = val;
  persist();
}

function getMonthExpenses() {
  return S.expenses.filter(e => {
    const d = new Date(e.date + 'T12:00:00');
    return d.getMonth() === S.monthIdx && d.getFullYear() === S.year;
  });
}

function calcBalance(exps) {
  const total = exps.reduce((s,e) => s+e.amount, 0);
  const split = total / 2;
  const aPaid = exps.filter(e => e.payer === S.nameA).reduce((s,e) => s+e.amount, 0);
  const bPaid = exps.filter(e => e.payer === S.nameB).reduce((s,e) => s+e.amount, 0);
  return { total, split, aPaid, bPaid, aBalance: aPaid-split, bBalance: bPaid-split };
}

function getCatTotals(exps) {
  const t = {};
  exps.forEach(e => { t[e.cat] = (t[e.cat]||0) + e.amount; });
  return t;
}

function rerenderActive() {
  const av = document.querySelector('.view.active');
  if (!av) return;
  const v = av.id.replace('view-','');
  const map = { dashboard:renderDashboard, gastos:renderTable, presupuesto:renderBudgetView, historial:renderHistory, config:renderConfig };
  if (map[v]) map[v]();
}

// ── NAVIGATION ─────────────────────────────────────────────
function showView(v, btn) {
  document.querySelectorAll('.view').forEach(el => el.classList.remove('active'));
  document.querySelectorAll('.nav-item').forEach(el => el.classList.remove('active'));
  document.getElementById('view-'+v).classList.add('active');
  if (btn) btn.classList.add('active');
  const map = { dashboard:renderDashboard, gastos:renderTable, presupuesto:renderBudgetView, historial:renderHistory, config:renderConfig };
  if (map[v]) map[v]();
}

function changeMonth(d) {
  S.monthIdx += d;
  if (S.monthIdx > 11) { S.monthIdx = 0; S.year++; }
  if (S.monthIdx < 0)  { S.monthIdx = 11; S.year--; }
  updateLabel();
  rerenderActive();
}

function updateLabel() {
  document.getElementById('monthLabel').textContent = MONTHS[S.monthIdx] + ' ' + S.year;
}

// ── DASHBOARD ──────────────────────────────────────────────
function renderDashboard() {
  const exps = getMonthExpenses();
  const b = calcBalance(exps);
  const cats = getCatTotals(exps);
  const totalBudget = Object.keys(CAT_META).reduce((s,c) => s + getBudget(c), 0);
  const budgetLeft  = totalBudget - b.total;
  const budgetPct   = totalBudget > 0 ? Math.round((b.total/totalBudget)*100) : 0;

  document.getElementById('m-total').textContent = fmt(b.total);
  document.getElementById('m-split').textContent = fmt(b.split);
  document.getElementById('m-count').textContent = exps.length;
  document.getElementById('m-budget-total').textContent = fmt(totalBudget);
  const bsub = document.getElementById('m-budget-sub');
  if (budgetLeft >= 0) {
    bsub.textContent = fmt(budgetLeft) + ' restante (' + budgetPct + '% usado)';
    bsub.style.color = budgetPct >= 80 ? 'var(--amber)' : 'var(--text3)';
  } else {
    bsub.textContent = fmt(Math.abs(budgetLeft)) + ' excedido';
    bsub.style.color = 'var(--red)';
  }

  const vb = document.getElementById('verdict-box');
  const vt = document.getElementById('verdict-text');
  const vd = document.getElementById('verdict-dot');
  const diff = Math.abs(b.aBalance);
  if (diff < 500) {
    vb.style.background = 'var(--green-bg)'; vb.style.borderColor = 'var(--green-mid)';
    vd.style.background = 'var(--green)';
    vt.innerHTML = `<strong style="color:var(--green-text)">Todo equilibrado</strong> — ninguna debe dinero a la otra`;
  } else if (b.bBalance < 0) {
    vb.style.background = 'var(--red-bg)'; vb.style.borderColor = 'var(--red-mid)';
    vd.style.background = 'var(--red)';
    vt.innerHTML = `<strong>${S.nameB}</strong> le debe a <strong>${S.nameA}</strong> — <strong style="color:var(--red)">${fmt(diff)}</strong> pendiente de transferencia`;
  } else {
    vb.style.background = 'var(--red-bg)'; vb.style.borderColor = 'var(--red-mid)';
    vd.style.background = 'var(--red)';
    vt.innerHTML = `<strong>${S.nameA}</strong> le debe a <strong>${S.nameB}</strong> — <strong style="color:var(--red)">${fmt(diff)}</strong> pendiente de transferencia`;
  }

  const bg = document.getElementById('balance-grid');
  const makeCard = (name, paid, bal, avClass) => {
    const isPos = bal >= 0;
    const pct = b.split > 0 ? Math.min((paid/b.split)*100, 120) : 0;
    const barColor = isPos ? 'var(--green)' : 'var(--red)';
    const initials = name.slice(0,2).toUpperCase();
    return `<div class="balance-card ${isPos?'bc-positive':'bc-negative'}">
      <div class="person-row">
        <div class="avatar ${avClass}">${initials}</div>
        <div><div class="person-name">${name}</div><div class="person-role">${avClass==='av-a'?'persona A':'persona B'}</div></div>
      </div>
      <div class="stat-row"><span class="stat-lbl">Pagó este mes</span><span class="stat-val">${fmt(paid)}</span></div>
      <div class="stat-row"><span class="stat-lbl">Debería aportar</span><span class="stat-val">${fmt(b.split)}</span></div>
      <div class="progress-track"><div class="progress-fill" style="width:${pct}%;background:${barColor}"></div></div>
      <div class="stat-row"><span class="stat-lbl">Balance</span><span class="stat-val" style="color:${isPos?'var(--green)':'var(--red)'}">${fmtS(bal)}</span></div>
      <span class="badge ${isPos?'badge-green':'badge-red'}">${isPos?'✓ adelantada/o':'● debe '+fmt(bal)}</span>
    </div>`;
  };
  bg.innerHTML = makeCard(S.nameA, b.aPaid, b.aBalance, 'av-a') + makeCard(S.nameB, b.bPaid, b.bBalance, 'av-b');

  const alerts = [];
  Object.keys(CAT_META).forEach(cat => {
    const bgt = getBudget(cat); const spent = cats[cat]||0;
    const pct = bgt > 0 ? (spent/bgt)*100 : 0;
    if (pct > 100) alerts.push({ type:'over',  cat, pct, spent, bgt });
    else if (pct >= 80) alerts.push({ type:'warn', cat, pct, spent, bgt });
  });
  const as = document.getElementById('alert-strip');
  as.innerHTML = alerts.map(a =>
    a.type === 'over'
      ? `<div class="alert-item alert-over"><span class="alert-icon">⚠</span><strong>${a.cat}</strong>: presupuesto excedido en ${fmt(a.spent - a.bgt)} (${Math.round(a.pct)}% usado)</div>`
      : `<div class="alert-item alert-warn"><span class="alert-icon">◔</span><strong>${a.cat}</strong>: ${Math.round(a.pct)}% del presupuesto utilizado — quedan ${fmt(a.bgt - a.spent)}</div>`
  ).join('');

  const bc = document.getElementById('budget-cards');
  bc.innerHTML = Object.keys(CAT_META).map(cat => {
    const m = CAT_META[cat];
    const bgt = getBudget(cat);
    const spent = cats[cat] || 0;
    const remaining = bgt - spent;
    const pct = bgt > 0 ? Math.min((spent/bgt)*100, 100) : 0;
    const over = spent > bgt;
    const warn = !over && pct >= 80;
    const barColor = over ? 'var(--red)' : warn ? 'var(--amber)' : m.color;
    const remColor = over ? 'var(--red-text)' : warn ? 'var(--amber-text)' : 'var(--green-text)';
    const remLabel = over ? '▲ excedido en ' + fmt(spent-bgt) : '▼ restante: ' + fmt(remaining);
    const statusPill = over
      ? `<span class="badge badge-red" style="font-size:10px">excedido</span>`
      : warn
      ? `<span class="badge badge-amber" style="font-size:10px">${Math.round(pct)}% usado</span>`
      : `<span class="badge badge-green" style="font-size:10px">${Math.round(pct)}% usado</span>`;
    return `<div class="budget-card" id="bc-${cat}">
      <div class="bcat-header">
        <div style="display:flex;align-items:center;gap:8px">
          <div class="bcat-icon" style="background:${m.bg}">${m.icon}</div>
          <span class="bcat-name">${cat}</span>
        </div>
        <button class="edit-budget-btn" onclick="toggleEdit('${cat}')" id="edit-btn-${cat}">editar</button>
      </div>
      <div class="bcat-spent" style="color:${over?'var(--red)':'var(--text)'}">${fmt(spent)}</div>
      <div class="bcat-budget-row">
        <span>de <span class="bcat-budget-val" id="bcat-bgt-lbl-${cat}">${fmt(bgt)}</span> presupuestado</span>
        ${statusPill}
      </div>
      <div class="budget-bar-track">
        <div class="budget-bar-fill" id="bbar-${cat}" style="width:${pct}%;background:${barColor}"></div>
        <div class="budget-bar-warn"></div>
      </div>
      <div class="bcat-remaining" style="color:${remColor}">${remLabel}</div>

      <div class="budget-edit-row" id="edit-row-${cat}">
        <input class="budget-input" type="number" id="edit-input-${cat}" value="${bgt}" min="0" placeholder="Nuevo presupuesto">
        <button class="save-inline-btn" onclick="saveBudgetInline('${cat}')">Guardar</button>
        <button class="cancel-inline-btn" onclick="cancelEdit('${cat}')">✕</button>
      </div>
    </div>`;
  }).join('');
}

function toggleEdit(cat) {
  const card = document.getElementById('bc-'+cat);
  const row  = document.getElementById('edit-row-'+cat);
  const btn  = document.getElementById('edit-btn-'+cat);
  const inp  = document.getElementById('edit-input-'+cat);
  const open = row.classList.contains('open');
  document.querySelectorAll('.budget-edit-row').forEach(r => r.classList.remove('open'));
  document.querySelectorAll('.budget-card').forEach(c => c.classList.remove('editing'));
  document.querySelectorAll('.edit-budget-btn').forEach(b => b.textContent = 'editar');
  if (!open) {
    row.classList.add('open');
    card.classList.add('editing');
    btn.textContent = 'cancelar';
    inp.focus(); inp.select();
  }
}

function saveBudgetInline(cat) {
  const val = parseFloat(document.getElementById('edit-input-'+cat).value);
  if (isNaN(val) || val < 0) { showToast('Ingresá un valor válido'); return; }
  setBudget(cat, val);
  cancelEdit(cat);
  renderDashboard();
  showToast(`Presupuesto de ${cat} actualizado para ${MONTHS[S.monthIdx]}`);
}

function cancelEdit(cat) {
  document.getElementById('edit-row-'+cat).classList.remove('open');
  document.getElementById('bc-'+cat).classList.remove('editing');
  document.getElementById('edit-btn-'+cat).textContent = 'editar';
}

function renderTable() {
  document.getElementById('fo-a').textContent = S.nameA;
  document.getElementById('fo-b').textContent = S.nameB;
  const catF   = document.getElementById('filter-cat').value;
  const payerF = document.getElementById('filter-payer').value;
  let exps = getMonthExpenses();
  if (catF)   exps = exps.filter(e => e.cat === catF);
  if (payerF) exps = exps.filter(e => e.payer === payerF);
  exps.sort((a,b) => b.date.localeCompare(a.date));
  document.getElementById('table-count').textContent = exps.length + ' transacciones';
  document.getElementById('expense-tbody').innerHTML = exps.length
    ? exps.map(e => `<tr>
        <td style="color:var(--text3);font-size:12px;white-space:nowrap">${e.date.split('-').reverse().join('/')}</td>
        <td><div class="td-cat"><span class="cat-dot" style="background:${CAT_META[e.cat]?.color||'#888'}"></span>${e.cat}</div></td>
        <td style="color:var(--text2)">${e.desc}</td>
        <td style="text-align:right;font-weight:600">${fmt(e.amount)}</td>
        <td><span class="payer-pill ${e.payer===S.nameA?'pill-a':'pill-b'}">${e.payer}</span></td>
        <td><button class="del-btn" onclick="deleteExpense(${e.id})">&#215;</button></td>
      </tr>`).join('')
    : '<tr><td colspan="6" style="text-align:center;color:var(--text3);padding:32px;font-size:13px">Sin gastos para este filtro</td></tr>';
}

function deleteExpense(id) {
  if (!confirm('¿Eliminar este gasto?')) return;
  S.expenses = S.expenses.filter(e => e.id !== id);
  persist(); renderTable(); renderDashboard();
  showToast('Gasto eliminado');
}

function renderBudgetView() {
  document.getElementById('budget-month-lbl').textContent = MONTHS[S.monthIdx] + ' ' + S.year;
  const exps = getMonthExpenses();
  const cats = getCatTotals(exps);
  const detail = document.getElementById('budget-detail');
  detail.innerHTML = Object.keys(CAT_META).map(cat => {
    const m = CAT_META[cat];
    const bgt = getBudget(cat); const spent = cats[cat]||0;
    const diff = bgt - spent; const over = diff < 0;
    const pct = bgt > 0 ? Math.min((spent/bgt)*100,100) : 0;
    return `<div class="budget-detail-card">
      <div class="bd-header">
        <div style="display:flex;align-items:center;gap:8px">
          <div class="bcat-icon" style="background:${m.bg}">${m.icon}</div>
          <span class="bd-name">${cat}</span>
        </div>
        <span class="bd-status" style="background:${over?'var(--red-bg)':'var(--green-bg)'};color:${over?'var(--red-text)':'var(--green-text)'}">
          ${over ? 'excedido' : 'en presupuesto'}
        </span>
      </div>
      <div class="bd-row"><span class="bd-lbl">Presupuesto ${MONTHS[S.monthIdx]}</span><span>${fmt(bgt)}</span></div>
      <div class="bd-row"><span class="bd-lbl">Gastado hasta hoy</span><span>${fmt(spent)}</span></div>
      <div class="bd-row"><span class="bd-lbl">Porcentaje usado</span><span>${Math.round(pct)}%</span></div>
      <div class="progress-track" style="margin:10px 0">
        <div class="progress-fill" style="width:${pct}%;background:${over?'var(--red)':m.color}"></div>
      </div>
      <div style="font-size:12px;font-weight:500;color:${over?'var(--red-text)':'var(--green-text)'}">
        ${over ? '▲ Exceso de '+fmt(Math.abs(diff)) : '▼ Sobrante de '+fmt(diff)+' → se arrastra al próximo mes'}
      </div>
      <div class="bd-input-row">
        <span class="bd-label">Presupuesto para ${MONTHS[S.monthIdx]}:</span>
        <input class="bd-input" type="number" id="bd-inp-${cat}" value="${bgt}" min="0">
        <button class="bd-save" onclick="saveBudgetDetail('${cat}')">Guardar</button>
      </div>
    </div>`;
  }).join('');

  const surpluses = Object.keys(CAT_META).map(cat => ({ cat, surplus: getBudget(cat)-(cats[cat]||0) })).filter(s=>s.surplus>0);
  const total = surpluses.reduce((s,x)=>s+x.surplus,0);
  document.getElementById('surplus-detail').innerHTML = surpluses.length
    ? surpluses.map(s=>`<div class="surplus-row"><span>${s.cat}</span><span class="surplus-badge">→ ${fmt(s.surplus)} para ${MONTHS[(S.monthIdx+1)%12]}</span></div>`).join('')
      + `<div class="surplus-row"><span>Total disponible</span><span style="color:var(--green-text)">${fmt(total)}</span></div>`
    : '<div style="color:var(--text3);font-size:13px;padding:8px 0">Sin sobrantes este mes</div>';
}

function saveBudgetDetail(cat) {
  const val = parseFloat(document.getElementById('bd-inp-'+cat).value);
  if (isNaN(val)||val<0) { showToast('Valor inválido'); return; }
  setBudget(cat, val);
  renderBudgetView();
  showToast(`${cat}: presupuesto actualizado para ${MONTHS[S.monthIdx]}`);
}

function renderHistory() {
  const list = S.history || [];
  document.getElementById('history-list').innerHTML = list.length ? list.map(h => `
    <div class="history-card">
      <div class="history-header">
        <span class="history-month">${h.month}</span>
        <span class="history-total">${fmt(h.total)} total</span>
      </div>
      <div class="history-people">
        <span>${S.nameA}: <strong style="color:${h.aBalance>=0?'var(--green-text)':'var(--red-text)'}">${fmtS(h.aBalance)}</strong></span>
        <span>${S.nameB}: <strong style="color:${h.bBalance>=0?'var(--green-text)':'var(--red-text)'}">${fmtS(h.bBalance)}</strong></span>
      </div>
      ${h.carryover>0?`<div style="margin-top:10px"><span class="badge badge-amber" style="font-size:11px">→ sobrante arrastrado: ${fmt(h.carryover)}</span></div>`:''}
    </div>`).join('') : '<div style="color:var(--text3);font-size:13px;padding:8px 0">Sin historial aún</div>';
}

function renderConfig() {
  document.getElementById('cfg-a').value = S.nameA;
  document.getElementById('cfg-b').value = S.nameB;
  document.getElementById('bgt-alquiler').value  = S.baseBudget.Alquiler;
  document.getElementById('bgt-comida').value    = S.baseBudget.Comida;
  document.getElementById('bgt-servicios').value = S.baseBudget.Servicios;
  document.getElementById('bgt-otros').value     = S.baseBudget.Otros;
  const uk = document.getElementById('cfg-userkey');
  if (uk) uk.textContent = USER_KEY;
}
function saveNames() {
  const a = document.getElementById('cfg-a').value.trim();
  const b = document.getElementById('cfg-b').value.trim();
  if (!a||!b) { showToast('Ingresá ambos nombres'); return; }
  S.expenses = S.expenses.map(e => ({ ...e, payer: e.payer===S.nameA?a:e.payer===S.nameB?b:e.payer }));
  S.nameA=a; S.nameB=b;
  document.getElementById('mo-a').textContent=a;
  document.getElementById('mo-b').textContent=b;
  persist(); showToast('Nombres actualizados');
}
function saveBudgetConfig() {
  S.baseBudget.Alquiler  = parseFloat(document.getElementById('bgt-alquiler').value)||0;
  S.baseBudget.Comida    = parseFloat(document.getElementById('bgt-comida').value)||0;
  S.baseBudget.Servicios = parseFloat(document.getElementById('bgt-servicios').value)||0;
  S.baseBudget.Otros     = parseFloat(document.getElementById('bgt-otros').value)||0;
  persist(); showToast('Presupuesto base actualizado');
}

function openModal() {
  document.getElementById('f-date').value = new Date().toISOString().split('T')[0];
  document.getElementById('f-amount').value = '';
  document.getElementById('f-desc').value = '';
  document.getElementById('mo-a').textContent = S.nameA;
  document.getElementById('mo-b').textContent = S.nameB;
  document.getElementById('modal').classList.add('open');
  setTimeout(() => document.getElementById('f-amount').focus(), 180);
}
function closeModal() { document.getElementById('modal').classList.remove('open'); }
function addExpense() {
  const cat    = document.getElementById('f-cat').value;
  const amount = parseFloat(document.getElementById('f-amount').value);
  const payer  = document.getElementById('f-payer').value;
  const date   = document.getElementById('f-date').value;
  const desc   = document.getElementById('f-desc').value.trim() || cat;
  if (!amount||amount<=0) { showToast('Ingresá un monto válido'); return; }
  if (!date) { showToast('Seleccioná una fecha'); return; }
  S.expenses.push({ id: Date.now() + Math.floor(Math.random()*1000), date, cat, desc, amount, payer });
  persist(); closeModal(); renderDashboard();
  showToast('Gasto registrado');
}

let toastT;
function showToast(msg) {
  const el = document.getElementById('toast');
  el.textContent = msg; el.classList.add('show');
  clearTimeout(toastT);
  toastT = setTimeout(() => el.classList.remove('show'), 2600);
}

document.addEventListener('keydown', e => {
  if (e.key === 'Escape') closeModal();
  if ((e.metaKey||e.ctrlKey) && e.key==='k') { e.preventDefault(); openModal(); }
});
document.getElementById('modal').addEventListener('click', e => {
  if (e.target.id === 'modal') closeModal();
});

(async () => {
  await hydrate();
  updateLabel();
  document.getElementById('mo-a').textContent = S.nameA;
  document.getElementById('mo-b').textContent = S.nameB;
  renderDashboard();
  renderConfig();
  subscribeRealtime();
})();
</script>
</body>
</html>
