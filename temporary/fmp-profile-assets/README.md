# FMP profile/sidebar/settings asset references

Source: the supplied Thanksgiving UPD `Place_18687417158.rbxlx`.

This is a partial image pack plus exact donor UI references, not a complete set of web-ready images.

- `manifest.json` maps all 85 image IDs used by the exported profile/sidebar-class/settings resources to their original hierarchy paths.
- Twelve PNGs already present in the FMP workspace are included by asset ID.
- The other 73 image downloads were blocked by the Cloud environment's published network policy. Roblox access was requested through the environment tool, which rejected the grant as outside that published policy. No asset authorization bypass was attempted.
- `Native-Profile-Sidebar-Settings-UI.rbxmx` preserves donor resource layouts. Executable scripts were converted into folders and their source removed. It is for inspecting/exporting assets in Studio, not for installing game logic into FMP.

The donor SidebarHandler references runtime `Sidebar` and `CashDisplay` children absent from this dump. Its available class/preset resources are exported; the missing runtime frames cannot be recovered from this file. FMP's existing sidebar artwork remains the fallback in the test build.

To complete the texture pass, export/provide the missing PNGs named by asset ID. The native resource model references Roblox-hosted images; it does not embed those missing images. Original art remains credited to the Forsaken development team.
