const assert = require("node:assert/strict");
const vm = require("node:vm");
const source = require("node:fs").readFileSync("desktop/layout.js","utf8");
for (const mode of ["Experience","Dock","Taskbar"]) {
    let count = 0, removed = false, fail = false;
    class Panel {
        constructor() { count++; }
        addWidget(id) { return !fail && id.startsWith("org.kde.plasma."); }
        remove() { count--; }
    }
    const apply = () => vm.runInNewContext(source.replace("MODE",mode), {
        Panel, panels: () => [{remove(){removed=true;}}]
    });
    apply();
    assert.equal(count, mode === "Taskbar" ? 1 : 2);
    assert(removed);
    count=0; removed=false; fail=true;
    assert.throws(apply);
    assert(!removed && count===0);
}
