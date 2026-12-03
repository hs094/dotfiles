import { View, div } from "gpui-kit";
import { h_flex } from "gpui-base";
import { checking, closeOverlay, exec, focused, home, openOverlay, props, shared, setShared, spaces } from "herdr";

const KEY = "scratch-zsh.address";
const WINDOW_KEY = "scratch-zsh-window";

function openTerminal(address) {
  openOverlay({
    kind: "window",
    key: WINDOW_KEY,
    width: 1000,
    height: 700,
    layout: {
      type: "column",
      children: [
        { type: "block", size: { px: 32 }, content: { mod: "scratch-zsh", props: { chrome: true } } },
        { type: "block", content: { terminal: address } },
      ],
    },
  });
}

export default class ScratchZsh extends View {
  init(_p, cx) {
    if (checking()) return;
    if (props()?.chrome) return;
    cx.spawn(async (cx) => {
      try {
        const f = focused();
        const space = spaces().find((s) => s.id === f?.space);
        const machine = space?.machine ?? null;
        const cwd = f?.cwd || space?.folder || home();
        const previous = shared(KEY);
        const saved = typeof previous === "string" ? previous : null;
        const target = machine && saved?.startsWith(`${machine}/`) ? saved.slice(machine.length + 1) : saved;
        let address = null;
        if (target) {
          const found = await exec("hc", ["get", target, "--json"], { cwd, on: machine });
          if (found.code === 0 && JSON.parse(found.stdout).state === "live") address = saved;
        }
        if (!address) {
          const result = await exec("hc", [
            "run", "--bg", "--json", "--no-parent", "--no-notify",
            "--name", "scratch-zsh", "--cwd", cwd, "zsh", "-i",
          ], { cwd, on: machine });
          if (result.code !== 0) throw new Error(result.stderr || "Could not start zsh.");
          const started = JSON.parse(result.stdout);
          if (!started.address) throw new Error("Herdr started zsh but returned no terminal address.");
          address = machine ? `${machine}/${started.address}` : started.address;
          setShared(KEY, address);
        }
        openTerminal(address);
        const id = props()?.overlay;
        if (id) closeOverlay(id);
      } catch (error) {
        this.error = String(error?.message ?? error);
        cx.notify();
      }
    });
  }

  render() {
    if (props()?.chrome) {
      return h_flex().h_full().px(10).items_center().justify_between()
        .bg("#202126").child(div().text_size(12).text_color("#e8e8eb").child("Scratch Zsh  ·  drag to move"))
        .child(div().px(8).py(3).rounded(4).text_color("#b8bac4").hover((s) => s.bg("#3a3b43"))
          .on_mouse_down("left", (_e, cx) => cx.stop_propagation())
          .on_click(() => { const id = props()?.overlay; if (id) closeOverlay(id); })
          .child("×"));
    }
    return div().p(16).text_size(13).text_color("#e8e8eb")
      .child(this.error ? `Could not open scratch zsh: ${this.error}` : "Opening scratch zsh…");
  }
}
