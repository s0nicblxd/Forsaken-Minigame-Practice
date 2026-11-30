from pathlib import Path
import base64
import xml.etree.ElementTree as ET
from zipfile import ZipFile

package = Path(__file__).resolve().parents[1]
model = package / "GhostPort.rbxmx"
root = ET.parse(model).getroot()
items = list(root.iter("Item"))
referents = {item.attrib["referent"] for item in items}
assert len(referents) == len(items), "Duplicate instance references"
shared = root.find("SharedStrings")
entries = {} if shared is None else {entry.attrib["md5"]: entry for entry in shared}
used = set()
for item in items:
    for prop in item.find("Properties"):
        if prop.tag == "Ref":
            assert prop.text == "null" or prop.text in referents, f"Unresolved object reference: {prop.text}"
        if prop.tag == "SharedString":
            assert prop.text in entries, f"Missing shared binary data: {prop.text}"
            used.add(prop.text)
for key in used:
    assert len(base64.b64decode(key, validate=True)) == 16
    assert base64.b64decode(entries[key].text or "", validate=True), f"Empty shared binary data: {key}"
assert len(used) == 2, "Expected both Ghost mesh physics payloads"
for item in root.find("Item").findall("Item"):
    name = item.find("Properties/*[@name='Name']").text
    assert item.find("Properties/*[@name='Source']").text == (package / f"{name}.luau").read_text()
for filename in ("Ghost-Port-Bundle.zip", "Ghost-Port-Bundle-v2.zip"):
    with ZipFile(package / filename) as archive:
        assert archive.testzip() is None
        assert archive.read("GhostPort.rbxmx") == model.read_bytes(), f"Stale model in {filename}"
print("PASS: model references, both mesh payloads, source parity and both ZIP contents")
