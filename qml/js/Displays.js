.pragma library

// Keep the saved output name even while it is disconnected. Only placement
// falls back; the window scope still uses the compositor's focused monitor.
function pick(screens, preferred, focused) {
  const list = screens || [];
  for (const name of [preferred, focused]) {
    if (!name) continue;
    for (let i = 0; i < list.length; i++)
      if (list[i] && list[i].name === name) return list[i];
  }
  return null; // let Quickshell choose when neither output is available
}

function choices(screens, preferred) {
  const options = [""];
  const labels = { "": "Focused monitor" };
  const list = screens || [];
  for (let i = 0; i < list.length; i++) {
    const name = list[i] ? String(list[i].name || "") : "";
    if (!name || options.indexOf(name) >= 0) continue;
    options.push(name);
    labels[name] = name;
  }
  if (preferred && options.indexOf(preferred) < 0) {
    options.push(preferred);
    labels[preferred] = preferred + " (disconnected)";
  }
  return { options, labels };
}
