(function () {
    const mode = "MODE";
    const old = panels();
    const created = [];
    function panel(edge, height, widgets) {
        const p = new Panel();
        created.push(p);
        p.location = edge;
        p.height = height;
        for (const id of widgets) {
            if (!p.addWidget("org.kde.plasma." + id)) throw Error(id);
        }
        return p;
    }
    try {
        const status = ["systemtray", "digitalclock"];
        if (mode === "Taskbar") {
            panel("bottom", 46, ["kickoff", "icontasks"].concat(status, ["showdesktop"]));
        } else {
            const dock = panel("bottom", 62, ["kickoff", "icontasks", "showdesktop"]);
            dock.floating = true;
            dock.alignment = "center";
            dock.lengthMode = "fit";
            const top = panel("top", 36, mode === "Dock" ?
                ["appmenu", "panelspacer"].concat(status) :
                ["pager", "panelspacer", "systemmonitor.cpu", "systemtray", "digitalclock"]);
            top.floating = mode === "Experience";
        }
    } catch (e) {
        created.forEach(p => p.remove());
        throw e;
    }
    old.forEach(p => p.remove());
})();
