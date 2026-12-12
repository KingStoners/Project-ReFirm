const device = {
  model: "iPhone 13",
  chip: "A15 Bionic",
  current: "16.1",
  target: "17.0"
};

const versions = {
  "16.1": { dopamine: true, trollstore: true },
  "17.0": { dopamine: true, trollstore: true },
  "17.0.1": { dopamine: true, trollstore: false },
  "17.3.1": { dopamine: true, trollstore: false },
  "18.0": { dopamine: false, trollstore: false }
};

const target = versions[device.target];

function analyse() {
  const result = document.getElementById("result");

  result.innerHTML = `
    <h3>Device analysis</h3>
    <p>Device: ${device.model}</p>
    <p>Chip: ${device.chip}</p>
    <p>Current iOS: ${device.current}</p>
    <p>Target iOS: ${device.target}</p>
    <hr>
    <p>Dopamine: ${target.dopamine ? "Compatible" : "Not compatible"}</p>
    <p>TrollStore: ${target.trollstore ? "Compatible" : "Not compatible"}</p>
    <hr>
    <p style="color:#fbbf24">
      Signing status: Not verified live.
    </p>
    <p style="color:#fbbf24">
      Restore feasibility: Unknown.
    </p>
    <p>
      No firmware has been installed or modified.
    </p>
  `;
}

document.getElementById("check").addEventListener("click", analyse);
