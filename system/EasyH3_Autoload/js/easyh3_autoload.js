// EasyH3_Autoload: 初回だけ EasyH3_Image ワークフローを自動で開く
import { app } from "../../scripts/app.js";

const FLAG = "easyh3_autoload_done_v1";
const WORKFLOW = "workflows/EasyH3_Image.json";

async function openEasyH3() {
  try {
    if (localStorage.getItem(FLAG)) return;
  } catch (e) { /* localStorage が使えない環境では毎回試みる */ }
  try {
    const res = await fetch("/api/userdata/" + encodeURIComponent(WORKFLOW));
    if (!res.ok) return;
    const data = await res.json();
    await app.loadGraphData(data, true, true, "EasyH3_Image");
    try { localStorage.setItem(FLAG, "1"); } catch (e) {}
  } catch (e) {
    console.log("[EasyH3] autoload skipped:", e);
  }
}

app.registerExtension({
  name: "EasyH3.Autoload",
  async setup() {
    // 画面の復元が終わってから開く
    setTimeout(openEasyH3, 1500);
  },
});
