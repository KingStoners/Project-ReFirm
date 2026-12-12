
const button = document.getElementById("check");
const result = document.getElementById("result");

button.addEventListener("click", () => {
  result.innerHTML = `
    <strong>Upgrade analysis</strong>
    <p>Device: iPhone 13 (A15)</p>
    <p>Current firmware: iOS 16.1</p>
    <p>Target firmware: iOS 17.0</p>
    <p style="color:#fbbf24">
      Target firmware is unsigned. A standard restore
      cannot install it without valid signing authorization.
    </p>
    <p style="color:#4ade80">
      Your existing Dopamine and TrollStore installation
      remains untouched.
    </p>
    <p>Restore feasibility: Not yet established.</p>
  `;
});
