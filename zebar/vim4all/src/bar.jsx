// Source of bar.js. Edit here, then run ./build.sh (needs Node) and restart
// Zebar. bar.js is committed, so installing needs no Node and no network.
import React, { useState, useEffect } from 'react';
import { createRoot } from 'react-dom/client';
import * as zebar from 'zebar';

// The same blocks, order and colours as the i3 bar on Linux
// (i3status config + i3status-bt.py): focus mode · inbox · wifi · ethernet ·
// battery · memory · cpu · volume · keyboard layout · break nudge · Pomodoro ·
// clock. Focus mode, inbox, nudge and Pomodoro come from
// %LOCALAPPDATA%\vim4all\status.json, written by glazewm/scripts/desk.ps1.
const providers = zebar.createProviderGroup({
  glazewm: { type: 'glazewm' },
  network: { type: 'network', refreshInterval: 5000 },
  battery: { type: 'battery', refreshInterval: 10000 },
  memory: { type: 'memory', refreshInterval: 2000 },
  cpu: { type: 'cpu', refreshInterval: 2000 },
  audio: { type: 'audio' },
  keyboard: { type: 'keyboard', refreshInterval: 500 },
  date: { type: 'date', formatting: 'EEE yyyy-MM-dd  HH:mm:ss', locale: 'en' },
});

// Nerd Font glyphs, drawn with the installed 0xProto Nerd Font (no webfont
// download). Codepoints: nerdfonts.com/cheat-sheet.
const ICON = {
  'nf-fa-wifi': '\uf1eb',
  'nf-md-wifi_off': '\u{f05aa}',
  'nf-md-ethernet': '\u{f0200}',
  'nf-md-battery': '\u{f0079}',
  'nf-md-battery_50': '\u{f007e}',
  'nf-md-battery_charging': '\u{f0084}',
  'nf-md-memory': '\u{f035b}',
  'nf-md-cpu_64_bit': '\u{f0ee0}',
  'nf-md-volume_high': '\u{f057e}',
  'nf-md-volume_off': '\u{f0581}',
  'nf-md-keyboard': '\u{f030c}',
  'nf-md-clock_outline': '\u{f0150}',
  'nf-md-inbox': '\u{f0687}',
  'nf-md-bell_sleep': '\u{f009b}',
  'nf-md-timer_sand': '\u{f051f}',
  'nf-md-coffee': '\u{f0176}',
  'nf-md-pause': '\u{f03e4}',
  'nf-md-play': '\u{f040a}',
  'nf-md-clock_alert_outline': '\u{f0954}',
};

// desk.ps1's status.json, re-read every 2 s by one PowerShell per bar (one
// line of JSON each time). Clicks run the scripts next to the GlazeWM config.
const FEED = `$f = Join-Path $env:LOCALAPPDATA 'vim4all\\status.json'
while ($true) {
  $j = if (Test-Path $f) { (Get-Content $f -Raw) -replace '\\r?\\n', '' } else { '{}' }
  [Console]::Out.WriteLine($j); [Console]::Out.Flush(); Start-Sleep -Seconds 2
}`;

function ps(command) {
  zebar
    .shellExec('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-Command', command])
    .catch(() => {});
}
const script = (name, args = '') =>
  ps(`& (Join-Path (Split-Path $env:GLAZEWM_CONFIG_PATH) 'scripts\\${name}') ${args}`);
const pom = cmd => ps(`wsl.exe -d Ubuntu -e bash -lc 'python3 ~/.config/tmux_workspaces/pom.py ${cmd}'`);

function useDeskStatus() {
  const [status, setStatus] = useState({});
  useEffect(() => {
    let proc;
    zebar
      .shellSpawn('powershell', ['-NoProfile', '-Command', FEED])
      .then(p => {
        proc = p;
        p.onStdout(line => {
          try { setStatus(JSON.parse(line)); } catch { /* half-written file: next tick */ }
        });
      })
      .catch(() => {});
    return () => proc?.kill();
  }, []);
  return status;
}

const mmss = s => `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;

// Time made visible, as in i3status-bt.py: a bar of the time gone, and a
// colour that turns as the phase runs out (work: green, yellow, red; a break
// turns peach near its end)
function pomView(p) {
  if (p.phase === 'wait') {
    return { icon: 'nf-md-play', text: p.next === 'work' ? 'work?' : 'break?', color: 'var(--yellow)' };
  }
  const left = p.total > 0 ? p.rem / p.total : 1;
  const gone = Math.min(6, Math.max(0, Math.round((1 - left) * 6)));
  const text = `${mmss(p.rem)} ${'\u25B0'.repeat(gone)}${'\u25B1'.repeat(6 - gone)}`;
  if (p.paused) return { icon: 'nf-md-pause', text, color: 'var(--overlay0)' };
  if (p.phase === 'work') {
    return { icon: 'nf-md-timer_sand', text, color: left > 0.5 ? 'var(--green)' : left > 0.2 ? 'var(--yellow)' : 'var(--red)' };
  }
  return { icon: 'nf-md-coffee', text, color: left <= 0.2 ? 'var(--peach)' : p.phase === 'long' ? 'var(--blue)' : 'var(--green)' };
}

// i3status colours: color_good / color_degraded / color_bad
const GOOD = 'good', DEGRADED = 'degraded', BAD = 'bad';

// Display only: Windows keeps a layout per window, and clicking the bar
// would make the bar the window whose layout changes (use Alt+`).

createRoot(document.getElementById('root')).render(<App />);

function Block({ icon, state, children, onClick, onContextMenu, title, color }) {
  return (
    <div
      className={`block ${state ?? ''} ${onClick ? 'clickable' : ''}`}
      onClick={onClick}
      onContextMenu={onContextMenu}
      title={title}
      style={color ? { color } : undefined}
    >
      <i>{ICON[icon]}</i>
      {children}
    </div>
  );
}

const gb = bytes => (bytes / 1024 ** 3).toFixed(1) + 'G';

function duration(ms) {
  if (!ms) return '';
  const m = Math.round(ms / 60000);
  return `${String(Math.floor(m / 60)).padStart(2, '0')}:${String(m % 60).padStart(2, '0')}`;
}

function App() {
  const [output, setOutput] = useState(providers.outputMap);
  const desk = useDeskStatus();

  useEffect(() => {
    providers.onOutput(() => setOutput(providers.outputMap));
  }, []);

  const { glazewm, network, battery, memory, cpu, audio, keyboard, date } = output;
  const iface = network?.defaultInterface;
  const wifi = iface?.type === 'wifi' ? network.defaultGateway : null;
  const ethernet = iface?.type === 'ethernet' ? iface : null;
  const playback = audio?.defaultPlaybackDevice;
  const freeMem = memory ? memory.totalMemory - memory.usedMemory : null;
  // uk-UA → UA, pl-PL → PL, en-GB → EN (i3: EN / UA)
  const lang = keyboard?.layout?.split('-')[0];
  const layout = { uk: 'UA', en: 'EN' }[lang] ?? lang?.toUpperCase();

  return (
    <div className="app">
      <div className="left">
        {glazewm && (
          <div className="workspaces">
            {glazewm.currentWorkspaces.map(workspace => (
              <button
                className={`workspace ${workspace.hasFocus && 'focused'} ${workspace.isDisplayed && 'displayed'}`}
                onClick={() =>
                  glazewm.runCommand(`focus --workspace ${workspace.name}`)
                }
                key={workspace.name}
              >
                {workspace.displayName ?? workspace.name}
              </button>
            ))}
          </div>
        )}
        {glazewm?.bindingModes.map(bindingMode => (
          <button
            className="binding-mode"
            key={bindingMode.name}
            onClick={() =>
              glazewm.runCommand(`wm-disable-binding-mode --name ${bindingMode.name}`)
            }
          >
            {bindingMode.displayName ?? bindingMode.name}
          </button>
        ))}
        {glazewm?.isPaused && (
          <button
            className="binding-mode paused"
            onClick={() => glazewm.runCommand('wm-toggle-pause')}
          >
            paused
          </button>
        )}
      </div>

      <div className="center"></div>

      <div className="right">
        {desk.focus && (
          <Block icon="nf-md-bell_sleep" color="var(--mauve)" title="Focus mode: click to end it"
            onClick={() => script('focus-mode.ps1', 'off')}>
            focus {desk.focus.mins}m
          </Block>
        )}

        {desk.inbox > 0 && (
          <Block icon="nf-md-inbox"
            color={desk.inbox <= 5 ? 'var(--subtext0)' : desk.inbox <= 15 ? 'var(--yellow)' : 'var(--peach)'}
            title="Obsidian inbox: click to capture, right click to open it"
            onClick={() => script('quick-capture.ps1')}
            onContextMenu={e => { e.preventDefault(); ps("Start-Process 'obsidian://open?file=99_Input%2FInbox'"); }}>
            {desk.inbox}
          </Block>
        )}

        {network && (
          <Block
            icon={wifi ? 'nf-fa-wifi' : 'nf-md-wifi_off'}
            state={wifi ? GOOD : BAD}
          >
            {wifi ? `${wifi.ssid ?? '?'} ${Math.round(wifi.signalStrength ?? 0)}%` : 'off'}
          </Block>
        )}

        {ethernet && (
          <Block icon="nf-md-ethernet" state={GOOD}>
            {ethernet.ipv4Addresses?.[0]?.address ?? 'up'}
          </Block>
        )}

        {battery && (
          <Block
            icon={
              battery.isCharging
                ? 'nf-md-battery_charging'
                : battery.chargePercent > 95
                  ? 'nf-md-battery'
                  : 'nf-md-battery_50'
            }
            state={!battery.isCharging && battery.chargePercent <= 10 ? BAD : ''}
          >
            {Math.round(battery.chargePercent)}%
            {(battery.isCharging ? battery.timeTillFull : battery.timeTillEmpty)
              ? ` ${duration(battery.isCharging ? battery.timeTillFull : battery.timeTillEmpty)}`
              : ''}
          </Block>
        )}

        {memory && (
          <Block
            icon="nf-md-memory"
            state={freeMem < 256 * 1024 ** 2 ? BAD : freeMem < 1024 ** 3 ? DEGRADED : ''}
          >
            {gb(memory.usedMemory)}/{gb(memory.totalMemory)}
          </Block>
        )}

        {cpu && (
          <Block
            icon="nf-md-cpu_64_bit"
            state={cpu.usage > 80 ? BAD : cpu.usage > 40 ? DEGRADED : ''}
          >
            {String(Math.round(cpu.usage)).padStart(2, '0')}%
          </Block>
        )}

        {playback && (
          <Block
            icon={playback.isMuted ? 'nf-md-volume_off' : 'nf-md-volume_high'}
            state={playback.isMuted ? DEGRADED : ''}
          >
            {playback.isMuted ? 'muted' : `${Math.round(playback.volume)}%`}
          </Block>
        )}

        {layout && (
          <Block
            icon="nf-md-keyboard"
            state={layout === 'UA' ? 'accent' : ''}
          >
            {layout}
          </Block>
        )}

        {desk.nudge && (
          <Block icon="nf-md-clock_alert_outline"
            color={['var(--subtext0)', 'var(--peach)', 'var(--red)'][desk.nudge.level]}
            title="Minutes without a break: click to start a Pomodoro, right click if you just had one"
            onClick={() => pom('start')}
            onContextMenu={e => { e.preventDefault(); ps("New-Item -Force (Join-Path $env:LOCALAPPDATA 'vim4all\\nudge-reset') | Out-Null"); }}>
            {desk.nudge.mins}m
          </Block>
        )}

        {desk.pom && (() => {
          const v = pomView(desk.pom);
          return (
            <Block icon={v.icon} color={v.color} title="Pomodoro: click start / pause, right click skip"
              onClick={() => pom('toggle')}
              onContextMenu={e => { e.preventDefault(); pom('skip'); }}>
              {v.text}
            </Block>
          );
        })()}

        {date && <Block icon="nf-md-clock_outline">{date.formatted}</Block>}
      </div>
    </div>
  );
}
