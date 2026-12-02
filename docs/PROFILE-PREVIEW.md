# FMP profile and settings test build

`profile-preview.html` is a separate, working test page based on the current FMP build. `index.html` is unchanged. This is a functional adaptation with existing FMP art, not a finished 1:1 texture port; see the asset inventory below.

Open the page with its `assets` directory alongside it. The downloadable preview ZIP includes both; extract it, then open `index.html` inside the extracted folder. Keep the folder together. An offline/file preview has separate browser storage from the live website; it does not import or modify your live-site records. Serving it on the same origin as FMP reuses the existing settings/stats keys.

Features:

- A sidebar Profile entry and a player card opening the profile.
- A local display name, avatar and background. Choose existing puzzle art or upload PNG/JPEG/WebP images. Uploads are resized before saving; maximum source file size is 8 MB. Images and profile data stay in this browser; no account or cross-device sync is implemented.
- Three editable puzzle showcase slots. Each uses the existing FMP completion count and best time, with empty/no-record states. Overall completion counts, website time, and practice time come from current stats. No survivor/killer roles, invented XP, or new rewards are added.
- A settings category rail and searchable controls. All six existing settings remain the same: Music Volume, SFX Volume, Practice Tutorials, Default Generator Size, Default Bloodhook Difficulty, Achievement Popups. Defaults, ranges, reset handlers, and saved keys are unchanged.
- Desktop and landscape layouts; existing portrait guard remains in place.

Data:

- Existing settings/stats keys are retained. Profile data uses `fmp.profile.v1`.
- Returning visits retain name, avatar/background, and showcase choices. Invalid saved profile data is sanitized. Display names use text nodes, not HTML. Storage failures report an error without replacing the last saved profile.
- User uploads are restricted to raster image types and normalized through a canvas. They are not uploaded to a service.

Assets:

`temporary/fmp-profile-assets/manifest.json` contains 85 donor image IDs, with 12 local PNGs and 73 missing downloads. The accompanying reference model preserves available donor GUI resources, with executable scripts removed. The published environment policy prevented Roblox downloads. The test build deliberately uses existing FMP art rather than pretending missing textures were ported. Missing donor runtime Sidebar/CashDisplay frames are called out in the reference pack's README.

Validation:

`node tests/profile-preview.cjs` runs Chromium against the test page and blocks external HTTP requests. It checks profile editing, real-stat mapping, showcase selection, background choice, image upload validation/normalization, stored profile reload, display-name escaping, original settings controls and persistence, settings search/empty states, Escape handling, landscape dialog bounds, and no page errors/missing local resources. Screenshots were inspected during development. The browser needed the execution tool's additional network permission to create its local Chromium sockets; no external asset requests were allowed in the test.

The original FMP page and its minigame logic are not replaced. This has not been published to the live FMP site. The local preview is ready for review while the exact texture pass awaits the missing image files.
