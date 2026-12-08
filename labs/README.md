# Hands-on labs

Every lab is a self-contained exercise that puts one module's theory into
practice. Each lab has a fixed structure:

| Section | Purpose |
|---------|---------|
| **Goal** | What you can do afterwards — the acceptance criterion |
| **Prerequisites** | Hardware, host tools, and prior labs |
| **Steps** | Numbered, with the exact command and the expected output |
| **Verification** | Concrete checks that prove it worked |
| **Findings** | *Left blank.* Fill this in after you run the lab |
| **Cleanup** | Undo everything, so the next lab starts clean |

The **Findings** section is the point of the whole exercise. Record what you
measured, what broke, how you diagnosed it, and how you fixed it — that is
the part you will need when this goes wrong on a real device.

## Labs

| Lab | Title |
|-----|-------|
| [05-01](lab-05-01-add-a-third-party-meta-layer-to-a-build/) | Add a third-party meta layer to a build |
| [09-01](lab-09-01-build-a-minimal-linux-distro/) | Build a minimal Linux distribution |

Create one with:

```shell
make new-lab MODULE=05 TITLE="Build a core-image-minimal root filesystem"
```

This creates `labs/lab-05-01-build-a-core-image-minimal-root-filesystem/` with
the template filled in.

## Lab index

| Lab | Module | Title | Status |
|-----|--------|-------|--------|
| [05-01](lab-05-01-add-a-third-party-meta-layer-to-a-build/) | 05 | Add a third-party meta layer to a build | 🔜 |
| [09-01](lab-09-01-build-a-minimal-linux-distro/) | 09 | Build a minimal Linux distribution | 🔜 |
