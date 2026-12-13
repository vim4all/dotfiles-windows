// Source of bar.js. Edit here, then run ./build.sh (needs Node) and restart
// Zebar. bar.js is committed, so installing needs no Node and no network.
import React, { useState, useEffect } from 'react';
import { createRoot } from 'react-dom/client';
import * as zebar from 'zebar';

// The same blocks, order and colours as the i3 bar on Linux
// (i3status config + i3status-bt.py): wifi · ethernet · battery ·
// memory · cpu · volume · keyboard layout · clock.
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
};

// i3status colours: color_good / color_degraded / color_bad
const GOOD = 'good', DEGRADED = 'degraded', BAD = 'bad';

// Display only: Windows keeps a layout per window, and clicking the bar
// would make the bar the window whose layout changes (use Alt+`).

createRoot(document.getElementById('root')).render(<App />);

function Block({ icon, state, children, onClick, title }) {
  return (
    <div
      className={`block ${state ?? ''} ${onClick ? 'clickable' : ''}`}
      onClick={onClick}
      title={title}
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

        {date && <Block icon="nf-md-clock_outline">{date.formatted}</Block>}
      </div>
    </div>
  );
}
