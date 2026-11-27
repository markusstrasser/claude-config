# Disk Preflight — Check Before Large Downloads

Before any download over **10 GB** (`gsutil cp`, `curl`, `wget`, `aria2c`, `modal volume get`, `rclone copy`, large clones, `huggingface-cli download`):

1. **Route to cloud first.** If the consumer can run where the data already lives, fetch in a cheap cloud CPU container onto the volume instead of relaying through the laptop.
2. **Check free space.** Run `df -h "$DEST_DIR"` and abort if free < 1.5× payload (probe unknown sizes via `gsutil du -sh`, `curl -sI URL | grep -i content-length`, or `modal volume ls`).

If space is insufficient, stop, report `dest=<path> free=<X GB> need=<Y GB>`, and ask whether to use `/Volumes/2TBPNY` or free space. Apply the same preflight before asking the user to download a file locally (prefer asking for the URL and fetching in Modal; note browsers default to `~/Downloads`). Skip for payloads under 1 GB or pure pipes that never land on disk.
